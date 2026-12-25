package com.daytwine.app

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.app.KeyguardManager
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import android.view.WindowManager
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import kotlin.concurrent.thread

/** Answers the few questions about this phone that no package answers. */
class MainActivity : FlutterActivity() {
    private var waiting: MethodChannel.Result? = null
    private var toSave: ByteArray? = null
    private var placeWaiting: MethodChannel.Result? = null
    private var lockWaiting: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "daytwine/phone")
            .setMethodCallHandler(::answer)
    }

    private fun answer(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isBatteryLimited" -> {
                val power = getSystemService(PowerManager::class.java)
                result.success(!power.isIgnoringBatteryOptimizations(packageName))
            }
            "openBatterySettings" -> {
                openSettings(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                result.success(null)
            }
            "openReminderSettings" -> {
                openSettings(
                    Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                        .putExtra(Settings.EXTRA_APP_PACKAGE, packageName),
                )
                result.success(null)
            }
            "openLink" -> result.success(openLink(Uri.parse(call.arguments as String)))
            "model" -> result.success(
                "${Build.MANUFACTURER} ${Build.MODEL}, Android ${Build.VERSION.RELEASE}",
            )
            // Android's own file picker, so no storage permission is needed.
            "saveFile" -> {
                toSave = call.argument<ByteArray>("bytes")
                pick(
                    Intent(Intent.ACTION_CREATE_DOCUMENT)
                        .setType(call.argument<String>("type"))
                        .putExtra(Intent.EXTRA_TITLE, call.argument<String>("name")),
                    SAVE,
                    result,
                )
            }
            "sharePicture" -> result.success(sharePicture(call.arguments as ByteArray))
            "shareText" -> result.success(shareText(call.arguments as String))
            "roughPlace" -> askForPlace(result)
            "hasLock" -> result.success(getSystemService(KeyguardManager::class.java).isDeviceSecure)
            "askLock" -> askLock(call.arguments as String, result)
            "hideContent" -> {
                if (call.arguments == true) {
                    window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                } else {
                    window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                }
                result.success(null)
            }
            "openFile" -> pick(Intent(Intent.ACTION_OPEN_DOCUMENT).setType("*/*"), OPEN, result)
            else -> result.notImplemented()
        }
    }

    /** Android asks and answers. The app only learns whether it was opened. */
    private fun askLock(title: String, result: MethodChannel.Result) {
        answerLock(false)
        lockWaiting = result
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            @Suppress("DEPRECATION")
            val intent = getSystemService(KeyguardManager::class.java)
                .createConfirmDeviceCredentialIntent(title, null)
            // Null when there is no lock.
            if (intent == null) answerLock(true) else startActivityForResult(intent, LOCK)
            return
        }
        BiometricPrompt.Builder(this)
            .setTitle(title)
            .setAllowedAuthenticators(
                BiometricManager.Authenticators.BIOMETRIC_WEAK or
                    BiometricManager.Authenticators.DEVICE_CREDENTIAL,
            )
            .build()
            .authenticate(
                CancellationSignal(),
                mainExecutor,
                object : BiometricPrompt.AuthenticationCallback() {
                    override fun onAuthenticationSucceeded(
                        answer: BiometricPrompt.AuthenticationResult?,
                    ) = answerLock(true)

                    override fun onAuthenticationError(code: Int, words: CharSequence?) =
                        answerLock(false)
                },
            )
    }

    private fun answerLock(isOpen: Boolean) {
        lockWaiting?.success(isOpen)
        lockWaiting = null
    }

    private fun pick(intent: Intent, code: Int, result: MethodChannel.Result) {
        // A second tap while the picker opens.
        waiting?.success(null)
        waiting = result
        try {
            startActivityForResult(intent.addCategory(Intent.CATEGORY_OPENABLE), code)
        } catch (error: ActivityNotFoundException) {
            waiting = null
            result.error("no_picker", null, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == LOCK) return answerLock(resultCode == Activity.RESULT_OK)
        if (requestCode != SAVE && requestCode != OPEN) return
        val result = waiting ?: return
        waiting = null
        val bytes = toSave
        toSave = null
        val file = data?.data
        if (resultCode != Activity.RESULT_OK || file == null) {
            result.success(null)
            return
        }
        thread {
            try {
                val answer: Any? = if (requestCode == SAVE) {
                    (contentResolver.openOutputStream(file, "wt") ?: throw IOException())
                        .use { it.write(bytes) }
                    true
                } else {
                    (contentResolver.openInputStream(file) ?: throw IOException())
                        .use { it.readNBytesUpTo(MAX_FILE) }
                }
                runOnUiThread { result.success(answer) }
            } catch (error: Exception) {
                // The message could name a file, so it stays here.
                runOnUiThread { result.error("file", null, null) }
            }
        }
    }

    /** No backup is near this size, and a film picked by mistake must not fill the memory. */
    private fun java.io.InputStream.readNBytesUpTo(limit: Int): ByteArray {
        val out = java.io.ByteArrayOutputStream()
        val part = ByteArray(64 * 1024)
        while (true) {
            val count = read(part)
            if (count < 0) return out.toByteArray()
            out.write(part, 0, count)
            if (out.size() > limit) throw IOException()
        }
    }

    /** Only the chosen app may read the one picture, and only until it closes. */
    private fun sharePicture(png: ByteArray): Boolean = try {
        val folder = File(cacheDir, "shared").apply { mkdirs() }
        val file = File(folder, "daytwine.png").apply { writeBytes(png) }
        val link = FileProvider.getUriForFile(this, "$packageName.pictures", file)
        val send = Intent(Intent.ACTION_SEND)
            .setType("image/png")
            .putExtra(Intent.EXTRA_STREAM, link)
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        // The menu shows a small preview when it may read the file too.
        send.clipData = ClipData.newRawUri(null, link)
        startActivity(Intent.createChooser(send, null))
        true
    } catch (_: IOException) {
        false
    } catch (_: ActivityNotFoundException) {
        false
    }

    private fun shareText(text: String): Boolean = try {
        val send = Intent(Intent.ACTION_SEND)
            .setType("text/plain")
            .putExtra(Intent.EXTRA_TEXT, text)
        startActivity(Intent.createChooser(send, null))
        true
    } catch (_: ActivityNotFoundException) {
        false
    }

    /** The nearest city for prayer times. It is asked for once and never kept. */
    private fun askForPlace(result: MethodChannel.Result) {
        placeWaiting?.success(null)
        placeWaiting = result
        if (checkSelfPermission(PLACE) == PackageManager.PERMISSION_GRANTED) {
            findPlace()
        } else {
            requestPermissions(arrayOf(PLACE), ASK_PLACE)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != ASK_PLACE) return
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            findPlace()
        } else {
            answerPlace(null)
        }
    }

    @SuppressLint("MissingPermission")
    private fun findPlace() {
        val places = getSystemService(LocationManager::class.java)
        try {
            val known = places.getProviders(true)
                .mapNotNull { places.getLastKnownLocation(it) }
                .maxByOrNull { it.time }
            if (known != null) {
                answerPlace(known)
                return
            }
            if (!places.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) {
                answerPlace(null)
                return
            }
            @Suppress("DEPRECATION")
            places.requestSingleUpdate(
                LocationManager.NETWORK_PROVIDER,
                object : LocationListener {
                    override fun onLocationChanged(location: Location) = answerPlace(location)
                    @Deprecated("Old Android still calls it")
                    override fun onStatusChanged(name: String?, status: Int, extras: Bundle?) = Unit
                    override fun onProviderEnabled(provider: String) = Unit
                    override fun onProviderDisabled(provider: String) = answerPlace(null)
                },
                Looper.getMainLooper(),
            )
            // Indoors it may never come.
            Handler(Looper.getMainLooper()).postDelayed({ answerPlace(null) }, 15_000)
        } catch (_: RuntimeException) {
            answerPlace(null)
        }
    }

    private fun answerPlace(place: Location?) {
        placeWaiting?.success(place?.let { listOf(it.latitude, it.longitude) })
        placeWaiting = null
    }

    private fun openLink(link: Uri): Boolean = try {
        val action = if (link.scheme == "mailto") Intent.ACTION_SENDTO else Intent.ACTION_VIEW
        startActivity(Intent(action, link))
        true
    } catch (_: ActivityNotFoundException) {
        false
    }

    /** Some phones leave a settings page out, so their main page is next best. */
    private fun openSettings(intent: Intent) {
        try {
            startActivity(intent)
        } catch (_: ActivityNotFoundException) {
            startActivity(Intent(Settings.ACTION_SETTINGS))
        }
    }

    private companion object {
        const val SAVE = 7101
        const val OPEN = 7102
        const val ASK_PLACE = 7103
        const val LOCK = 7104
        const val PLACE = Manifest.permission.ACCESS_COARSE_LOCATION
        const val MAX_FILE = 64 * 1024 * 1024
    }
}
