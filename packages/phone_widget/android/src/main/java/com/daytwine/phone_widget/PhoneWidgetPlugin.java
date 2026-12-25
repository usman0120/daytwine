package com.daytwine.phone_widget;

import android.appwidget.AppWidgetManager;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import androidx.annotation.NonNull;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

/** A plugin, so that it also answers while the app is closed. The app draws the widget itself. */
public class PhoneWidgetPlugin implements FlutterPlugin, MethodChannel.MethodCallHandler {
    private static final String WIDGET = "com.daytwine.app.DayWidget";

    private Context context;
    private MethodChannel channel;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        context = binding.getApplicationContext();
        channel = new MethodChannel(binding.getBinaryMessenger(), "daytwine/widget");
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        AppWidgetManager manager = AppWidgetManager.getInstance(context);
        ComponentName widget = new ComponentName(context, WIDGET);
        switch (call.method) {
            case "isPlaced":
                result.success(manager.getAppWidgetIds(widget).length > 0);
                break;
            case "show":
                SharedPreferences store =
                        context.getSharedPreferences("day_widget", Context.MODE_PRIVATE);
                Number turn = call.argument("turn");
                // Another tap came since, and its own answer follows.
                if (turn != null && store.getLong("turn", 0) > turn.longValue()) {
                    result.success(null);
                    break;
                }
                store.edit().putString("content", call.argument("content")).commit();
                context.sendBroadcast(
                        new Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                                .setComponent(widget)
                                .putExtra(
                                        AppWidgetManager.EXTRA_APPWIDGET_IDS,
                                        manager.getAppWidgetIds(widget)));
                result.success(null);
                break;
            case "offer":
                result.success(
                        manager.isRequestPinAppWidgetSupported()
                                && manager.requestPinAppWidget(widget, null, null));
                break;
            default:
                result.notImplemented();
        }
    }
}
