import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppText
/// returned by `AppText.of(context)`.
///
/// Applications need to include `AppText.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppText.localizationsDelegates,
///   supportedLocales: AppText.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppText.supportedLocales
/// property.
abstract class AppText {
  AppText(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppText of(BuildContext context) {
    return Localizations.of<AppText>(context, AppText)!;
  }

  static const LocalizationsDelegate<AppText> delegate = _AppTextDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @fajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get fajr;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'{name}, done'**
  String done(String name);

  /// No description provided for @morningRoutine.
  ///
  /// In en, this message translates to:
  /// **'Morning routine'**
  String get morningRoutine;

  /// No description provided for @dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get dhuhr;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @markAsDone.
  ///
  /// In en, this message translates to:
  /// **'{name}, mark as done'**
  String markAsDone(String name);

  /// No description provided for @ofGlasses.
  ///
  /// In en, this message translates to:
  /// **'{target, plural, one{{count} of {target} glass} other{{count} of {target} glasses}}'**
  String ofGlasses(int count, int target);

  /// No description provided for @meals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get meals;

  /// No description provided for @ofMeals.
  ///
  /// In en, this message translates to:
  /// **'{count} of {target} meals'**
  String ofMeals(String count, String target);

  /// No description provided for @asr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get asr;

  /// No description provided for @study.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get study;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @sun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sun;

  /// No description provided for @mon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get mon;

  /// No description provided for @tue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get tue;

  /// No description provided for @wed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wed;

  /// No description provided for @thu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get thu;

  /// No description provided for @fri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get fri;

  /// No description provided for @sat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get sat;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @january.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get january;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @jan.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get jan;

  /// No description provided for @feb.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get feb;

  /// No description provided for @february.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get february;

  /// No description provided for @mar.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get mar;

  /// No description provided for @march.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get march;

  /// No description provided for @apr.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get apr;

  /// No description provided for @april.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get april;

  /// No description provided for @may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  /// No description provided for @jun.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get jun;

  /// No description provided for @june.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get june;

  /// No description provided for @jul.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get jul;

  /// No description provided for @july.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get july;

  /// No description provided for @aug.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get aug;

  /// No description provided for @august.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get august;

  /// No description provided for @sep.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get sep;

  /// No description provided for @september.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get september;

  /// No description provided for @oct.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get oct;

  /// No description provided for @october.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get october;

  /// No description provided for @nov.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get nov;

  /// No description provided for @november.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get november;

  /// No description provided for @dec.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get dec;

  /// No description provided for @december.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get december;

  /// No description provided for @done2.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done2;

  /// No description provided for @stillOpen.
  ///
  /// In en, this message translates to:
  /// **'Still open'**
  String get stillOpen;

  /// No description provided for @missed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missed;

  /// No description provided for @excused.
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get excused;

  /// No description provided for @illDoIt.
  ///
  /// In en, this message translates to:
  /// **'I\'ll do it'**
  String get illDoIt;

  /// No description provided for @once.
  ///
  /// In en, this message translates to:
  /// **'once'**
  String get once;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'every day'**
  String get everyDay;

  /// No description provided for @noReminder.
  ///
  /// In en, this message translates to:
  /// **'no reminder'**
  String get noReminder;

  /// No description provided for @keepYourDayHelpSomeoneKeepTheirs.
  ///
  /// In en, this message translates to:
  /// **'Keep your day. Help someone keep theirs.'**
  String get keepYourDayHelpSomeoneKeepTheirs;

  /// No description provided for @dawn.
  ///
  /// In en, this message translates to:
  /// **'Dawn'**
  String get dawn;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @aSimpleDailyListForPrayersMeals.
  ///
  /// In en, this message translates to:
  /// **'A simple daily list for prayers, meals, study and everything that repeats. It works without internet.'**
  String get aSimpleDailyListForPrayersMeals;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @iHaveAnInvite.
  ///
  /// In en, this message translates to:
  /// **'I have an invite'**
  String get iHaveAnInvite;

  /// No description provided for @restoreABackup.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get restoreABackup;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @addARoutine.
  ///
  /// In en, this message translates to:
  /// **'Add a routine'**
  String get addARoutine;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get people;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @moreLanguagesWillComeLaterTellUs.
  ///
  /// In en, this message translates to:
  /// **'More languages will come later. Tell us which one you need.'**
  String get moreLanguagesWillComeLaterTellUs;

  /// No description provided for @datesAndTime.
  ///
  /// In en, this message translates to:
  /// **'Dates and time'**
  String get datesAndTime;

  /// No description provided for @timeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get timeZone;

  /// No description provided for @weekStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Week starts on'**
  String get weekStartsOn;

  /// No description provided for @timeFormat.
  ///
  /// In en, this message translates to:
  /// **'Time format'**
  String get timeFormat;

  /// No description provided for @myDayEndsAt.
  ///
  /// In en, this message translates to:
  /// **'My day ends at'**
  String get myDayEndsAt;

  /// No description provided for @forPeopleWhoSleepLate.
  ///
  /// In en, this message translates to:
  /// **'For people who sleep late'**
  String get forPeopleWhoSleepLate;

  /// No description provided for @midnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get midnight;

  /// No description provided for @whenYouTravelYourRoutinesFollowYour.
  ///
  /// In en, this message translates to:
  /// **'When you travel, your routines follow your new local time. Your past days stay as they were.'**
  String get whenYouTravelYourRoutinesFollowYour;

  /// No description provided for @languageAndRegion.
  ///
  /// In en, this message translates to:
  /// **'Language and region'**
  String get languageAndRegion;

  /// No description provided for @everydayCare.
  ///
  /// In en, this message translates to:
  /// **'Everyday care'**
  String get everydayCare;

  /// No description provided for @brushBathWaterMeals.
  ///
  /// In en, this message translates to:
  /// **'Brush, bath, water, meals'**
  String get brushBathWaterMeals;

  /// No description provided for @moveAndRest.
  ///
  /// In en, this message translates to:
  /// **'Move and rest'**
  String get moveAndRest;

  /// No description provided for @walkExerciseStretchSleep.
  ///
  /// In en, this message translates to:
  /// **'Walk, exercise, stretch, sleep'**
  String get walkExerciseStretchSleep;

  /// No description provided for @focusTimeRevisionReading.
  ///
  /// In en, this message translates to:
  /// **'Focus time, revision, reading'**
  String get focusTimeRevisionReading;

  /// No description provided for @muslimPrayer.
  ///
  /// In en, this message translates to:
  /// **'Muslim prayer'**
  String get muslimPrayer;

  /// No description provided for @fivePrayersQuranFasting.
  ///
  /// In en, this message translates to:
  /// **'Five prayers, Quran, fasting'**
  String get fivePrayersQuranFasting;

  /// No description provided for @prayerAndReflection.
  ///
  /// In en, this message translates to:
  /// **'Prayer and reflection'**
  String get prayerAndReflection;

  /// No description provided for @yourOwnFaithOrQuietTime.
  ///
  /// In en, this message translates to:
  /// **'Your own faith or quiet time'**
  String get yourOwnFaithOrQuietTime;

  /// No description provided for @forAChild.
  ///
  /// In en, this message translates to:
  /// **'For a child'**
  String get forAChild;

  /// No description provided for @pictureStepsOnYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Picture steps on your phone'**
  String get pictureStepsOnYourPhone;

  /// No description provided for @forAParent.
  ///
  /// In en, this message translates to:
  /// **'For a parent'**
  String get forAParent;

  /// No description provided for @walkWaterMedicineACall.
  ///
  /// In en, this message translates to:
  /// **'Walk, water, medicine, a call'**
  String get walkWaterMedicineACall;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @whatDoYouWantToKeepUp.
  ///
  /// In en, this message translates to:
  /// **'What do you want to keep up?'**
  String get whatDoYouWantToKeepUp;

  /// No description provided for @pickOneOrTwoYouCanAdd.
  ///
  /// In en, this message translates to:
  /// **'Pick one or two. You can add more later.'**
  String get pickOneOrTwoYouCanAdd;

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCode;

  /// No description provided for @orPointYourPhoneCameraAtThe.
  ///
  /// In en, this message translates to:
  /// **'Or point your phone camera at the QR code.'**
  String get orPointYourPhoneCameraAtThe;

  /// No description provided for @youWillSeeEverythingBeforeYouAccept.
  ///
  /// In en, this message translates to:
  /// **'You will see everything before you accept.'**
  String get youWillSeeEverythingBeforeYouAccept;

  /// No description provided for @signInAndRestore.
  ///
  /// In en, this message translates to:
  /// **'Sign in and restore'**
  String get signInAndRestore;

  /// No description provided for @getYourSyncedRoutinesBack.
  ///
  /// In en, this message translates to:
  /// **'Get your synced routines back'**
  String get getYourSyncedRoutinesBack;

  /// No description provided for @openABackupFile.
  ///
  /// In en, this message translates to:
  /// **'Open a backup file'**
  String get openABackupFile;

  /// No description provided for @savedEarlierFromSettings.
  ///
  /// In en, this message translates to:
  /// **'Saved earlier from Settings'**
  String get savedEarlierFromSettings;

  /// No description provided for @aBackupFileNeedsThePasswordYou.
  ///
  /// In en, this message translates to:
  /// **'A backup file needs the password you chose when you saved it.'**
  String get aBackupFileNeedsThePasswordYou;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @orUseYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Or use your email'**
  String get orUseYourEmail;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @youngerChildrenUseAProfileOnA.
  ///
  /// In en, this message translates to:
  /// **'Younger children use a profile on a parent’s phone'**
  String get youngerChildrenUseAProfileOnA;

  /// No description provided for @byContinuingYouAgreeToTheTerms.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the Terms and Privacy Policy.'**
  String get byContinuingYouAgreeToTheTerms;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @iForgotMyPassword.
  ///
  /// In en, this message translates to:
  /// **'I forgot my password'**
  String get iForgotMyPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @neededOnlyForBackupAndSharing.
  ///
  /// In en, this message translates to:
  /// **'Needed only for backup and sharing'**
  String get neededOnlyForBackupAndSharing;

  /// No description provided for @chooseABackupFileOnYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file on your phone'**
  String get chooseABackupFileOnYourPhone;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @useMyApproximateLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my approximate location'**
  String get useMyApproximateLocation;

  /// No description provided for @calculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get calculationMethod;

  /// No description provided for @ummAlQura.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura'**
  String get ummAlQura;

  /// No description provided for @karachi.
  ///
  /// In en, this message translates to:
  /// **'Karachi'**
  String get karachi;

  /// No description provided for @muslimWorldLeague.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get muslimWorldLeague;

  /// No description provided for @egypt.
  ///
  /// In en, this message translates to:
  /// **'Egypt'**
  String get egypt;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @hanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get hanafi;

  /// No description provided for @maghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get maghrib;

  /// No description provided for @isha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get isha;

  /// No description provided for @compareWithYourMosqueYouCanAdjust.
  ///
  /// In en, this message translates to:
  /// **'Compare with your mosque. You can adjust each time by a few minutes.'**
  String get compareWithYourMosqueYouCanAdjust;

  /// No description provided for @theseLookRight.
  ///
  /// In en, this message translates to:
  /// **'These look right'**
  String get theseLookRight;

  /// No description provided for @prayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get prayerTimes;

  /// No description provided for @calculatedOnYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Calculated on your phone'**
  String get calculatedOnYourPhone;

  /// No description provided for @daytwineNow.
  ///
  /// In en, this message translates to:
  /// **'Daytwine, now'**
  String get daytwineNow;

  /// No description provided for @asrHasStarted.
  ///
  /// In en, this message translates to:
  /// **'Asr has started'**
  String get asrHasStarted;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @remindersComeFromYourOwnPhoneEven.
  ///
  /// In en, this message translates to:
  /// **'Reminders come from your own phone, even with no internet. You choose which routines get one.'**
  String get remindersComeFromYourOwnPhoneEven;

  /// No description provided for @eveningFinishYourDay.
  ///
  /// In en, this message translates to:
  /// **'Evening: finish your day'**
  String get eveningFinishYourDay;

  /// No description provided for @allowReminders.
  ///
  /// In en, this message translates to:
  /// **'Allow reminders'**
  String get allowReminders;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @wouldRemindersHelp.
  ///
  /// In en, this message translates to:
  /// **'Would reminders help?'**
  String get wouldRemindersHelp;

  /// No description provided for @ofDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String ofDone(int done, int total);

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @previewAnotherTimeOfDay.
  ///
  /// In en, this message translates to:
  /// **'Preview another time of day'**
  String get previewAnotherTimeOfDay;

  /// No description provided for @tapToReadAndReply.
  ///
  /// In en, this message translates to:
  /// **'Tap to read and reply'**
  String get tapToReadAndReply;

  /// No description provided for @finishMyDay.
  ///
  /// In en, this message translates to:
  /// **'Finish my day'**
  String get finishMyDay;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @thisIsTheNamePeopleYouShare.
  ///
  /// In en, this message translates to:
  /// **'This is the name people you share with will see.'**
  String get thisIsTheNamePeopleYouShare;

  /// No description provided for @signedInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Signed in with Google'**
  String get signedInWithGoogle;

  /// No description provided for @homeCity.
  ///
  /// In en, this message translates to:
  /// **'Home city'**
  String get homeCity;

  /// No description provided for @followsThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Follows this phone'**
  String get followsThisPhone;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @yourDataStaysOnThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this phone'**
  String get yourDataStaysOnThisPhone;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @removesYourAccountAndSyncedData.
  ///
  /// In en, this message translates to:
  /// **'Removes your account and synced data'**
  String get removesYourAccountAndSyncedData;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @weSentAResetLinkToYour.
  ///
  /// In en, this message translates to:
  /// **'We sent a reset link to your email'**
  String get weSentAResetLinkToYour;

  /// No description provided for @dusk.
  ///
  /// In en, this message translates to:
  /// **'Dusk'**
  String get dusk;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @yourWeekIsReady.
  ///
  /// In en, this message translates to:
  /// **'Your week is ready'**
  String get yourWeekIsReady;

  /// No description provided for @seeHowItWent.
  ///
  /// In en, this message translates to:
  /// **'See how it went'**
  String get seeHowItWent;

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @youAreLookingAtAPastDay.
  ///
  /// In en, this message translates to:
  /// **'You are looking at a past day. Tap a circle to correct it: done, missed or excused.'**
  String get youAreLookingAtAPastDay;

  /// No description provided for @backToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get backToToday;

  /// No description provided for @markAsNotDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as not done'**
  String get markAsNotDone;

  /// No description provided for @doneAtAnotherTime.
  ///
  /// In en, this message translates to:
  /// **'Done at another time'**
  String get doneAtAnotherTime;

  /// No description provided for @chooseTheTime.
  ///
  /// In en, this message translates to:
  /// **'Choose the time'**
  String get chooseTheTime;

  /// No description provided for @excuseIt.
  ///
  /// In en, this message translates to:
  /// **'Excuse it'**
  String get excuseIt;

  /// No description provided for @itWillNotCountAsMissed.
  ///
  /// In en, this message translates to:
  /// **'It will not count as missed'**
  String get itWillNotCountAsMissed;

  /// No description provided for @detailsAndHistory.
  ///
  /// In en, this message translates to:
  /// **'Details and history'**
  String get detailsAndHistory;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @brushTeeth.
  ///
  /// In en, this message translates to:
  /// **'Brush teeth'**
  String get brushTeeth;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {v0} of {v1}'**
  String stepOf(Object v0, Object v1);

  /// No description provided for @skipThisStep.
  ///
  /// In en, this message translates to:
  /// **'Skip this step'**
  String get skipThisStep;

  /// No description provided for @doneNow.
  ///
  /// In en, this message translates to:
  /// **'Done now'**
  String get doneNow;

  /// No description provided for @theTimerKeepsCountingIfYouLeave.
  ///
  /// In en, this message translates to:
  /// **'The timer keeps counting if you leave the app.'**
  String get theTimerKeepsCountingIfYouLeave;

  /// No description provided for @finishAndSave.
  ///
  /// In en, this message translates to:
  /// **'Finish and save'**
  String get finishAndSave;

  /// No description provided for @walk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get walk;

  /// No description provided for @putAStampOnIt.
  ///
  /// In en, this message translates to:
  /// **'Put a stamp on it'**
  String get putAStampOnIt;

  /// No description provided for @love.
  ///
  /// In en, this message translates to:
  /// **'Love'**
  String get love;

  /// No description provided for @clap.
  ///
  /// In en, this message translates to:
  /// **'Clap'**
  String get clap;

  /// No description provided for @prayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get prayer;

  /// No description provided for @smile.
  ///
  /// In en, this message translates to:
  /// **'Smile'**
  String get smile;

  /// No description provided for @strong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get strong;

  /// No description provided for @rose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get rose;

  /// No description provided for @oneShortLineOptional.
  ///
  /// In en, this message translates to:
  /// **'One short line (optional)'**
  String get oneShortLineOptional;

  /// No description provided for @soGladToHearIt.
  ///
  /// In en, this message translates to:
  /// **'So glad to hear it!'**
  String get soGladToHearIt;

  /// No description provided for @wellDone.
  ///
  /// In en, this message translates to:
  /// **'Well done'**
  String get wellDone;

  /// No description provided for @proudOfYou.
  ///
  /// In en, this message translates to:
  /// **'Proud of you'**
  String get proudOfYou;

  /// No description provided for @restWell.
  ///
  /// In en, this message translates to:
  /// **'Rest well'**
  String get restWell;

  /// No description provided for @thinkingOfYou.
  ///
  /// In en, this message translates to:
  /// **'Thinking of you'**
  String get thinkingOfYou;

  /// No description provided for @sendMyReply.
  ///
  /// In en, this message translates to:
  /// **'Send my reply'**
  String get sendMyReply;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @didItAlreadyTapDoneIfNot.
  ///
  /// In en, this message translates to:
  /// **'Did it already? Tap Done. If not, a reason is optional.'**
  String get didItAlreadyTapDoneIfNot;

  /// No description provided for @addAFewWordsOptional.
  ///
  /// In en, this message translates to:
  /// **'Add a few words (optional)'**
  String get addAFewWordsOptional;

  /// No description provided for @busy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get busy;

  /// No description provided for @unwell.
  ///
  /// In en, this message translates to:
  /// **'Unwell'**
  String get unwell;

  /// No description provided for @travelling.
  ///
  /// In en, this message translates to:
  /// **'Travelling'**
  String get travelling;

  /// No description provided for @forgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot'**
  String get forgot;

  /// No description provided for @resting.
  ///
  /// In en, this message translates to:
  /// **'Resting'**
  String get resting;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @howWasToday.
  ///
  /// In en, this message translates to:
  /// **'How was today?'**
  String get howWasToday;

  /// No description provided for @hardDay.
  ///
  /// In en, this message translates to:
  /// **'Hard day'**
  String get hardDay;

  /// No description provided for @notGreat.
  ///
  /// In en, this message translates to:
  /// **'Not great'**
  String get notGreat;

  /// No description provided for @okay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get okay;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @great.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get great;

  /// No description provided for @aShortNote.
  ///
  /// In en, this message translates to:
  /// **'A short note'**
  String get aShortNote;

  /// No description provided for @oneLineAboutYourDay.
  ///
  /// In en, this message translates to:
  /// **'One line about your day'**
  String get oneLineAboutYourDay;

  /// No description provided for @sendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get sendTo;

  /// No description provided for @whatTheyWillSee.
  ///
  /// In en, this message translates to:
  /// **'What they will see'**
  String get whatTheyWillSee;

  /// No description provided for @doneMissedReasonsMoodAndNote.
  ///
  /// In en, this message translates to:
  /// **'Done, missed, reasons, mood and note'**
  String get doneMissedReasonsMoodAndNote;

  /// No description provided for @sendByItselfEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Send by itself every day'**
  String get sendByItselfEveryDay;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @previewAndSend.
  ///
  /// In en, this message translates to:
  /// **'Preview and send'**
  String get previewAndSend;

  /// No description provided for @saveOnlyForMe.
  ///
  /// In en, this message translates to:
  /// **'Save only for me'**
  String get saveOnlyForMe;

  /// No description provided for @finishYourDay.
  ///
  /// In en, this message translates to:
  /// **'Finish your day'**
  String get finishYourDay;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You: {v0}'**
  String you(Object v0);

  /// No description provided for @changeMyReply.
  ///
  /// In en, this message translates to:
  /// **'Change my reply'**
  String get changeMyReply;

  /// No description provided for @backToPeople.
  ///
  /// In en, this message translates to:
  /// **'Back to People'**
  String get backToPeople;

  /// No description provided for @myDay.
  ///
  /// In en, this message translates to:
  /// **'My day'**
  String get myDay;

  /// No description provided for @changeMyUpdate.
  ///
  /// In en, this message translates to:
  /// **'Change my update'**
  String get changeMyUpdate;

  /// No description provided for @takeItBack.
  ///
  /// In en, this message translates to:
  /// **'Take it back'**
  String get takeItBack;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @whoSeesIt.
  ///
  /// In en, this message translates to:
  /// **'Who sees it'**
  String get whoSeesIt;

  /// No description provided for @addToMyDay.
  ///
  /// In en, this message translates to:
  /// **'Add to my day'**
  String get addToMyDay;

  /// No description provided for @changeItFirst.
  ///
  /// In en, this message translates to:
  /// **'Change it first'**
  String get changeItFirst;

  /// No description provided for @notForMe.
  ///
  /// In en, this message translates to:
  /// **'Not for me'**
  String get notForMe;

  /// No description provided for @getDressed.
  ///
  /// In en, this message translates to:
  /// **'Get dressed'**
  String get getDressed;

  /// No description provided for @confirmAll.
  ///
  /// In en, this message translates to:
  /// **'Confirm all'**
  String get confirmAll;

  /// No description provided for @confirmSteps.
  ///
  /// In en, this message translates to:
  /// **'Confirm steps'**
  String get confirmSteps;

  /// No description provided for @dayByDay.
  ///
  /// In en, this message translates to:
  /// **'Day by day'**
  String get dayByDay;

  /// No description provided for @mostSteady.
  ///
  /// In en, this message translates to:
  /// **'Most steady'**
  String get mostSteady;

  /// No description provided for @worthALook.
  ///
  /// In en, this message translates to:
  /// **'Worth a look'**
  String get worthALook;

  /// No description provided for @bestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get bestDay;

  /// No description provided for @oneSmallThingForNextWeek.
  ///
  /// In en, this message translates to:
  /// **'One small thing for next week'**
  String get oneSmallThingForNextWeek;

  /// No description provided for @alarmForSundayFajr.
  ///
  /// In en, this message translates to:
  /// **'Alarm for Sunday Fajr'**
  String get alarmForSundayFajr;

  /// No description provided for @nothingIAmFine.
  ///
  /// In en, this message translates to:
  /// **'Nothing, I am fine'**
  String get nothingIAmFine;

  /// No description provided for @shareAsAPicture.
  ///
  /// In en, this message translates to:
  /// **'Share as a picture'**
  String get shareAsAPicture;

  /// No description provided for @yourWeek.
  ///
  /// In en, this message translates to:
  /// **'Your week'**
  String get yourWeek;

  /// No description provided for @guestsCameOver.
  ///
  /// In en, this message translates to:
  /// **'Guests came over'**
  String get guestsCameOver;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @care.
  ///
  /// In en, this message translates to:
  /// **'Care'**
  String get care;

  /// No description provided for @family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get family;

  /// No description provided for @forASeason.
  ///
  /// In en, this message translates to:
  /// **'For a season'**
  String get forASeason;

  /// No description provided for @ramadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get ramadan;

  /// No description provided for @fastingTaraweehQuran.
  ///
  /// In en, this message translates to:
  /// **'Fasting, Taraweeh, Quran'**
  String get fastingTaraweehQuran;

  /// No description provided for @examWeeks.
  ///
  /// In en, this message translates to:
  /// **'Exam weeks'**
  String get examWeeks;

  /// No description provided for @revisionBlocksSleepBreaks.
  ///
  /// In en, this message translates to:
  /// **'Revision blocks, sleep, breaks'**
  String get revisionBlocksSleepBreaks;

  /// No description provided for @readyRoutines.
  ///
  /// In en, this message translates to:
  /// **'Ready routines'**
  String get readyRoutines;

  /// No description provided for @addOneWithATap.
  ///
  /// In en, this message translates to:
  /// **'Add one with a tap'**
  String get addOneWithATap;

  /// No description provided for @morningAndNight.
  ///
  /// In en, this message translates to:
  /// **'Morning and night'**
  String get morningAndNight;

  /// No description provided for @bath.
  ///
  /// In en, this message translates to:
  /// **'Bath'**
  String get bath;

  /// No description provided for @everyDay2.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay2;

  /// No description provided for @drinkWater.
  ///
  /// In en, this message translates to:
  /// **'Drink water'**
  String get drinkWater;

  /// No description provided for @tidyUp.
  ///
  /// In en, this message translates to:
  /// **'Tidy up'**
  String get tidyUp;

  /// No description provided for @youCanChangeEveryTargetAndTime.
  ///
  /// In en, this message translates to:
  /// **'You can change every target and time later.'**
  String get youCanChangeEveryTargetAndTime;

  /// No description provided for @stretch.
  ///
  /// In en, this message translates to:
  /// **'Stretch'**
  String get stretch;

  /// No description provided for @everyNight.
  ///
  /// In en, this message translates to:
  /// **'Every night'**
  String get everyNight;

  /// No description provided for @revision.
  ///
  /// In en, this message translates to:
  /// **'Revision'**
  String get revision;

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @suhoorEnds.
  ///
  /// In en, this message translates to:
  /// **'suhoor ends'**
  String get suhoorEnds;

  /// No description provided for @iftar.
  ///
  /// In en, this message translates to:
  /// **'iftar'**
  String get iftar;

  /// No description provided for @fasts.
  ///
  /// In en, this message translates to:
  /// **'fasts'**
  String get fasts;

  /// No description provided for @todaysFast.
  ///
  /// In en, this message translates to:
  /// **'Today\'s fast'**
  String get todaysFast;

  /// No description provided for @logAtSunset.
  ///
  /// In en, this message translates to:
  /// **'Log at sunset'**
  String get logAtSunset;

  /// No description provided for @taraweeh.
  ///
  /// In en, this message translates to:
  /// **'Taraweeh'**
  String get taraweeh;

  /// No description provided for @afterIsha.
  ///
  /// In en, this message translates to:
  /// **'After Isha'**
  String get afterIsha;

  /// No description provided for @quran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get quran;

  /// No description provided for @pauseFastsAndPrayers.
  ///
  /// In en, this message translates to:
  /// **'Pause fasts and prayers'**
  String get pauseFastsAndPrayers;

  /// No description provided for @privateNeverShownToAnyone.
  ///
  /// In en, this message translates to:
  /// **'Private. Never shown to anyone.'**
  String get privateNeverShownToAnyone;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @followYourLocalMoonSighting.
  ///
  /// In en, this message translates to:
  /// **'Follow your local moon sighting'**
  String get followYourLocalMoonSighting;

  /// No description provided for @addedToYourDay.
  ///
  /// In en, this message translates to:
  /// **'Added to your day'**
  String get addedToYourDay;

  /// No description provided for @daysDone.
  ///
  /// In en, this message translates to:
  /// **'days done'**
  String get daysDone;

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get dayStreak;

  /// No description provided for @bestStreak.
  ///
  /// In en, this message translates to:
  /// **'best streak'**
  String get bestStreak;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @usualTime.
  ///
  /// In en, this message translates to:
  /// **'Usual time'**
  String get usualTime;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @travelIllnessOrABreak.
  ///
  /// In en, this message translates to:
  /// **'Travel, illness or a break'**
  String get travelIllnessOrABreak;

  /// No description provided for @shareWithSomeone.
  ///
  /// In en, this message translates to:
  /// **'Share with someone'**
  String get shareWithSomeone;

  /// No description provided for @theySeeOnlyThisRoutine.
  ///
  /// In en, this message translates to:
  /// **'They see only this routine'**
  String get theySeeOnlyThisRoutine;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @keepsAllHistory.
  ///
  /// In en, this message translates to:
  /// **'Keeps all history'**
  String get keepsAllHistory;

  /// No description provided for @toCome.
  ///
  /// In en, this message translates to:
  /// **'To come'**
  String get toCome;

  /// No description provided for @goalsAddUpByThemselvesFromWhat.
  ///
  /// In en, this message translates to:
  /// **'Goals add up by themselves from what you log.'**
  String get goalsAddUpByThemselvesFromWhat;

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get newGoal;

  /// No description provided for @goals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goals;

  /// No description provided for @pausedDaysAreNeutralTheyNeverCount.
  ///
  /// In en, this message translates to:
  /// **'Paused days are neutral. They never count as missed.'**
  String get pausedDaysAreNeutralTheyNeverCount;

  /// No description provided for @travel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get travel;

  /// No description provided for @illness.
  ///
  /// In en, this message translates to:
  /// **'Illness'**
  String get illness;

  /// No description provided for @aBreak.
  ///
  /// In en, this message translates to:
  /// **'A break'**
  String get aBreak;

  /// No description provided for @untilIReturn.
  ///
  /// In en, this message translates to:
  /// **'Until I return'**
  String get untilIReturn;

  /// No description provided for @someoneWithAPhone.
  ///
  /// In en, this message translates to:
  /// **'Someone with a phone'**
  String get someoneWithAPhone;

  /// No description provided for @theyAcceptYourInviteAndStayIn.
  ///
  /// In en, this message translates to:
  /// **'They accept your invite and stay in control'**
  String get theyAcceptYourInviteAndStayIn;

  /// No description provided for @aChildOnThisPhone.
  ///
  /// In en, this message translates to:
  /// **'A child on this phone'**
  String get aChildOnThisPhone;

  /// No description provided for @noAccountNeeded.
  ///
  /// In en, this message translates to:
  /// **'No account needed'**
  String get noAccountNeeded;

  /// No description provided for @theirName.
  ///
  /// In en, this message translates to:
  /// **'Their name'**
  String get theirName;

  /// No description provided for @theyAreMy.
  ///
  /// In en, this message translates to:
  /// **'They are my'**
  String get theyAreMy;

  /// No description provided for @parent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get parent;

  /// No description provided for @partner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get partner;

  /// No description provided for @brotherOrSister.
  ///
  /// In en, this message translates to:
  /// **'Brother or sister'**
  String get brotherOrSister;

  /// No description provided for @friend.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get friend;

  /// No description provided for @relative.
  ///
  /// In en, this message translates to:
  /// **'Relative'**
  String get relative;

  /// No description provided for @whoDoesTheRoutines.
  ///
  /// In en, this message translates to:
  /// **'Who does the routines?'**
  String get whoDoesTheRoutines;

  /// No description provided for @forThem.
  ///
  /// In en, this message translates to:
  /// **'For them'**
  String get forThem;

  /// No description provided for @bothOfUs.
  ///
  /// In en, this message translates to:
  /// **'Both of us'**
  String get bothOfUs;

  /// No description provided for @theyDoTheRoutinesYouSeeHow.
  ///
  /// In en, this message translates to:
  /// **'They do the routines. You see how it goes.'**
  String get theyDoTheRoutinesYouSeeHow;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @whoIsItFor.
  ///
  /// In en, this message translates to:
  /// **'Who is it for?'**
  String get whoIsItFor;

  /// No description provided for @archivedYourHistoryIsKept.
  ///
  /// In en, this message translates to:
  /// **'Archived. Your history is kept.'**
  String get archivedYourHistoryIsKept;

  /// No description provided for @howDoYouTrackIt.
  ///
  /// In en, this message translates to:
  /// **'How do you track it?'**
  String get howDoYouTrackIt;

  /// No description provided for @tick.
  ///
  /// In en, this message translates to:
  /// **'Tick'**
  String get tick;

  /// No description provided for @count.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get count;

  /// No description provided for @timer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timer;

  /// No description provided for @clockTime.
  ///
  /// In en, this message translates to:
  /// **'Clock time'**
  String get clockTime;

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get steps;

  /// No description provided for @doneOrNotDone.
  ///
  /// In en, this message translates to:
  /// **'Done or not done.'**
  String get doneOrNotDone;

  /// No description provided for @colour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colour;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @startAndEndDates.
  ///
  /// In en, this message translates to:
  /// **'Start and end dates'**
  String get startAndEndDates;

  /// No description provided for @startsTodayNoEnd.
  ///
  /// In en, this message translates to:
  /// **'Starts today, no end'**
  String get startsTodayNoEnd;

  /// No description provided for @followsMeWhenITravel.
  ///
  /// In en, this message translates to:
  /// **'Follows me when I travel'**
  String get followsMeWhenITravel;

  /// No description provided for @quickAmounts.
  ///
  /// In en, this message translates to:
  /// **'Quick amounts'**
  String get quickAmounts;

  /// No description provided for @changesStartTodayPastDaysKeepTheir.
  ///
  /// In en, this message translates to:
  /// **'Changes start today. Past days keep their old target.'**
  String get changesStartTodayPastDaysKeepTheir;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @editRoutine.
  ///
  /// In en, this message translates to:
  /// **'Edit routine'**
  String get editRoutine;

  /// No description provided for @aShortListDoneInOrder.
  ///
  /// In en, this message translates to:
  /// **'A short list done in order.'**
  String get aShortListDoneInOrder;

  /// No description provided for @aQuickAnswerLikeHowYouFeel.
  ///
  /// In en, this message translates to:
  /// **'A quick answer, like how you feel.'**
  String get aQuickAnswerLikeHowYouFeel;

  /// No description provided for @onWeekdays.
  ///
  /// In en, this message translates to:
  /// **'on weekdays'**
  String get onWeekdays;

  /// No description provided for @chooseADate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get chooseADate;

  /// No description provided for @followMeWhenITravel.
  ///
  /// In en, this message translates to:
  /// **'Follow me when I travel'**
  String get followMeWhenITravel;

  /// No description provided for @goodForCallsHome.
  ///
  /// In en, this message translates to:
  /// **'Good for calls home'**
  String get goodForCallsHome;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @whatIsIt.
  ///
  /// In en, this message translates to:
  /// **'What is it?'**
  String get whatIsIt;

  /// No description provided for @paySchoolFees.
  ///
  /// In en, this message translates to:
  /// **'Pay school fees'**
  String get paySchoolFees;

  /// No description provided for @oneTime.
  ///
  /// In en, this message translates to:
  /// **'One time'**
  String get oneTime;

  /// No description provided for @everyYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get everyYear;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @anyTime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get anyTime;

  /// No description provided for @noneYet.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get noneYet;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @oneDayBefore.
  ///
  /// In en, this message translates to:
  /// **'One day before'**
  String get oneDayBefore;

  /// No description provided for @taskOrDate.
  ///
  /// In en, this message translates to:
  /// **'Task or date'**
  String get taskOrDate;

  /// No description provided for @youPressSendYourself.
  ///
  /// In en, this message translates to:
  /// **'You press Send yourself'**
  String get youPressSendYourself;

  /// No description provided for @showMeFirst.
  ///
  /// In en, this message translates to:
  /// **'Show me first'**
  String get showMeFirst;

  /// No description provided for @aReminderLetsYouCheckItBefore.
  ///
  /// In en, this message translates to:
  /// **'A reminder lets you check it before it goes'**
  String get aReminderLetsYouCheckItBefore;

  /// No description provided for @include.
  ///
  /// In en, this message translates to:
  /// **'Include'**
  String get include;

  /// No description provided for @whatIFinished.
  ///
  /// In en, this message translates to:
  /// **'What I finished'**
  String get whatIFinished;

  /// No description provided for @whatIMissed.
  ///
  /// In en, this message translates to:
  /// **'What I missed'**
  String get whatIMissed;

  /// No description provided for @myReasons.
  ///
  /// In en, this message translates to:
  /// **'My reasons'**
  String get myReasons;

  /// No description provided for @moodAndNote.
  ///
  /// In en, this message translates to:
  /// **'Mood and note'**
  String get moodAndNote;

  /// No description provided for @prayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get prayers;

  /// No description provided for @offUnlessYouChooseIt.
  ///
  /// In en, this message translates to:
  /// **'Off unless you choose it'**
  String get offUnlessYouChooseIt;

  /// No description provided for @previewAnUpdate.
  ///
  /// In en, this message translates to:
  /// **'Preview an update'**
  String get previewAnUpdate;

  /// No description provided for @dailyUpdates.
  ///
  /// In en, this message translates to:
  /// **'Daily updates'**
  String get dailyUpdates;

  /// No description provided for @whatYouSendAboutYourDay.
  ///
  /// In en, this message translates to:
  /// **'What you send about your day'**
  String get whatYouSendAboutYourDay;

  /// No description provided for @prayersAreNotIncludedYouCanChange.
  ///
  /// In en, this message translates to:
  /// **'Prayers are not included. You can change that in Daily updates.'**
  String get prayersAreNotIncludedYouCanChange;

  /// No description provided for @yourUpdate.
  ///
  /// In en, this message translates to:
  /// **'Your update'**
  String get yourUpdate;

  /// No description provided for @yourDayIsSaved.
  ///
  /// In en, this message translates to:
  /// **'Your day is saved'**
  String get yourDayIsSaved;

  /// No description provided for @bedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get bedtime;

  /// No description provided for @yourPhoneSendsItIfThePhone.
  ///
  /// In en, this message translates to:
  /// **'Your phone sends it. If the phone is off or offline, it goes when it connects again.'**
  String get yourPhoneSendsItIfThePhone;

  /// No description provided for @opensYourPhonesShareMenu.
  ///
  /// In en, this message translates to:
  /// **'Opens your phone’s share menu'**
  String get opensYourPhonesShareMenu;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @tapASquareToChangeItDone.
  ///
  /// In en, this message translates to:
  /// **'Tap a square to change it: done, missed or excused.'**
  String get tapASquareToChangeItDone;

  /// No description provided for @missed2.
  ///
  /// In en, this message translates to:
  /// **'missed'**
  String get missed2;

  /// No description provided for @done3.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get done3;

  /// No description provided for @toCome2.
  ///
  /// In en, this message translates to:
  /// **'to come'**
  String get toCome2;

  /// No description provided for @fillInSeveralDays.
  ///
  /// In en, this message translates to:
  /// **'Fill in several days'**
  String get fillInSeveralDays;

  /// No description provided for @darkerDaysAreFullerDaysTapA.
  ///
  /// In en, this message translates to:
  /// **'Darker days are fuller days. Tap a month to open it.'**
  String get darkerDaysAreFullerDaysTapA;

  /// No description provided for @vsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'vs last month'**
  String get vsLastMonth;

  /// No description provided for @fullDays.
  ///
  /// In en, this message translates to:
  /// **'full days'**
  String get fullDays;

  /// No description provided for @whichDaysGoBest.
  ///
  /// In en, this message translates to:
  /// **'Which days go best?'**
  String get whichDaysGoBest;

  /// No description provided for @whatWeNoticed.
  ///
  /// In en, this message translates to:
  /// **'What we noticed'**
  String get whatWeNoticed;

  /// No description provided for @fajrSlipsOnSundays.
  ///
  /// In en, this message translates to:
  /// **'Fajr slips on Sundays'**
  String get fajrSlipsOnSundays;

  /// No description provided for @waterIsImproving.
  ///
  /// In en, this message translates to:
  /// **'Water is improving'**
  String get waterIsImproving;

  /// No description provided for @milestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get milestones;

  /// No description provided for @weekRecap.
  ///
  /// In en, this message translates to:
  /// **'Week recap'**
  String get weekRecap;

  /// No description provided for @makeUpPrayers.
  ///
  /// In en, this message translates to:
  /// **'Make-up prayers'**
  String get makeUpPrayers;

  /// No description provided for @pauseForTravelOrIllness.
  ///
  /// In en, this message translates to:
  /// **'Pause for travel or illness'**
  String get pauseForTravelOrIllness;

  /// No description provided for @excused2.
  ///
  /// In en, this message translates to:
  /// **'excused'**
  String get excused2;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @lastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get lastWeek;

  /// No description provided for @theseEntriesAreMarkedAddedLaterWith.
  ///
  /// In en, this message translates to:
  /// **'These entries are marked \"Added later\" with today’s time.'**
  String get theseEntriesAreMarkedAddedLaterWith;

  /// No description provided for @tapSquaresToChangeThem.
  ///
  /// In en, this message translates to:
  /// **'Tap squares to change them'**
  String get tapSquaresToChangeThem;

  /// No description provided for @stillToCome.
  ///
  /// In en, this message translates to:
  /// **'Still to come'**
  String get stillToCome;

  /// No description provided for @done4.
  ///
  /// In en, this message translates to:
  /// **'{v0}: {v1}% done'**
  String done4(Object v0, Object v1);

  /// No description provided for @firstFullDay.
  ///
  /// In en, this message translates to:
  /// **'First full day'**
  String get firstFullDay;

  /// No description provided for @backAgain.
  ///
  /// In en, this message translates to:
  /// **'Back again'**
  String get backAgain;

  /// No description provided for @returnedAfterAWeekAway.
  ///
  /// In en, this message translates to:
  /// **'Returned after a week away'**
  String get returnedAfterAWeekAway;

  /// No description provided for @anyDayWithAtLeastOneRoutine.
  ///
  /// In en, this message translates to:
  /// **'Any day with at least one routine counts'**
  String get anyDayWithAtLeastOneRoutine;

  /// No description provided for @theyStayYoursEvenAfterABreak.
  ///
  /// In en, this message translates to:
  /// **'They stay yours, even after a break'**
  String get theyStayYoursEvenAfterABreak;

  /// No description provided for @iWantToReach.
  ///
  /// In en, this message translates to:
  /// **'I want to reach'**
  String get iWantToReach;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get thisYear;

  /// No description provided for @savedMarkedAsAddedLater.
  ///
  /// In en, this message translates to:
  /// **'Saved. Marked as added later.'**
  String get savedMarkedAsAddedLater;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'{v0} left'**
  String left(Object v0);

  /// No description provided for @logOne.
  ///
  /// In en, this message translates to:
  /// **'Log one'**
  String get logOne;

  /// No description provided for @oneADay.
  ///
  /// In en, this message translates to:
  /// **'One a day'**
  String get oneADay;

  /// No description provided for @aPaceYouChoseChangeItAny.
  ///
  /// In en, this message translates to:
  /// **'A pace you chose. Change it any time.'**
  String get aPaceYouChoseChangeItAny;

  /// No description provided for @setStartingNumbers.
  ///
  /// In en, this message translates to:
  /// **'Set starting numbers'**
  String get setStartingNumbers;

  /// No description provided for @anEstimateIsFine.
  ///
  /// In en, this message translates to:
  /// **'An estimate is fine'**
  String get anEstimateIsFine;

  /// No description provided for @makingUpAPrayerNeverChangesThe.
  ///
  /// In en, this message translates to:
  /// **'Making up a prayer never changes the original day. For rulings, ask someone you trust.'**
  String get makingUpAPrayerNeverChangesThe;

  /// No description provided for @atYourOwnPace.
  ///
  /// In en, this message translates to:
  /// **'At your own pace'**
  String get atYourOwnPace;

  /// No description provided for @moonSightingDiffersByPlaceCorrectThe.
  ///
  /// In en, this message translates to:
  /// **'Moon sighting differs by place. Correct the date if needed.'**
  String get moonSightingDiffersByPlaceCorrectThe;

  /// No description provided for @hijriDate.
  ///
  /// In en, this message translates to:
  /// **'Hijri date'**
  String get hijriDate;

  /// No description provided for @peopleIHelp.
  ///
  /// In en, this message translates to:
  /// **'People I help'**
  String get peopleIHelp;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @here.
  ///
  /// In en, this message translates to:
  /// **'Here'**
  String get here;

  /// No description provided for @peopleWhoCareForMe.
  ///
  /// In en, this message translates to:
  /// **'People who care for me'**
  String get peopleWhoCareForMe;

  /// No description provided for @getsMyDailyUpdate.
  ///
  /// In en, this message translates to:
  /// **'Gets my daily update'**
  String get getsMyDailyUpdate;

  /// No description provided for @makeAPlanForSomeone.
  ///
  /// In en, this message translates to:
  /// **'Make a plan for someone'**
  String get makeAPlanForSomeone;

  /// No description provided for @everyoneUnderTheirOwnSky.
  ///
  /// In en, this message translates to:
  /// **'Everyone under their own sky'**
  String get everyoneUnderTheirOwnSky;

  /// No description provided for @enterACode.
  ///
  /// In en, this message translates to:
  /// **'Enter a code'**
  String get enterACode;

  /// No description provided for @you2.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you2;

  /// No description provided for @updates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updates;

  /// No description provided for @breakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get breakfast;

  /// No description provided for @medicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get medicine;

  /// No description provided for @dinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get dinner;

  /// No description provided for @sendAKindWord.
  ///
  /// In en, this message translates to:
  /// **'Send a kind word'**
  String get sendAKindWord;

  /// No description provided for @suggestARoutine.
  ///
  /// In en, this message translates to:
  /// **'Suggest a routine'**
  String get suggestARoutine;

  /// No description provided for @planSettings.
  ///
  /// In en, this message translates to:
  /// **'Plan settings'**
  String get planSettings;

  /// No description provided for @today2.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get today2;

  /// No description provided for @daysThisWeek.
  ///
  /// In en, this message translates to:
  /// **'days this week'**
  String get daysThisWeek;

  /// No description provided for @toConfirm.
  ///
  /// In en, this message translates to:
  /// **'to confirm'**
  String get toConfirm;

  /// No description provided for @startChildMode.
  ///
  /// In en, this message translates to:
  /// **'Start child mode'**
  String get startChildMode;

  /// No description provided for @bigPicturesNothingElseToTap.
  ///
  /// In en, this message translates to:
  /// **'Big pictures, nothing else to tap'**
  String get bigPicturesNothingElseToTap;

  /// No description provided for @editSteps.
  ///
  /// In en, this message translates to:
  /// **'Edit steps'**
  String get editSteps;

  /// No description provided for @morningBedtime.
  ///
  /// In en, this message translates to:
  /// **'Morning, bedtime'**
  String get morningBedtime;

  /// No description provided for @addAnotherParent.
  ///
  /// In en, this message translates to:
  /// **'Add another parent'**
  String get addAnotherParent;

  /// No description provided for @theyUseTheirOwnPhone.
  ///
  /// In en, this message translates to:
  /// **'They use their own phone'**
  String get theyUseTheirOwnPhone;

  /// No description provided for @onThisPhone.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get onThisPhone;

  /// No description provided for @sees.
  ///
  /// In en, this message translates to:
  /// **'Sees'**
  String get sees;

  /// No description provided for @dailyUpdateOnly.
  ///
  /// In en, this message translates to:
  /// **'Daily update only'**
  String get dailyUpdateOnly;

  /// No description provided for @since.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get since;

  /// No description provided for @pauseSharing.
  ///
  /// In en, this message translates to:
  /// **'Pause sharing'**
  String get pauseSharing;

  /// No description provided for @nothingNewIsSent.
  ///
  /// In en, this message translates to:
  /// **'Nothing new is sent'**
  String get nothingNewIsSent;

  /// No description provided for @safety.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get safety;

  /// No description provided for @reportOrBlockSomeone.
  ///
  /// In en, this message translates to:
  /// **'Report or block someone'**
  String get reportOrBlockSomeone;

  /// No description provided for @weNeverTellThem.
  ///
  /// In en, this message translates to:
  /// **'We never tell them'**
  String get weNeverTellThem;

  /// No description provided for @noOneCanBeAddedHereWithout.
  ///
  /// In en, this message translates to:
  /// **'No one can be added here without you.'**
  String get noOneCanBeAddedHereWithout;

  /// No description provided for @whoCanSeeMyDay.
  ///
  /// In en, this message translates to:
  /// **'Who can see my day'**
  String get whoCanSeeMyDay;

  /// No description provided for @fromOthers.
  ///
  /// In en, this message translates to:
  /// **'From others'**
  String get fromOthers;

  /// No description provided for @fromMe.
  ///
  /// In en, this message translates to:
  /// **'From me'**
  String get fromMe;

  /// No description provided for @oneUpdateADayAndOneReply.
  ///
  /// In en, this message translates to:
  /// **'One update a day and one reply each. This is not a chat.'**
  String get oneUpdateADayAndOneReply;

  /// No description provided for @seeAllUpdates.
  ///
  /// In en, this message translates to:
  /// **'See all updates'**
  String get seeAllUpdates;

  /// No description provided for @aGentleReminder.
  ///
  /// In en, this message translates to:
  /// **'A gentle reminder'**
  String get aGentleReminder;

  /// No description provided for @routine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get routine;

  /// No description provided for @fruit.
  ///
  /// In en, this message translates to:
  /// **'Fruit'**
  String get fruit;

  /// No description provided for @callAFriend.
  ///
  /// In en, this message translates to:
  /// **'Call a friend'**
  String get callAFriend;

  /// No description provided for @whyOptional.
  ///
  /// In en, this message translates to:
  /// **'Why? (optional)'**
  String get whyOptional;

  /// No description provided for @itMayHelpYourKnee.
  ///
  /// In en, this message translates to:
  /// **'It may help your knee'**
  String get itMayHelpYourKnee;

  /// No description provided for @sendSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Send suggestion'**
  String get sendSuggestion;

  /// No description provided for @routines.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get routines;

  /// No description provided for @suggestAnother.
  ///
  /// In en, this message translates to:
  /// **'Suggest another'**
  String get suggestAnother;

  /// No description provided for @myEveningSummary.
  ///
  /// In en, this message translates to:
  /// **'My evening summary'**
  String get myEveningSummary;

  /// No description provided for @inviteAnotherHelper.
  ///
  /// In en, this message translates to:
  /// **'Invite another helper'**
  String get inviteAnotherHelper;

  /// No description provided for @leaveThisPlan.
  ///
  /// In en, this message translates to:
  /// **'Leave this plan'**
  String get leaveThisPlan;

  /// No description provided for @accessEndsWhenBothPhonesAreOnline.
  ///
  /// In en, this message translates to:
  /// **'Access ends when both phones are online. No reason is shown to the other person.'**
  String get accessEndsWhenBothPhonesAreOnline;

  /// No description provided for @yesEndIt.
  ///
  /// In en, this message translates to:
  /// **'Yes, end it'**
  String get yesEndIt;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @areYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// No description provided for @nameOrNickname.
  ///
  /// In en, this message translates to:
  /// **'Name or nickname'**
  String get nameOrNickname;

  /// No description provided for @pictureSteps.
  ///
  /// In en, this message translates to:
  /// **'Picture steps'**
  String get pictureSteps;

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @wakeUpBrushDressBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Wake up, brush, dress, breakfast'**
  String get wakeUpBrushDressBreakfast;

  /// No description provided for @tidyBathTeethStory.
  ///
  /// In en, this message translates to:
  /// **'Tidy, bath, teeth, story'**
  String get tidyBathTeethStory;

  /// No description provided for @afterSchool.
  ///
  /// In en, this message translates to:
  /// **'After school'**
  String get afterSchool;

  /// No description provided for @snackHomeworkPlay.
  ///
  /// In en, this message translates to:
  /// **'Snack, homework, play'**
  String get snackHomeworkPlay;

  /// No description provided for @iConfirmFinishedSteps.
  ///
  /// In en, this message translates to:
  /// **'I confirm finished steps'**
  String get iConfirmFinishedSteps;

  /// No description provided for @offMeansTheyCountAtOnce.
  ///
  /// In en, this message translates to:
  /// **'Off means they count at once'**
  String get offMeansTheyCountAtOnce;

  /// No description provided for @noAccountEmailOrBirthDateIs.
  ///
  /// In en, this message translates to:
  /// **'No account, email or birth date is needed.'**
  String get noAccountEmailOrBirthDateIs;

  /// No description provided for @addAChild.
  ///
  /// In en, this message translates to:
  /// **'Add a child'**
  String get addAChild;

  /// No description provided for @staysOnYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Stays on your phone'**
  String get staysOnYourPhone;

  /// No description provided for @youBothDoThemAndSeeEach.
  ///
  /// In en, this message translates to:
  /// **'You both do them and see each other. This feels fairer and often lasts longer.'**
  String get youBothDoThemAndSeeEach;

  /// No description provided for @whatWouldHelp.
  ///
  /// In en, this message translates to:
  /// **'What would help {v0}?'**
  String whatWouldHelp(Object v0);

  /// No description provided for @howAreYouToday.
  ///
  /// In en, this message translates to:
  /// **'How are you today?'**
  String get howAreYouToday;

  /// No description provided for @readTogether.
  ///
  /// In en, this message translates to:
  /// **'Read together'**
  String get readTogether;

  /// No description provided for @callHome.
  ///
  /// In en, this message translates to:
  /// **'Call home'**
  String get callHome;

  /// No description provided for @writeMyOwn.
  ///
  /// In en, this message translates to:
  /// **'Write my own'**
  String get writeMyOwn;

  /// No description provided for @startSmallThreeOrFourRoutinesAre.
  ///
  /// In en, this message translates to:
  /// **'Start small. Three or four routines are easier to accept.'**
  String get startSmallThreeOrFourRoutinesAre;

  /// No description provided for @waterThePlants.
  ///
  /// In en, this message translates to:
  /// **'Water the plants'**
  String get waterThePlants;

  /// No description provided for @addToThePlan.
  ///
  /// In en, this message translates to:
  /// **'Add to the plan'**
  String get addToThePlan;

  /// No description provided for @writeYourOwn.
  ///
  /// In en, this message translates to:
  /// **'Write your own'**
  String get writeYourOwn;

  /// No description provided for @timesAreInTheirLocalTime.
  ///
  /// In en, this message translates to:
  /// **'Times are in their local time'**
  String get timesAreInTheirLocalTime;

  /// No description provided for @youWillSee.
  ///
  /// In en, this message translates to:
  /// **'You will see'**
  String get youWillSee;

  /// No description provided for @whatIsDoneAndWhen.
  ///
  /// In en, this message translates to:
  /// **'What is done, and when'**
  String get whatIsDoneAndWhen;

  /// No description provided for @reasonsTheyChooseToShare.
  ///
  /// In en, this message translates to:
  /// **'Reasons they choose to share'**
  String get reasonsTheyChooseToShare;

  /// No description provided for @theirDailyUpdate.
  ///
  /// In en, this message translates to:
  /// **'Their daily update'**
  String get theirDailyUpdate;

  /// No description provided for @youWillNeverSee.
  ///
  /// In en, this message translates to:
  /// **'You will never see'**
  String get youWillNeverSee;

  /// No description provided for @theirOtherRoutinesAndPrayers.
  ///
  /// In en, this message translates to:
  /// **'Their other routines and prayers'**
  String get theirOtherRoutinesAndPrayers;

  /// No description provided for @locationMessagesOrPhoneUse.
  ///
  /// In en, this message translates to:
  /// **'Location, messages or phone use'**
  String get locationMessagesOrPhoneUse;

  /// No description provided for @makeTheInvite.
  ///
  /// In en, this message translates to:
  /// **'Make the invite'**
  String get makeTheInvite;

  /// No description provided for @timesAndSharing.
  ///
  /// In en, this message translates to:
  /// **'Times and sharing'**
  String get timesAndSharing;

  /// No description provided for @inTheirLocalTime.
  ///
  /// In en, this message translates to:
  /// **'In their local time'**
  String get inTheirLocalTime;

  /// No description provided for @noon.
  ///
  /// In en, this message translates to:
  /// **'Noon'**
  String get noon;

  /// No description provided for @afternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get afternoon;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite {v0}'**
  String invite(Object v0);

  /// No description provided for @inviteQrCode.
  ///
  /// In en, this message translates to:
  /// **'Invite QR code'**
  String get inviteQrCode;

  /// No description provided for @addAShortMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a short message'**
  String get addAShortMessage;

  /// No description provided for @iMadeThisForYouTryIt.
  ///
  /// In en, this message translates to:
  /// **'I made this for you. Try it with me?'**
  String get iMadeThisForYouTryIt;

  /// No description provided for @sendTheLink.
  ///
  /// In en, this message translates to:
  /// **'Send the link'**
  String get sendTheLink;

  /// No description provided for @copyTheLink.
  ///
  /// In en, this message translates to:
  /// **'Copy the link'**
  String get copyTheLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @planFor.
  ///
  /// In en, this message translates to:
  /// **'Plan for {v0}'**
  String planFor(Object v0);

  /// No description provided for @nothingIsTrackedUntilTheyAccept.
  ///
  /// In en, this message translates to:
  /// **'Nothing is tracked until they accept.'**
  String get nothingIsTrackedUntilTheyAccept;

  /// No description provided for @suggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get suggested;

  /// No description provided for @showTheInviteAgain.
  ///
  /// In en, this message translates to:
  /// **'Show the invite again'**
  String get showTheInviteAgain;

  /// No description provided for @changeThePlan.
  ///
  /// In en, this message translates to:
  /// **'Change the plan'**
  String get changeThePlan;

  /// No description provided for @beforeTheyAccept.
  ///
  /// In en, this message translates to:
  /// **'Before they accept'**
  String get beforeTheyAccept;

  /// No description provided for @cancelTheInvite.
  ///
  /// In en, this message translates to:
  /// **'Cancel the invite'**
  String get cancelTheInvite;

  /// No description provided for @theLinkStopsWorking.
  ///
  /// In en, this message translates to:
  /// **'The link stops working'**
  String get theLinkStopsWorking;

  /// No description provided for @waitingForAnAnswer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an answer'**
  String get waitingForAnAnswer;

  /// No description provided for @inviteCancelled.
  ///
  /// In en, this message translates to:
  /// **'Invite cancelled'**
  String get inviteCancelled;

  /// No description provided for @chooseWhatYouWant.
  ///
  /// In en, this message translates to:
  /// **'Choose what you want'**
  String get chooseWhatYouWant;

  /// No description provided for @theseRoutinesAndTheirTimes.
  ///
  /// In en, this message translates to:
  /// **'These routines and their times'**
  String get theseRoutinesAndTheirTimes;

  /// No description provided for @yourDailyUpdateIfYouSendIt.
  ///
  /// In en, this message translates to:
  /// **'Your daily update, if you send it'**
  String get yourDailyUpdateIfYouSendIt;

  /// No description provided for @anythingElseInYourApp.
  ///
  /// In en, this message translates to:
  /// **'Anything else in your app'**
  String get anythingElseInYourApp;

  /// No description provided for @yourLocationOrYourPhoneUse.
  ///
  /// In en, this message translates to:
  /// **'Your location or your phone use'**
  String get yourLocationOrYourPhoneUse;

  /// No description provided for @youCanPauseOrLeaveAtAny.
  ///
  /// In en, this message translates to:
  /// **'You can pause or leave at any time.'**
  String get youCanPauseOrLeaveAtAny;

  /// No description provided for @acceptThese.
  ///
  /// In en, this message translates to:
  /// **'Accept these'**
  String get acceptThese;

  /// No description provided for @noThanks.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get noThanks;

  /// No description provided for @whatIsWrong.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get whatIsWrong;

  /// No description provided for @unkindOrThreateningWords.
  ///
  /// In en, this message translates to:
  /// **'Unkind or threatening words'**
  String get unkindOrThreateningWords;

  /// No description provided for @pressureToShareOrLogThings.
  ///
  /// In en, this message translates to:
  /// **'Pressure to share or log things'**
  String get pressureToShareOrLogThings;

  /// No description provided for @iDoNotKnowThisPerson.
  ///
  /// In en, this message translates to:
  /// **'I do not know this person'**
  String get iDoNotKnowThisPerson;

  /// No description provided for @somethingElse.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get somethingElse;

  /// No description provided for @tellUsMoreOptional.
  ///
  /// In en, this message translates to:
  /// **'Tell us more (optional)'**
  String get tellUsMoreOptional;

  /// No description provided for @onlyOurSupportSeesThis.
  ///
  /// In en, this message translates to:
  /// **'Only our support sees this'**
  String get onlyOurSupportSeesThis;

  /// No description provided for @ifYouAreInDangerContactLocal.
  ///
  /// In en, this message translates to:
  /// **'If you are in danger, contact local emergency services or someone you trust.'**
  String get ifYouAreInDangerContactLocal;

  /// No description provided for @blockAndReport.
  ///
  /// In en, this message translates to:
  /// **'Block and report'**
  String get blockAndReport;

  /// No description provided for @onlyBlock.
  ///
  /// In en, this message translates to:
  /// **'Only block'**
  String get onlyBlock;

  /// No description provided for @reportOrBlock.
  ///
  /// In en, this message translates to:
  /// **'Report or block'**
  String get reportOrBlock;

  /// No description provided for @updateRemoved.
  ///
  /// In en, this message translates to:
  /// **'Update removed'**
  String get updateRemoved;

  /// No description provided for @sharingPaused.
  ///
  /// In en, this message translates to:
  /// **'Sharing paused'**
  String get sharingPaused;

  /// No description provided for @blockedTheyCanNoLongerSeeYour.
  ///
  /// In en, this message translates to:
  /// **'Blocked. They can no longer see your day.'**
  String get blockedTheyCanNoLongerSeeYour;

  /// No description provided for @holdForAGrownUp.
  ///
  /// In en, this message translates to:
  /// **'Hold for a grown-up'**
  String get holdForAGrownUp;

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmed;

  /// No description provided for @app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get app;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeColourTextSize.
  ///
  /// In en, this message translates to:
  /// **'Theme, colour, text size'**
  String get themeColourTextSize;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @languageDatesTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Language, dates, time zone'**
  String get languageDatesTimeZone;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @soundQuietHoursCheck.
  ///
  /// In en, this message translates to:
  /// **'Sound, quiet hours, check'**
  String get soundQuietHoursCheck;

  /// No description provided for @prayerAndHijri.
  ///
  /// In en, this message translates to:
  /// **'Prayer and Hijri'**
  String get prayerAndHijri;

  /// No description provided for @timesMethodRamadan.
  ///
  /// In en, this message translates to:
  /// **'Times, method, Ramadan'**
  String get timesMethodRamadan;

  /// No description provided for @sharingAndPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Sharing and privacy'**
  String get sharingAndPrivacy;

  /// No description provided for @sendYourDayByHandOrBy.
  ///
  /// In en, this message translates to:
  /// **'Send your day, by hand or by itself'**
  String get sendYourDayByHandOrBy;

  /// No description provided for @privacyAndSecurity.
  ///
  /// In en, this message translates to:
  /// **'Privacy and security'**
  String get privacyAndSecurity;

  /// No description provided for @appLockHiddenReminders.
  ///
  /// In en, this message translates to:
  /// **'App lock, hidden reminders'**
  String get appLockHiddenReminders;

  /// No description provided for @dataAndBackup.
  ///
  /// In en, this message translates to:
  /// **'Data and backup'**
  String get dataAndBackup;

  /// No description provided for @exportRestoreDelete.
  ///
  /// In en, this message translates to:
  /// **'Export, restore, delete'**
  String get exportRestoreDelete;

  /// No description provided for @helpAndLegal.
  ///
  /// In en, this message translates to:
  /// **'Help and legal'**
  String get helpAndLegal;

  /// No description provided for @helpAndSupport.
  ///
  /// In en, this message translates to:
  /// **'Help and support'**
  String get helpAndSupport;

  /// No description provided for @questionsContactUs.
  ///
  /// In en, this message translates to:
  /// **'Questions, contact us'**
  String get questionsContactUs;

  /// No description provided for @aboutDaytwine.
  ///
  /// In en, this message translates to:
  /// **'About Daytwine'**
  String get aboutDaytwine;

  /// No description provided for @versionWhatIsNew.
  ///
  /// In en, this message translates to:
  /// **'Version, what is new'**
  String get versionWhatIsNew;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get termsOfUse;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @sameAsPhone.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get sameAsPhone;

  /// No description provided for @petrol.
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get petrol;

  /// No description provided for @indigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get indigo;

  /// No description provided for @forest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get forest;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @large.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get large;

  /// No description provided for @lessMotion.
  ///
  /// In en, this message translates to:
  /// **'Less motion'**
  String get lessMotion;

  /// No description provided for @stopsMovingPictures.
  ///
  /// In en, this message translates to:
  /// **'Stops moving pictures'**
  String get stopsMovingPictures;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @reminderCheck.
  ///
  /// In en, this message translates to:
  /// **'Reminder check'**
  String get reminderCheck;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @groupRemindersTogether.
  ///
  /// In en, this message translates to:
  /// **'Group reminders together'**
  String get groupRemindersTogether;

  /// No description provided for @quietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get quietHours;

  /// No description provided for @quietAtNight.
  ///
  /// In en, this message translates to:
  /// **'Quiet at night'**
  String get quietAtNight;

  /// No description provided for @whatTheyLookLike.
  ///
  /// In en, this message translates to:
  /// **'What they look like'**
  String get whatTheyLookLike;

  /// No description provided for @cityAndMethod.
  ///
  /// In en, this message translates to:
  /// **'City and method'**
  String get cityAndMethod;

  /// No description provided for @adjustMinutes.
  ///
  /// In en, this message translates to:
  /// **'Adjust minutes'**
  String get adjustMinutes;

  /// No description provided for @noChanges.
  ///
  /// In en, this message translates to:
  /// **'No changes'**
  String get noChanges;

  /// No description provided for @showHijriDate.
  ///
  /// In en, this message translates to:
  /// **'Show Hijri date'**
  String get showHijriDate;

  /// No description provided for @jumuahOnFridays.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah on Fridays'**
  String get jumuahOnFridays;

  /// No description provided for @inPlaceOfDhuhr.
  ///
  /// In en, this message translates to:
  /// **'In place of Dhuhr'**
  String get inPlaceOfDhuhr;

  /// No description provided for @askAboutCongregation.
  ///
  /// In en, this message translates to:
  /// **'Ask about congregation'**
  String get askAboutCongregation;

  /// No description provided for @aSmallExtraStep.
  ///
  /// In en, this message translates to:
  /// **'A small extra step'**
  String get aSmallExtraStep;

  /// No description provided for @ramadanMode.
  ///
  /// In en, this message translates to:
  /// **'Ramadan mode'**
  String get ramadanMode;

  /// No description provided for @asksYouBeforeItStarts.
  ///
  /// In en, this message translates to:
  /// **'Asks you before it starts'**
  String get asksYouBeforeItStarts;

  /// No description provided for @pausePrayersAndFasts.
  ///
  /// In en, this message translates to:
  /// **'Pause prayers and fasts'**
  String get pausePrayersAndFasts;

  /// No description provided for @privateToYou.
  ///
  /// In en, this message translates to:
  /// **'Private to you'**
  String get privateToYou;

  /// No description provided for @youCanTurnTheWholePrayerPart.
  ///
  /// In en, this message translates to:
  /// **'You can turn the whole prayer part off in Ready routines.'**
  String get youCanTurnTheWholePrayerPart;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @fingerprintFaceOrPin.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint, face or PIN'**
  String get fingerprintFaceOrPin;

  /// No description provided for @hideWordsInReminders.
  ///
  /// In en, this message translates to:
  /// **'Hide words in reminders'**
  String get hideWordsInReminders;

  /// No description provided for @showsOnlyYouHaveAReminder.
  ///
  /// In en, this message translates to:
  /// **'Shows only \"You have a reminder\"'**
  String get showsOnlyYouHaveAReminder;

  /// No description provided for @shareUsageStatistics.
  ///
  /// In en, this message translates to:
  /// **'Share usage statistics'**
  String get shareUsageStatistics;

  /// No description provided for @countsOnlyNeverNamesOrNotes.
  ///
  /// In en, this message translates to:
  /// **'Counts only. Never names or notes.'**
  String get countsOnlyNeverNamesOrNotes;

  /// No description provided for @daytwineNeverAsksForYourLocationIn.
  ///
  /// In en, this message translates to:
  /// **'Daytwine never asks for your location in the background, contacts, camera or messages.'**
  String get daytwineNeverAsksForYourLocationIn;

  /// No description provided for @syncAndBackup.
  ///
  /// In en, this message translates to:
  /// **'Sync and backup'**
  String get syncAndBackup;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @everythingIsUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Everything is up to date'**
  String get everythingIsUpToDate;

  /// No description provided for @yourCopy.
  ///
  /// In en, this message translates to:
  /// **'Your copy'**
  String get yourCopy;

  /// No description provided for @exportAsATable.
  ///
  /// In en, this message translates to:
  /// **'Export as a table'**
  String get exportAsATable;

  /// No description provided for @csvOpensInExcelOrSheets.
  ///
  /// In en, this message translates to:
  /// **'CSV, opens in Excel or Sheets'**
  String get csvOpensInExcelOrSheets;

  /// No description provided for @saveABackupFile.
  ///
  /// In en, this message translates to:
  /// **'Save a backup file'**
  String get saveABackupFile;

  /// No description provided for @protectedWithAPassword.
  ///
  /// In en, this message translates to:
  /// **'Protected with a password'**
  String get protectedWithAPassword;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @clearThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Clear this phone'**
  String get clearThisPhone;

  /// No description provided for @syncedDataStaysInYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Synced data stays in your account'**
  String get syncedDataStaysInYourAccount;

  /// No description provided for @commonQuestions.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get commonQuestions;

  /// No description provided for @whyDidAReminderComeLate.
  ///
  /// In en, this message translates to:
  /// **'Why did a reminder come late?'**
  String get whyDidAReminderComeLate;

  /// No description provided for @doesItWorkWithoutInternet.
  ///
  /// In en, this message translates to:
  /// **'Does it work without internet?'**
  String get doesItWorkWithoutInternet;

  /// No description provided for @canSomeoneSeeMyPrayers.
  ///
  /// In en, this message translates to:
  /// **'Can someone see my prayers?'**
  String get canSomeoneSeeMyPrayers;

  /// No description provided for @howDoIFixAPastDay.
  ///
  /// In en, this message translates to:
  /// **'How do I fix a past day?'**
  String get howDoIFixAPastDay;

  /// No description provided for @whatHappensIfIChangePhones.
  ///
  /// In en, this message translates to:
  /// **'What happens if I change phones?'**
  String get whatHappensIfIChangePhones;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @writeToUs.
  ///
  /// In en, this message translates to:
  /// **'Write to us'**
  String get writeToUs;

  /// No description provided for @weAnswerByEmail.
  ///
  /// In en, this message translates to:
  /// **'We answer by email'**
  String get weAnswerByEmail;

  /// No description provided for @suggestAFeatureOrLanguage.
  ///
  /// In en, this message translates to:
  /// **'Suggest a feature or language'**
  String get suggestAFeatureOrLanguage;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @whatIsNew.
  ///
  /// In en, this message translates to:
  /// **'What is new'**
  String get whatIsNew;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @rateTheApp.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get rateTheApp;

  /// No description provided for @legal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legal;

  /// No description provided for @healthNotice.
  ///
  /// In en, this message translates to:
  /// **'Health notice'**
  String get healthNotice;

  /// No description provided for @openSourceLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get openSourceLicences;

  /// No description provided for @legalPagesAreShownInEnglishUntil.
  ///
  /// In en, this message translates to:
  /// **'Legal pages are shown in English until the Urdu text is checked by a professional.'**
  String get legalPagesAreShownInEnglishUntil;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @signedOutYouCanKeepUsingThe.
  ///
  /// In en, this message translates to:
  /// **'Signed out. You can keep using the app.'**
  String get signedOutYouCanKeepUsingThe;

  /// No description provided for @thisCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone'**
  String get thisCannotBeUndone;

  /// No description provided for @yourAccountAndProfile.
  ///
  /// In en, this message translates to:
  /// **'Your account and profile'**
  String get yourAccountAndProfile;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleted;

  /// No description provided for @yourRoutinesAndHistory.
  ///
  /// In en, this message translates to:
  /// **'Your routines and history'**
  String get yourRoutinesAndHistory;

  /// No description provided for @updatesAndRepliesYouSent.
  ///
  /// In en, this message translates to:
  /// **'Updates and replies you sent'**
  String get updatesAndRepliesYouSent;

  /// No description provided for @peopleYouHelp.
  ///
  /// In en, this message translates to:
  /// **'People you help'**
  String get peopleYouHelp;

  /// No description provided for @theyKeepTheirOwnHistory.
  ///
  /// In en, this message translates to:
  /// **'They keep their own history'**
  String get theyKeepTheirOwnHistory;

  /// No description provided for @kept.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get kept;

  /// No description provided for @exportMyDataFirst.
  ///
  /// In en, this message translates to:
  /// **'Export my data first'**
  String get exportMyDataFirst;

  /// No description provided for @wantABreakInsteadYouCanPause.
  ///
  /// In en, this message translates to:
  /// **'Want a break instead? You can pause everything or sign out.'**
  String get wantABreakInsteadYouCanPause;

  /// No description provided for @keepMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get keepMyAccount;

  /// No description provided for @notificationsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Notifications allowed'**
  String get notificationsAllowed;

  /// No description provided for @exactTimeAllowed.
  ///
  /// In en, this message translates to:
  /// **'Exact time allowed'**
  String get exactTimeAllowed;

  /// No description provided for @batteryLimits.
  ///
  /// In en, this message translates to:
  /// **'Battery limits'**
  String get batteryLimits;

  /// No description provided for @somePhonesStopRemindersToSaveBattery.
  ///
  /// In en, this message translates to:
  /// **'Some phones stop reminders to save battery'**
  String get somePhonesStopRemindersToSaveBattery;

  /// No description provided for @onXiaomiOppoAndHuaweiPhonesAlso.
  ///
  /// In en, this message translates to:
  /// **'On Xiaomi, Oppo and Huawei phones, also allow \"Autostart\" for Daytwine.'**
  String get onXiaomiOppoAndHuaweiPhonesAlso;

  /// No description provided for @sendATestReminder.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder'**
  String get sendATestReminder;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get upToDate;

  /// No description provided for @exportSavedToYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Export saved to your phone'**
  String get exportSavedToYourPhone;

  /// No description provided for @withoutThisPasswordNobodyCanOpenThe.
  ///
  /// In en, this message translates to:
  /// **'Without this password, nobody can open the file. We cannot reset it.'**
  String get withoutThisPasswordNobodyCanOpenThe;

  /// No description provided for @saveTheFile.
  ///
  /// In en, this message translates to:
  /// **'Save the file'**
  String get saveTheFile;

  /// No description provided for @saveABackup.
  ///
  /// In en, this message translates to:
  /// **'Save a backup'**
  String get saveABackup;

  /// No description provided for @yourAccountAndSyncedDataStaySafe.
  ///
  /// In en, this message translates to:
  /// **'Your account and synced data stay safe. Anything not yet synced is lost.'**
  String get yourAccountAndSyncedDataStaySafe;

  /// No description provided for @clearThisPhone2.
  ///
  /// In en, this message translates to:
  /// **'Clear this phone?'**
  String get clearThisPhone2;

  /// No description provided for @typeDelete.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE'**
  String get typeDelete;

  /// No description provided for @youMayBeAskedToSignIn.
  ///
  /// In en, this message translates to:
  /// **'You may be asked to sign in once more.'**
  String get youMayBeAskedToSignIn;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// No description provided for @confirmItIsYou.
  ///
  /// In en, this message translates to:
  /// **'Confirm it is you'**
  String get confirmItIsYou;

  /// No description provided for @yourAccountIsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account is deleted'**
  String get yourAccountIsDeleted;

  /// No description provided for @syncedDataIsRemovedFromOurServers.
  ///
  /// In en, this message translates to:
  /// **'Synced data is removed from our servers. Copies in system backups can take longer to disappear. The app on this phone is now empty.'**
  String get syncedDataIsRemovedFromOurServers;

  /// No description provided for @startAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get startAgain;

  /// No description provided for @somePhonesStopAppsToSaveBattery.
  ///
  /// In en, this message translates to:
  /// **'Some phones stop apps to save battery. Open Reminders, then Reminder check, and follow the steps for your phone.'**
  String get somePhonesStopAppsToSaveBattery;

  /// No description provided for @yesLoggingRemindersAndHistoryWorkOffline.
  ///
  /// In en, this message translates to:
  /// **'Yes. Logging, reminders and history work offline. Updates to other people go out when you connect.'**
  String get yesLoggingRemindersAndHistoryWorkOffline;

  /// No description provided for @noUnlessYouAddThemToA.
  ///
  /// In en, this message translates to:
  /// **'No, unless you add them to a plan or turn them on in Daily updates.'**
  String get noUnlessYouAddThemToA;

  /// No description provided for @openCalendarChooseWeekAndTapThe.
  ///
  /// In en, this message translates to:
  /// **'Open Calendar, choose Week, and tap the square.'**
  String get openCalendarChooseWeekAndTapThe;

  /// No description provided for @signInOnTheNewPhoneOr.
  ///
  /// In en, this message translates to:
  /// **'Sign in on the new phone, or restore a backup file.'**
  String get signInOnTheNewPhoneOr;

  /// No description provided for @problem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get problem;

  /// No description provided for @question.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get question;

  /// No description provided for @idea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get idea;

  /// No description provided for @whatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get whatHappened;

  /// No description provided for @tellUsInAFewWords.
  ///
  /// In en, this message translates to:
  /// **'Tell us in a few words'**
  String get tellUsInAFewWords;

  /// No description provided for @addPhoneDetails.
  ///
  /// In en, this message translates to:
  /// **'Add phone details'**
  String get addPhoneDetails;

  /// No description provided for @phoneModelAndAppVersionOnly.
  ///
  /// In en, this message translates to:
  /// **'Phone model and app version only'**
  String get phoneModelAndAppVersionOnly;

  /// No description provided for @doNotSendPasswordsOrPrivateNotes.
  ///
  /// In en, this message translates to:
  /// **'Do not send passwords or private notes.'**
  String get doNotSendPasswordsOrPrivateNotes;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @opensYourEmailApp.
  ///
  /// In en, this message translates to:
  /// **'Opens your email app'**
  String get opensYourEmailApp;

  /// No description provided for @sendYourDayAndGetAStamp.
  ///
  /// In en, this message translates to:
  /// **'Send your day and get a stamp back'**
  String get sendYourDayAndGetAStamp;

  /// No description provided for @plansForPeopleYouLove.
  ///
  /// In en, this message translates to:
  /// **'Plans for people you love'**
  String get plansForPeopleYouLove;

  /// No description provided for @theyAcceptTheyStayInControl.
  ///
  /// In en, this message translates to:
  /// **'They accept, they stay in control'**
  String get theyAcceptTheyStayInControl;

  /// No description provided for @worksOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get worksOffline;

  /// No description provided for @everythingImportantWithoutInternet.
  ///
  /// In en, this message translates to:
  /// **'Everything important, without internet'**
  String get everythingImportantWithoutInternet;

  /// No description provided for @opensInYourBrowser.
  ///
  /// In en, this message translates to:
  /// **'Opens in your browser'**
  String get opensInYourBrowser;

  /// No description provided for @opensGooglePlay.
  ///
  /// In en, this message translates to:
  /// **'Opens Google Play'**
  String get opensGooglePlay;

  /// No description provided for @notAMedicalDevice.
  ///
  /// In en, this message translates to:
  /// **'Not a medical device'**
  String get notAMedicalDevice;

  /// No description provided for @daytwineDoesNotDiagnoseTreatCureOr.
  ///
  /// In en, this message translates to:
  /// **'Daytwine does not diagnose, treat, cure or prevent any condition. Medicine reminders are plain reminders. They do not check doses or interactions.'**
  String get daytwineDoesNotDiagnoseTreatCureOr;

  /// No description provided for @alwaysFollowYourDoctorOrPharmacistIn.
  ///
  /// In en, this message translates to:
  /// **'Always follow your doctor or pharmacist. In an emergency, contact local emergency services.'**
  String get alwaysFollowYourDoctorOrPharmacistIn;

  /// No description provided for @readexProFont.
  ///
  /// In en, this message translates to:
  /// **'Readex Pro font'**
  String get readexProFont;

  /// No description provided for @silOpenFontLicense.
  ///
  /// In en, this message translates to:
  /// **'SIL Open Font License'**
  String get silOpenFontLicense;

  /// No description provided for @cityList.
  ///
  /// In en, this message translates to:
  /// **'City list'**
  String get cityList;

  /// No description provided for @dailyUpdateArrives.
  ///
  /// In en, this message translates to:
  /// **'Daily update arrives'**
  String get dailyUpdateArrives;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @beforeYourUpdateGoes.
  ///
  /// In en, this message translates to:
  /// **'Before your update goes'**
  String get beforeYourUpdateGoes;

  /// No description provided for @tapToCheckItFirst.
  ///
  /// In en, this message translates to:
  /// **'Tap to check it first'**
  String get tapToCheckItFirst;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @sendNow.
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get sendNow;

  /// No description provided for @homeScreenWidget.
  ///
  /// In en, this message translates to:
  /// **'Home screen widget'**
  String get homeScreenWidget;

  /// No description provided for @walkAfterDinner.
  ///
  /// In en, this message translates to:
  /// **'Walk after dinner'**
  String get walkAfterDinner;

  /// No description provided for @sevenPacks.
  ///
  /// In en, this message translates to:
  /// **'Seven packs'**
  String get sevenPacks;

  /// No description provided for @somethingWithADueDate.
  ///
  /// In en, this message translates to:
  /// **'Something with a due date'**
  String get somethingWithADueDate;

  /// No description provided for @moreSettings.
  ///
  /// In en, this message translates to:
  /// **'More settings'**
  String get moreSettings;

  /// No description provided for @typeColourDates.
  ///
  /// In en, this message translates to:
  /// **'Type, colour, dates'**
  String get typeColourDates;

  /// No description provided for @planForSomeoneElse.
  ///
  /// In en, this message translates to:
  /// **'Plan for someone else'**
  String get planForSomeoneElse;

  /// No description provided for @whatWouldYouLikeToKeepUp.
  ///
  /// In en, this message translates to:
  /// **'What would you like to keep up?'**
  String get whatWouldYouLikeToKeepUp;

  /// No description provided for @anyTimeToday.
  ///
  /// In en, this message translates to:
  /// **'Any time today'**
  String get anyTimeToday;

  /// No description provided for @timeSaved.
  ///
  /// In en, this message translates to:
  /// **'Time saved'**
  String get timeSaved;

  /// No description provided for @aReasonIsOnlyForYouUnless.
  ///
  /// In en, this message translates to:
  /// **'A reason is only for you, unless you add it to your daily update.'**
  String get aReasonIsOnlyForYouUnless;

  /// No description provided for @aFewWordsOptional.
  ///
  /// In en, this message translates to:
  /// **'A few words (optional)'**
  String get aFewWordsOptional;

  /// No description provided for @whyNotToday.
  ///
  /// In en, this message translates to:
  /// **'Why not today?'**
  String get whyNotToday;

  /// No description provided for @excusedYourStreakIsSafe.
  ///
  /// In en, this message translates to:
  /// **'Excused. Your streak is safe.'**
  String get excusedYourStreakIsSafe;

  /// No description provided for @everyRoutineIsFinishedWouldYouLike.
  ///
  /// In en, this message translates to:
  /// **'Every routine is finished. Would you like to tell someone?'**
  String get everyRoutineIsFinishedWouldYouLike;

  /// No description provided for @allDoneToday.
  ///
  /// In en, this message translates to:
  /// **'All done today'**
  String get allDoneToday;

  /// No description provided for @pausedComeBackWhenYouAreReady.
  ///
  /// In en, this message translates to:
  /// **'Paused. Come back when you are ready.'**
  String get pausedComeBackWhenYouAreReady;

  /// No description provided for @goalSaved.
  ///
  /// In en, this message translates to:
  /// **'Goal saved'**
  String get goalSaved;

  /// No description provided for @addedToThePlan.
  ///
  /// In en, this message translates to:
  /// **'Added to the plan'**
  String get addedToThePlan;

  /// No description provided for @ended.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get ended;

  /// No description provided for @backupSavedToYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Backup saved to your phone'**
  String get backupSavedToYourPhone;

  /// No description provided for @thisPhoneIsCleared.
  ///
  /// In en, this message translates to:
  /// **'This phone is cleared'**
  String get thisPhoneIsCleared;

  /// No description provided for @min.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get min;

  /// No description provided for @ofDays.
  ///
  /// In en, this message translates to:
  /// **'{v0} of {v1} days'**
  String ofDays(Object v0, Object v1);

  /// No description provided for @ofHours.
  ///
  /// In en, this message translates to:
  /// **'{count} of {target} hours'**
  String ofHours(String count, String target);

  /// No description provided for @ofPages.
  ///
  /// In en, this message translates to:
  /// **'{count} of {target} pages'**
  String ofPages(String count, String target);

  /// No description provided for @aRingMarksADayWhenEverything.
  ///
  /// In en, this message translates to:
  /// **'A ring marks a day when everything was done.'**
  String get aRingMarksADayWhenEverything;

  /// No description provided for @done5.
  ///
  /// In en, this message translates to:
  /// **'{v0} done'**
  String done5(Object v0);

  /// No description provided for @prayersAreIncludedBecauseYouChoseIt.
  ///
  /// In en, this message translates to:
  /// **'Prayers are included, because you chose it.'**
  String get prayersAreIncludedBecauseYouChoseIt;

  /// today
  ///
  /// In en, this message translates to:
  /// **'A fresh start'**
  String get aFreshStart;

  /// today
  ///
  /// In en, this message translates to:
  /// **'Add your first routine'**
  String get addYourFirstRoutine;

  /// today
  ///
  /// In en, this message translates to:
  /// **'Tap the plus button, or start from a ready pack.'**
  String get tapThePlusButton;

  /// today
  ///
  /// In en, this message translates to:
  /// **'Browse ready routines'**
  String get browseReadyRoutines;

  /// today
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// today
  ///
  /// In en, this message translates to:
  /// **'Prayed at {time}'**
  String prayedAt(String time);

  /// today
  ///
  /// In en, this message translates to:
  /// **'Done at {time}'**
  String doneAtTime(String time);

  /// today
  ///
  /// In en, this message translates to:
  /// **'By {time}'**
  String byTime(String time);

  /// today
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} step} other{{count} steps}}'**
  String countSteps(int count);

  /// today
  ///
  /// In en, this message translates to:
  /// **'{count} of {target} steps'**
  String ofSteps(String count, String target);

  /// today
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} minute} other{{count} minutes}}'**
  String countMinutes(int count);

  /// today
  ///
  /// In en, this message translates to:
  /// **'{count} of {target} minutes'**
  String ofMinutes(String count, String target);

  /// today
  ///
  /// In en, this message translates to:
  /// **'{count} of {target}'**
  String ofAmount(String count, String target);

  /// today
  ///
  /// In en, this message translates to:
  /// **'{count} of {target} {unit}'**
  String ofUnit(String count, String target, String unit);

  /// today
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Once a week} other{{count} times a week}}'**
  String timesAWeek(int count);

  /// today
  ///
  /// In en, this message translates to:
  /// **'{first}, {second}'**
  String twoDetails(String first, String second);

  /// today
  ///
  /// In en, this message translates to:
  /// **'Add {amount} to {name}'**
  String addAmountTo(String amount, String name);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{once} other{{count} times}}'**
  String amountTimes(int count);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{for {count} minute} other{for {count} minutes}}'**
  String forMinutes(int count);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'{amount} {unit}'**
  String amountWithUnit(String amount, String unit);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'by {time}'**
  String untilTime(String time);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'with a 1 to 5 answer'**
  String get withRating;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{once a week} other{{count} times a week}}'**
  String repeatTimesAWeek(int count);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{every day} other{every {count} days}}'**
  String repeatEveryDays(int count);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'on day {day} of each month'**
  String repeatMonthly(int day);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'every year on {date}'**
  String repeatYearly(String date);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'only on {date}'**
  String repeatOnce(String date);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'on {days}'**
  String repeatOnDays(String days);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'any time'**
  String get anyTimeInSentence;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'in the morning'**
  String get inTheMorning;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'at noon'**
  String get atNoon;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'in the afternoon'**
  String get inTheAfternoon;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'in the evening'**
  String get inTheEvening;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'at {time}'**
  String atTime(String time);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Chosen days'**
  String get chosenDays;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Times a week'**
  String get timesAWeekChoice;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Every few days'**
  String get everyFewDays;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Once a month'**
  String get onceAMonthChoice;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Once a year'**
  String get onceAYear;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Just once'**
  String get justOnce;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Times in a week'**
  String get timesWeek;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Every how many days?'**
  String get daysBetween;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Day of the month'**
  String get dayOfTheMonth;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Shorter months use their last day.'**
  String get shortMonthsUseTheirLastDay;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutesLabel;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'times'**
  String get unitTimes;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'glasses'**
  String get unitGlasses;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get unitMl;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'pages'**
  String get unitPages;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'meals'**
  String get unitMeals;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get unitHours;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Another unit'**
  String get anotherUnit;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get oneLess;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get oneMore;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Add a step'**
  String get addAStep;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Step {number}'**
  String stepNumber(int number);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeName(String name);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'No end'**
  String get noEndDate;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String startsOn(String date);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Started {date}'**
  String startedOn(String date);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'ends {date}'**
  String endsOn(String date);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'no end'**
  String get noEndInDetail;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'This routine has history, so the way you track it stays the same. To track it another way, add a new routine.'**
  String get howYouTrackItStays;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get nothingPlanned;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'New routine'**
  String get newRoutine;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Button {number}'**
  String quickAmountNumber(int number);

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Sky blue'**
  String get skyBlue;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Leaf green'**
  String get leafGreen;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get goldColour;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get roseColour;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get plumColour;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Clay'**
  String get clayColour;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Sleep by 11'**
  String get sleepBy11;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'1 to 5'**
  String get oneToFive;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Add amounts until you reach a target, like 8 glasses or 2,000 ml.'**
  String get addAmountsUntil;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Count minutes, like 30 minutes of study.'**
  String get countMinutesLike;

  /// add, edit
  ///
  /// In en, this message translates to:
  /// **'Do it by a time, like in bed by 11 PM.'**
  String get doItByATime;

  /// Between the items of a list
  ///
  /// In en, this message translates to:
  /// **', '**
  String get listComma;

  /// No description provided for @addAtAnotherTime.
  ///
  /// In en, this message translates to:
  /// **'Add at another time'**
  String get addAtAnotherTime;

  /// No description provided for @thatTimeHasNotComeYet.
  ///
  /// In en, this message translates to:
  /// **'That time has not come yet.'**
  String get thatTimeHasNotComeYet;

  /// No description provided for @addedLater.
  ///
  /// In en, this message translates to:
  /// **'Added later'**
  String get addedLater;

  /// No description provided for @removeTheExcuse.
  ///
  /// In en, this message translates to:
  /// **'Remove the excuse'**
  String get removeTheExcuse;

  /// No description provided for @takeAmountOff.
  ///
  /// In en, this message translates to:
  /// **'Take {amount} off {name}'**
  String takeAmountOff(String amount, String name);

  /// No description provided for @ofGoalMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{of {count} minute} other{of {count} minutes}}'**
  String ofGoalMinutes(int count);

  /// No description provided for @shortMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String shortMinutes(int count);

  /// No description provided for @timerBeganOn.
  ///
  /// In en, this message translates to:
  /// **'Started {date}. The minutes are saved on that day.'**
  String timerBeganOn(String date);

  /// No description provided for @clearTheTimer.
  ///
  /// In en, this message translates to:
  /// **'Clear the timer'**
  String get clearTheTimer;

  /// No description provided for @underAMinuteNothingSaved.
  ///
  /// In en, this message translates to:
  /// **'Under a minute, so nothing was saved.'**
  String get underAMinuteNothingSaved;

  /// No description provided for @stepsSaved.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} steps saved'**
  String stepsSaved(int count, int total);

  /// No description provided for @allStepsDone.
  ///
  /// In en, this message translates to:
  /// **'All done!'**
  String get allStepsDone;

  /// No description provided for @startNamed.
  ///
  /// In en, this message translates to:
  /// **'Start {name}'**
  String startNamed(String name);

  /// No description provided for @continueNamed.
  ///
  /// In en, this message translates to:
  /// **'Continue {name}'**
  String continueNamed(String name);

  /// No description provided for @answerNamed.
  ///
  /// In en, this message translates to:
  /// **'Answer {name}'**
  String answerNamed(String name);

  /// No description provided for @timerRunning.
  ///
  /// In en, this message translates to:
  /// **'Timer running'**
  String get timerRunning;

  /// No description provided for @timerPaused.
  ///
  /// In en, this message translates to:
  /// **'Timer paused'**
  String get timerPaused;

  /// No description provided for @earlierPeriod.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get earlierPeriod;

  /// No description provided for @laterPeriod.
  ///
  /// In en, this message translates to:
  /// **'Go forward'**
  String get laterPeriod;

  /// No description provided for @partlyDone.
  ///
  /// In en, this message translates to:
  /// **'Partly done'**
  String get partlyDone;

  /// No description provided for @cellMeaning.
  ///
  /// In en, this message translates to:
  /// **'{name}, {day}, {state}'**
  String cellMeaning(String name, String day, String state);

  /// No description provided for @percentOf.
  ///
  /// In en, this message translates to:
  /// **'{name} {percent}'**
  String percentOf(String name, String percent);

  /// No description provided for @fullDay.
  ///
  /// In en, this message translates to:
  /// **'{day}, everything done'**
  String fullDay(String day);

  /// No description provided for @goalWithAmount.
  ///
  /// In en, this message translates to:
  /// **'{name} {amount}'**
  String goalWithAmount(String name, String amount);

  /// No description provided for @goalOnDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{name} on {count} day} other{{name} on {count} days}}'**
  String goalOnDays(int count, String name);

  /// No description provided for @goalDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{{days} day left} other{{days} days left}}. About {amount} a day.'**
  String goalDaysLeft(int days, String amount);

  /// No description provided for @goalDaysToGo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{{days} day left} other{{days} days left}} and {left} to go.'**
  String goalDaysToGo(int days, int left);

  /// No description provided for @reachedOnDate.
  ///
  /// In en, this message translates to:
  /// **'Reached on {date}'**
  String reachedOnDate(String date);

  /// No description provided for @endedOnDate.
  ///
  /// In en, this message translates to:
  /// **'Ended on {date}'**
  String endedOnDate(String date);

  /// No description provided for @labelWithUnit.
  ///
  /// In en, this message translates to:
  /// **'{label} ({unit})'**
  String labelWithUnit(String label, String unit);

  /// No description provided for @unitDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get unitDays;

  /// No description provided for @countHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} hour} other{{count} hours}}'**
  String countHours(num count);

  /// No description provided for @countDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day} other{{count} days}}'**
  String countDays(int count);

  /// No description provided for @countWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} week} other{{count} weeks}}'**
  String countWeeks(int count);

  /// No description provided for @oneWeek.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get oneWeek;

  /// No description provided for @countMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} month} other{{count} months}}'**
  String countMonths(int count);

  /// No description provided for @hoursAndMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} {minutes}'**
  String hoursAndMinutes(String hours, String minutes);

  /// No description provided for @editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get editGoal;

  /// No description provided for @deleteGoal.
  ///
  /// In en, this message translates to:
  /// **'Delete goal'**
  String get deleteGoal;

  /// No description provided for @goalDeleted.
  ///
  /// In en, this message translates to:
  /// **'Goal deleted'**
  String get goalDeleted;

  /// No description provided for @noGoalsYet.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get noGoalsYet;

  /// No description provided for @setSomethingToReach.
  ///
  /// In en, this message translates to:
  /// **'Set something to reach'**
  String get setSomethingToReach;

  /// No description provided for @statOfDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{of {count} day} other{of {count} days}}'**
  String statOfDays(int count);

  /// No description provided for @statOfWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{of {count} week} other{of {count} weeks}}'**
  String statOfWeeks(int count);

  /// No description provided for @weekStreak.
  ///
  /// In en, this message translates to:
  /// **'week streak'**
  String get weekStreak;

  /// No description provided for @missedMostlyOn.
  ///
  /// In en, this message translates to:
  /// **'{count} of the last {total} misses were on {weekday}s. A reminder may help.'**
  String missedMostlyOn(int count, int total, String weekday);

  /// No description provided for @betweenTimes.
  ///
  /// In en, this message translates to:
  /// **'Between {from} and {to}'**
  String betweenTimes(String from, String to);

  /// No description provided for @pausedUntil.
  ///
  /// In en, this message translates to:
  /// **'Paused until {date}'**
  String pausedUntil(String date);

  /// No description provided for @pausedUntilYouReturn.
  ///
  /// In en, this message translates to:
  /// **'Paused until you return'**
  String get pausedUntilYouReturn;

  /// No description provided for @endThePause.
  ///
  /// In en, this message translates to:
  /// **'End the pause'**
  String get endThePause;

  /// No description provided for @welcomeBackTodayCounts.
  ///
  /// In en, this message translates to:
  /// **'Welcome back. Today counts again.'**
  String get welcomeBackTodayCounts;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @twoDays.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String twoDays(String from, String to);

  /// No description provided for @addARoutineFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a routine first. A goal counts what you log for it.'**
  String get addARoutineFirst;

  /// No description provided for @allChecksPassed.
  ///
  /// In en, this message translates to:
  /// **'All 3 checks passed'**
  String get allChecksPassed;

  /// No description provided for @checksToFix.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} thing to fix} other{{count} things to fix}}'**
  String checksToFix(int count);

  /// No description provided for @notAllowedYet.
  ///
  /// In en, this message translates to:
  /// **'Tap to allow'**
  String get notAllowedYet;

  /// No description provided for @mayComeLate.
  ///
  /// In en, this message translates to:
  /// **'Reminders may come some minutes late'**
  String get mayComeLate;

  /// No description provided for @when3OrMoreComeAtOnce.
  ///
  /// In en, this message translates to:
  /// **'When 3 or more come at once'**
  String get when3OrMoreComeAtOnce;

  /// No description provided for @aTestReminderWillArrive.
  ///
  /// In en, this message translates to:
  /// **'A test reminder will arrive in 10 seconds'**
  String get aTestReminderWillArrive;

  /// No description provided for @thisIsATestReminder.
  ///
  /// In en, this message translates to:
  /// **'This is how a reminder looks'**
  String get thisIsATestReminder;

  /// No description provided for @aReminderAt.
  ///
  /// In en, this message translates to:
  /// **'a reminder at {time}'**
  String aReminderAt(String time);

  /// No description provided for @aReminderEachTime.
  ///
  /// In en, this message translates to:
  /// **'a reminder each time'**
  String get aReminderEachTime;

  /// No description provided for @noReminderChoice.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get noReminderChoice;

  /// No description provided for @reminderAtTime.
  ///
  /// In en, this message translates to:
  /// **'At {time}'**
  String reminderAtTime(String time);

  /// No description provided for @eachTime.
  ///
  /// In en, this message translates to:
  /// **'Each time'**
  String get eachTime;

  /// No description provided for @anotherTime.
  ///
  /// In en, this message translates to:
  /// **'Another time'**
  String get anotherTime;

  /// No description provided for @soundInQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Sound in quiet hours too'**
  String get soundInQuietHours;

  /// No description provided for @remindersTogether.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} routine now} other{{count} routines now}}'**
  String remindersTogether(int count);

  /// No description provided for @youHaveAReminder.
  ///
  /// In en, this message translates to:
  /// **'You have a reminder'**
  String get youHaveAReminder;

  /// No description provided for @timeIsUp.
  ///
  /// In en, this message translates to:
  /// **'{name}: time is up'**
  String timeIsUp(String name);

  /// No description provided for @silentReminders.
  ///
  /// In en, this message translates to:
  /// **'Quiet reminders'**
  String get silentReminders;

  /// No description provided for @exactTimeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remind me at the exact time?'**
  String get exactTimeQuestion;

  /// No description provided for @exactTimeReason.
  ///
  /// In en, this message translates to:
  /// **'Your phone may hold reminders back for some minutes to save battery. On the next page you can allow Daytwine to be on time.'**
  String get exactTimeReason;

  /// No description provided for @allowExactTime.
  ///
  /// In en, this message translates to:
  /// **'Allow exact time'**
  String get allowExactTime;

  /// No description provided for @remindersAreOffInYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off in your phone. Tap to allow them.'**
  String get remindersAreOffInYourPhone;

  /// No description provided for @timeRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String timeRange(String from, String to);

  /// No description provided for @quietFromTime.
  ///
  /// In en, this message translates to:
  /// **'From {time}'**
  String quietFromTime(String time);

  /// No description provided for @quietToTime.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String quietToTime(String time);

  /// No description provided for @soundsDuringQuietHoursOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders still arrive, without a sound.'**
  String get soundsDuringQuietHoursOff;

  /// No description provided for @aReminderEveryTwoHours.
  ///
  /// In en, this message translates to:
  /// **'a reminder every 2 hours'**
  String get aReminderEveryTwoHours;

  /// No description provided for @everyTwoHours.
  ///
  /// In en, this message translates to:
  /// **'Every 2 hours'**
  String get everyTwoHours;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageUrdu.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get languageUrdu;

  /// No description provided for @exceptWhatYouHave.
  ///
  /// In en, this message translates to:
  /// **'What you already have is not ticked.'**
  String get exceptWhatYouHave;

  /// No description provided for @waterEvery2Hours.
  ///
  /// In en, this message translates to:
  /// **'Water, every 2 hours'**
  String get waterEvery2Hours;

  /// No description provided for @onlyOnThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this phone'**
  String get onlyOnThisPhone;

  /// No description provided for @youUseItAsAGuest.
  ///
  /// In en, this message translates to:
  /// **'You use Daytwine without an account'**
  String get youUseItAsAGuest;

  /// No description provided for @zoneFollowsPhone.
  ///
  /// In en, this message translates to:
  /// **'{zone}, follows this phone'**
  String zoneFollowsPhone(String zone);

  /// No description provided for @hours12.
  ///
  /// In en, this message translates to:
  /// **'12-hour'**
  String get hours12;

  /// No description provided for @hours24.
  ///
  /// In en, this message translates to:
  /// **'24-hour'**
  String get hours24;

  /// No description provided for @dayEndsLater.
  ///
  /// In en, this message translates to:
  /// **'Until then, what you log counts for the day before.'**
  String get dayEndsLater;

  /// No description provided for @clearGuest.
  ///
  /// In en, this message translates to:
  /// **'Everything on this phone is deleted: routines, history and settings. Save a backup file first if you want to keep them.'**
  String get clearGuest;

  /// No description provided for @clearGuestDetail.
  ///
  /// In en, this message translates to:
  /// **'Deletes everything on it'**
  String get clearGuestDetail;

  /// No description provided for @backupTakesAMoment.
  ///
  /// In en, this message translates to:
  /// **'This takes a few seconds.'**
  String get backupTakesAMoment;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Your backup is back'**
  String get backupRestored;

  /// No description provided for @wrongBackupPassword.
  ///
  /// In en, this message translates to:
  /// **'That password does not open this file. Nothing has changed.'**
  String get wrongBackupPassword;

  /// No description provided for @notABackupFile.
  ///
  /// In en, this message translates to:
  /// **'This is not a Daytwine backup file. Nothing has changed.'**
  String get notABackupFile;

  /// No description provided for @backupTooNew.
  ///
  /// In en, this message translates to:
  /// **'This file was made by a newer Daytwine. Update the app first.'**
  String get backupTooNew;

  /// No description provided for @couldNotSaveFile.
  ///
  /// In en, this message translates to:
  /// **'The file could not be saved'**
  String get couldNotSaveFile;

  /// No description provided for @openTheBackup.
  ///
  /// In en, this message translates to:
  /// **'Open the backup'**
  String get openTheBackup;

  /// No description provided for @replacesThisPhone.
  ///
  /// In en, this message translates to:
  /// **'The backup takes the place of everything that is on this phone now.'**
  String get replacesThisPhone;

  /// No description provided for @csvResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get csvResult;

  /// No description provided for @csvAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get csvAmount;

  /// No description provided for @csvNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get csvNote;

  /// No description provided for @statusSkipped.
  ///
  /// In en, this message translates to:
  /// **'skipped'**
  String get statusSkipped;

  /// No description provided for @versionNumber.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionNumber(String version);

  /// No description provided for @draftVersion.
  ///
  /// In en, this message translates to:
  /// **'Draft, version 0.1'**
  String get draftVersion;

  /// No description provided for @atLeast10Characters.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters'**
  String get atLeast10Characters;

  /// No description provided for @showThePassword.
  ///
  /// In en, this message translates to:
  /// **'Show the password'**
  String get showThePassword;

  /// No description provided for @passwordOfTheFile.
  ///
  /// In en, this message translates to:
  /// **'The password you chose for this file'**
  String get passwordOfTheFile;

  /// No description provided for @couldNotOpenFile.
  ///
  /// In en, this message translates to:
  /// **'The file could not be opened'**
  String get couldNotOpenFile;

  /// No description provided for @noEmailApp.
  ///
  /// In en, this message translates to:
  /// **'No email app was found on this phone'**
  String get noEmailApp;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'This could not be opened'**
  String get couldNotOpenLink;

  /// No description provided for @yourProfile.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get yourProfile;

  /// No description provided for @mailSubject.
  ///
  /// In en, this message translates to:
  /// **'Daytwine: {topic}'**
  String mailSubject(String topic);

  /// No description provided for @jumuah.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah'**
  String get jumuah;

  /// No description provided for @hasStarted.
  ///
  /// In en, this message translates to:
  /// **'{name} has started'**
  String hasStarted(String name);

  /// No description provided for @prayedLateAt.
  ///
  /// In en, this message translates to:
  /// **'Prayed at {time}, late'**
  String prayedLateAt(String time);

  /// No description provided for @prayedInCongregationAt.
  ///
  /// In en, this message translates to:
  /// **'In congregation at {time}'**
  String prayedInCongregationAt(String time);

  /// No description provided for @inCongregation.
  ///
  /// In en, this message translates to:
  /// **'In congregation'**
  String get inCongregation;

  /// No description provided for @notRequired.
  ///
  /// In en, this message translates to:
  /// **'Not required'**
  String get notRequired;

  /// No description provided for @markedNotRequired.
  ///
  /// In en, this message translates to:
  /// **'Marked as not required'**
  String get markedNotRequired;

  /// No description provided for @lastNight.
  ///
  /// In en, this message translates to:
  /// **'Last night'**
  String get lastNight;

  /// No description provided for @atPrayer.
  ///
  /// In en, this message translates to:
  /// **'at {prayer}'**
  String atPrayer(String prayer);

  /// No description provided for @afterPrayer.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes after {prayer}'**
  String afterPrayer(int minutes, String prayer);

  /// No description provided for @beforePrayer.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes before {prayer}'**
  String beforePrayer(int minutes, String prayer);

  /// No description provided for @minutesAfter.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes after'**
  String minutesAfter(int minutes);

  /// No description provided for @minutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes before'**
  String minutesBefore(int minutes);

  /// No description provided for @whenItStarts.
  ///
  /// In en, this message translates to:
  /// **'When it starts'**
  String get whenItStarts;

  /// No description provided for @aReminderWhenItStarts.
  ///
  /// In en, this message translates to:
  /// **'a reminder when it starts'**
  String get aReminderWhenItStarts;

  /// No description provided for @aReminderBefore.
  ///
  /// In en, this message translates to:
  /// **'a reminder {minutes} minutes before'**
  String aReminderBefore(int minutes);

  /// No description provided for @aReminderAfter.
  ///
  /// In en, this message translates to:
  /// **'a reminder {minutes} minutes after'**
  String aReminderAfter(int minutes);

  /// No description provided for @hijriMonth1.
  ///
  /// In en, this message translates to:
  /// **'Muharram'**
  String get hijriMonth1;

  /// No description provided for @hijriMonth2.
  ///
  /// In en, this message translates to:
  /// **'Safar'**
  String get hijriMonth2;

  /// No description provided for @hijriMonth3.
  ///
  /// In en, this message translates to:
  /// **'Rabi al-Awwal'**
  String get hijriMonth3;

  /// No description provided for @hijriMonth4.
  ///
  /// In en, this message translates to:
  /// **'Rabi al-Thani'**
  String get hijriMonth4;

  /// No description provided for @hijriMonth5.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Ula'**
  String get hijriMonth5;

  /// No description provided for @hijriMonth6.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Thani'**
  String get hijriMonth6;

  /// No description provided for @hijriMonth7.
  ///
  /// In en, this message translates to:
  /// **'Rajab'**
  String get hijriMonth7;

  /// No description provided for @hijriMonth8.
  ///
  /// In en, this message translates to:
  /// **'Shaban'**
  String get hijriMonth8;

  /// No description provided for @hijriMonth10.
  ///
  /// In en, this message translates to:
  /// **'Shawwal'**
  String get hijriMonth10;

  /// No description provided for @hijriMonth11.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Qadah'**
  String get hijriMonth11;

  /// No description provided for @hijriMonth12.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Hijjah'**
  String get hijriMonth12;

  /// No description provided for @hijriNoCorrection.
  ///
  /// In en, this message translates to:
  /// **'{date}, no correction'**
  String hijriNoCorrection(String date);

  /// No description provided for @hijriCorrected.
  ///
  /// In en, this message translates to:
  /// **'{date}, corrected by {days}'**
  String hijriCorrected(String date, String days);

  /// No description provided for @todayIs.
  ///
  /// In en, this message translates to:
  /// **'Today is {date}'**
  String todayIs(String date);

  /// No description provided for @signedMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String signedMinutes(String minutes);

  /// No description provided for @timesAdjusted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} time changed} other{{count} times changed}}'**
  String timesAdjusted(int count);

  /// No description provided for @isna.
  ///
  /// In en, this message translates to:
  /// **'ISNA'**
  String get isna;

  /// No description provided for @typeYourCity.
  ///
  /// In en, this message translates to:
  /// **'Type the name of your city'**
  String get typeYourCity;

  /// No description provided for @cityNotFound.
  ///
  /// In en, this message translates to:
  /// **'No city with this name. Try a larger one nearby.'**
  String get cityNotFound;

  /// No description provided for @citySetTo.
  ///
  /// In en, this message translates to:
  /// **'City set to {city}'**
  String citySetTo(String city);

  /// No description provided for @placeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Your phone gave no place. Choose your city from the list.'**
  String get placeNotFound;

  /// No description provided for @chooseCityFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose your city to see the times.'**
  String get chooseCityFirst;

  /// No description provided for @chooseYourCity.
  ///
  /// In en, this message translates to:
  /// **'Choose your city'**
  String get chooseYourCity;

  /// No description provided for @farFromTheEquator.
  ///
  /// In en, this message translates to:
  /// **'Fajr and Isha in summer'**
  String get farFromTheEquator;

  /// No description provided for @farFromTheEquatorWhy.
  ///
  /// In en, this message translates to:
  /// **'Where you live, the sky hardly gets dark in summer. This rule keeps both times usable.'**
  String get farFromTheEquatorWhy;

  /// No description provided for @seventhOfNight.
  ///
  /// In en, this message translates to:
  /// **'One seventh of the night'**
  String get seventhOfNight;

  /// No description provided for @middleOfNight.
  ///
  /// In en, this message translates to:
  /// **'Middle of the night'**
  String get middleOfNight;

  /// No description provided for @byTwilightAngle.
  ///
  /// In en, this message translates to:
  /// **'By the angle'**
  String get byTwilightAngle;

  /// No description provided for @addPrayersFirst.
  ///
  /// In en, this message translates to:
  /// **'Add the five prayers in Ready routines'**
  String get addPrayersFirst;

  /// No description provided for @turnPrayersOff.
  ///
  /// In en, this message translates to:
  /// **'Turn the prayer part off'**
  String get turnPrayersOff;

  /// No description provided for @prayersAreOff.
  ///
  /// In en, this message translates to:
  /// **'The prayer part is off. Your history is kept.'**
  String get prayersAreOff;

  /// No description provided for @perDay.
  ///
  /// In en, this message translates to:
  /// **'{count} a day'**
  String perDay(int count);

  /// No description provided for @makeupLogged.
  ///
  /// In en, this message translates to:
  /// **'One make-up {prayer} logged'**
  String makeupLogged(String prayer);

  /// No description provided for @nothingToMakeUp.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to make up'**
  String get nothingToMakeUp;

  /// No description provided for @howManyADay.
  ///
  /// In en, this message translates to:
  /// **'How many a day?'**
  String get howManyADay;

  /// No description provided for @howManyAreLeft.
  ///
  /// In en, this message translates to:
  /// **'How many are left?'**
  String get howManyAreLeft;

  /// No description provided for @expectedOn.
  ///
  /// In en, this message translates to:
  /// **'Expected {date}'**
  String expectedOn(String date);

  /// No description provided for @dayPreview.
  ///
  /// In en, this message translates to:
  /// **'Day {day} preview'**
  String dayPreview(int day);

  /// No description provided for @dayOfRamadan.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of Ramadan'**
  String dayOfRamadan(int day);

  /// No description provided for @iftarAt.
  ///
  /// In en, this message translates to:
  /// **'Iftar at {time}'**
  String iftarAt(String time);

  /// No description provided for @nOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String nOfTotal(int count, int total);

  /// No description provided for @beginRamadanOn.
  ///
  /// In en, this message translates to:
  /// **'Begin on {date}'**
  String beginRamadanOn(String date);

  /// No description provided for @ramadanAdds.
  ///
  /// In en, this message translates to:
  /// **'These three are added to your day when you begin. You can leave any out.'**
  String get ramadanAdds;

  /// No description provided for @ramadanBegins.
  ///
  /// In en, this message translates to:
  /// **'Ramadan is set to begin on {date}'**
  String ramadanBegins(String date);

  /// No description provided for @ramadanExpectedNote.
  ///
  /// In en, this message translates to:
  /// **'Ramadan is expected on {date}. Tap to confirm when it begins.'**
  String ramadanExpectedNote(String date);

  /// No description provided for @itHasNotBegun.
  ///
  /// In en, this message translates to:
  /// **'It has not begun yet'**
  String get itHasNotBegun;

  /// No description provided for @lengthOfRamadan.
  ///
  /// In en, this message translates to:
  /// **'Length of the month'**
  String get lengthOfRamadan;

  /// No description provided for @pagesToday.
  ///
  /// In en, this message translates to:
  /// **'{count} pages today'**
  String pagesToday(int count);

  /// No description provided for @savedFor.
  ///
  /// In en, this message translates to:
  /// **'Saved for {date}'**
  String savedFor(String date);

  /// No description provided for @onTheDay.
  ///
  /// In en, this message translates to:
  /// **'On the day'**
  String get onTheDay;

  /// No description provided for @dayBeforeAt.
  ///
  /// In en, this message translates to:
  /// **'One day before, {time}'**
  String dayBeforeAt(String time);

  /// No description provided for @onTheDayAt.
  ///
  /// In en, this message translates to:
  /// **'On the day, {time}'**
  String onTheDayAt(String time);

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit task or date'**
  String get editTask;

  /// No description provided for @deleteTask.
  ///
  /// In en, this message translates to:
  /// **'Remove it'**
  String get deleteTask;

  /// No description provided for @everythingIsDoneLovely.
  ///
  /// In en, this message translates to:
  /// **'Everything is done. Lovely.'**
  String get everythingIsDoneLovely;

  /// No description provided for @doneNamed.
  ///
  /// In en, this message translates to:
  /// **'{name}, done'**
  String doneNamed(String name);

  /// No description provided for @sevenDays.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get sevenDays;

  /// No description provided for @thirtyDays.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get thirtyDays;

  /// No description provided for @ninetyDays.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get ninetyDays;

  /// No description provided for @oneYear.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get oneYear;

  /// No description provided for @vsLastWeek.
  ///
  /// In en, this message translates to:
  /// **'vs last week'**
  String get vsLastWeek;

  /// No description provided for @vsPeriodBefore.
  ///
  /// In en, this message translates to:
  /// **'vs {days} days before'**
  String vsPeriodBefore(int days);

  /// No description provided for @vsLastYear.
  ///
  /// In en, this message translates to:
  /// **'vs last year'**
  String get vsLastYear;

  /// No description provided for @percentDoneOn.
  ///
  /// In en, this message translates to:
  /// **'{day}: {percent} done'**
  String percentDoneOn(String day, String percent);

  /// No description provided for @slipsMostlyOn.
  ///
  /// In en, this message translates to:
  /// **'{name} slips mostly on {weekday}'**
  String slipsMostlyOn(String name, String weekday);

  /// No description provided for @missesOnThatDay.
  ///
  /// In en, this message translates to:
  /// **'{misses} of {all} misses were on that day'**
  String missesOnThatDay(int misses, int all);

  /// No description provided for @isBetterBefore.
  ///
  /// In en, this message translates to:
  /// **'{name} is better before {time}'**
  String isBetterBefore(String name, String time);

  /// No description provided for @earlyAndLate.
  ///
  /// In en, this message translates to:
  /// **'{early} of {earlyAll} early, {late} of {lateAll} late'**
  String earlyAndLate(int early, int earlyAll, int late, int lateAll);

  /// No description provided for @isImproving.
  ///
  /// In en, this message translates to:
  /// **'{name} is improving'**
  String isImproving(String name);

  /// No description provided for @fromToADay.
  ///
  /// In en, this message translates to:
  /// **'From {before} to {now} a day'**
  String fromToADay(String before, String now);

  /// No description provided for @fromToOfDays.
  ///
  /// In en, this message translates to:
  /// **'From {before} to {now} of days'**
  String fromToOfDays(String before, String now);

  /// No description provided for @nothingStandsOut.
  ///
  /// In en, this message translates to:
  /// **'Nothing stands out in this time.'**
  String get nothingStandsOut;

  /// No description provided for @moreToSeeSoon.
  ///
  /// In en, this message translates to:
  /// **'More to see soon'**
  String get moreToSeeSoon;

  /// No description provided for @moreToSeeSoonWhy.
  ///
  /// In en, this message translates to:
  /// **'After about 4 weeks of your own records, patterns show here.'**
  String get moreToSeeSoonWhy;

  /// No description provided for @basedOnlyOnYourRecords.
  ///
  /// In en, this message translates to:
  /// **'Based only on your own records, from {from} to {to}.'**
  String basedOnlyOnYourRecords(String from, String to);

  /// No description provided for @countActive.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String countActive(int count);

  /// No description provided for @countReached.
  ///
  /// In en, this message translates to:
  /// **'{count} reached'**
  String countReached(int count);

  /// No description provided for @countReachedNew.
  ///
  /// In en, this message translates to:
  /// **'{count} reached, {fresh} new'**
  String countReachedNew(int count, int fresh);

  /// No description provided for @compareTwoMonths.
  ///
  /// In en, this message translates to:
  /// **'Compare two months'**
  String get compareTwoMonths;

  /// No description provided for @chooseAMonth.
  ///
  /// In en, this message translates to:
  /// **'Choose a month'**
  String get chooseAMonth;

  /// No description provided for @percentAndFullDays.
  ///
  /// In en, this message translates to:
  /// **'{percent} done, {count, plural, one{{count} full day} other{{count} full days}}'**
  String percentAndFullDays(String percent, int count);

  /// No description provided for @nothingPlannedThen.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned then'**
  String get nothingPlannedThen;

  /// No description provided for @daysLogged.
  ///
  /// In en, this message translates to:
  /// **'{count} days logged'**
  String daysLogged(int count);

  /// No description provided for @prayersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} prayers'**
  String prayersCount(int count);

  /// No description provided for @hoursOf.
  ///
  /// In en, this message translates to:
  /// **'{count} hours of {name}'**
  String hoursOf(int count, String name);

  /// No description provided for @sentUpdates.
  ///
  /// In en, this message translates to:
  /// **'Sent {count} daily updates'**
  String sentUpdates(int count);

  /// No description provided for @togetherForDays.
  ///
  /// In en, this message translates to:
  /// **'{name} together for {count} days'**
  String togetherForDays(String name, int count);

  /// No description provided for @ofPrayers.
  ///
  /// In en, this message translates to:
  /// **'{have} of {count} prayers'**
  String ofPrayers(int have, int count);

  /// No description provided for @ofUpdates.
  ///
  /// In en, this message translates to:
  /// **'{have} of {count} updates'**
  String ofUpdates(int have, int count);

  /// No description provided for @addsUpByItself.
  ///
  /// In en, this message translates to:
  /// **'It adds up by itself from what you log'**
  String get addsUpByItself;

  /// No description provided for @noMilestonesYet.
  ///
  /// In en, this message translates to:
  /// **'Your first milestone comes with your first full day.'**
  String get noMilestonesYet;

  /// No description provided for @nameOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{name}, {done} of {total}'**
  String nameOfTotal(String name, int done, int total);

  /// No description provided for @nameBefore.
  ///
  /// In en, this message translates to:
  /// **'{name} before {time}'**
  String nameBefore(String name, String time);

  /// No description provided for @reminderFor.
  ///
  /// In en, this message translates to:
  /// **'A reminder for {name}'**
  String reminderFor(String name);

  /// No description provided for @goodYouCanSetItUp.
  ///
  /// In en, this message translates to:
  /// **'Good. You can set it up now.'**
  String get goodYouCanSetItUp;

  /// No description provided for @niceWeek.
  ///
  /// In en, this message translates to:
  /// **'Nice. Have a calm week.'**
  String get niceWeek;

  /// No description provided for @nothingThatWeek.
  ///
  /// In en, this message translates to:
  /// **'Nothing was planned that week.'**
  String get nothingThatWeek;

  /// No description provided for @noNamesInThePicture.
  ///
  /// In en, this message translates to:
  /// **'The picture shows only numbers, no names.'**
  String get noNamesInThePicture;

  /// No description provided for @couldNotShare.
  ///
  /// In en, this message translates to:
  /// **'The picture could not be shared.'**
  String get couldNotShare;

  /// No description provided for @nothingNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing new'**
  String get nothingNew;

  /// No description provided for @nothingNewWhy.
  ///
  /// In en, this message translates to:
  /// **'Your week and news from people you share with appear here.'**
  String get nothingNewWhy;

  /// No description provided for @newOnes.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newOnes;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} hour} other{{count} hours}}'**
  String hoursAgo(int count);

  /// No description provided for @notificationsNew.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {count} new'**
  String notificationsNew(int count);

  /// No description provided for @iAm16OrOlder.
  ///
  /// In en, this message translates to:
  /// **'I am {age} or older'**
  String iAm16OrOlder(int age);

  /// No description provided for @emailExample.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailExample;

  /// No description provided for @signedInBackedUp.
  ///
  /// In en, this message translates to:
  /// **'Signed in. Backed up {when}.'**
  String signedInBackedUp(String when);

  /// No description provided for @signedInNotBackedUp.
  ///
  /// In en, this message translates to:
  /// **'Signed in. Not backed up yet.'**
  String get signedInNotBackedUp;

  /// No description provided for @signedInSyncOff.
  ///
  /// In en, this message translates to:
  /// **'Signed in. Sync is off.'**
  String get signedInSyncOff;

  /// No description provided for @signInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to go on syncing'**
  String get signInAgain;

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {when}'**
  String lastSynced(String when);

  /// No description provided for @notSyncedYet.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get notSyncedYet;

  /// No description provided for @syncIsOff.
  ///
  /// In en, this message translates to:
  /// **'Off. Everything stays on this phone.'**
  String get syncIsOff;

  /// No description provided for @momentAgo.
  ///
  /// In en, this message translates to:
  /// **'a moment ago'**
  String get momentAgo;

  /// No description provided for @longMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 minute ago} other{{count} minutes ago}}'**
  String longMinutesAgo(int count);

  /// No description provided for @longHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 hour ago} other{{count} hours ago}}'**
  String longHoursAgo(int count);

  /// No description provided for @longDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day ago} other{{count} days ago}}'**
  String longDaysAgo(int count);

  /// No description provided for @changesWaiting.
  ///
  /// In en, this message translates to:
  /// **'Changes wait to be sent'**
  String get changesWaiting;

  /// No description provided for @changesRefused.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 change could not be sent} other{{count} changes could not be sent}}'**
  String changesRefused(int count);

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncing;

  /// No description provided for @noConnectionTryLater.
  ///
  /// In en, this message translates to:
  /// **'No connection now. It goes on by itself later.'**
  String get noConnectionTryLater;

  /// No description provided for @signInNoConnection.
  ///
  /// In en, this message translates to:
  /// **'There is no connection. Check the internet and try again.'**
  String get signInNoConnection;

  /// No description provided for @signInWrong.
  ///
  /// In en, this message translates to:
  /// **'This email and password do not match an account.'**
  String get signInWrong;

  /// No description provided for @signInWeak.
  ///
  /// In en, this message translates to:
  /// **'Choose a longer password that is harder to guess.'**
  String get signInWeak;

  /// No description provided for @signInBadEmail.
  ///
  /// In en, this message translates to:
  /// **'Check the email address.'**
  String get signInBadEmail;

  /// No description provided for @signInTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a little and try again.'**
  String get signInTooMany;

  /// No description provided for @signInOther.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again later.'**
  String get signInOther;

  /// No description provided for @signInOtherOwner.
  ///
  /// In en, this message translates to:
  /// **'This phone holds the routines of another account. Sign in with that one, or clear this phone first.'**
  String get signInOtherOwner;

  /// No description provided for @writeYourEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Write your email first'**
  String get writeYourEmailFirst;

  /// No description provided for @yourRoutinesAreBack.
  ///
  /// In en, this message translates to:
  /// **'Your routines are back'**
  String get yourRoutinesAreBack;

  /// No description provided for @gettingYourRoutines.
  ///
  /// In en, this message translates to:
  /// **'Getting your routines'**
  String get gettingYourRoutines;

  /// No description provided for @unsentChanges.
  ///
  /// In en, this message translates to:
  /// **'Some changes on this phone were not sent yet. They will be lost.'**
  String get unsentChanges;

  /// No description provided for @deletingAccount.
  ///
  /// In en, this message translates to:
  /// **'Deleting. Keep the app open.'**
  String get deletingAccount;

  /// No description provided for @deleteWordHint.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get deleteWordHint;

  /// No description provided for @chooseACity.
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get chooseACity;

  /// No description provided for @sayYourAgeFirst.
  ///
  /// In en, this message translates to:
  /// **'First tick that you are {age} or older.'**
  String sayYourAgeFirst(int age);

  /// No description provided for @usageCounter.
  ///
  /// In en, this message translates to:
  /// **'Cloud use per day'**
  String get usageCounter;

  /// No description provided for @usageOfDay.
  ///
  /// In en, this message translates to:
  /// **'{reads} of 50 reads, {writes} of 16 writes'**
  String usageOfDay(int reads, int writes);

  /// No description provided for @placeAndTime.
  ///
  /// In en, this message translates to:
  /// **'{place}, {time}'**
  String placeAndTime(String place, String time);

  /// No description provided for @nobodyHereYet.
  ///
  /// In en, this message translates to:
  /// **'Nobody here yet'**
  String get nobodyHereYet;

  /// No description provided for @nobodyHereYetWhy.
  ///
  /// In en, this message translates to:
  /// **'Make a plan for someone you love, or enter the code they sent you.'**
  String get nobodyHereYetWhy;

  /// No description provided for @letSomeoneSeeMyDay.
  ///
  /// In en, this message translates to:
  /// **'Let someone see my day'**
  String get letSomeoneSeeMyDay;

  /// No description provided for @suggestedForYou.
  ///
  /// In en, this message translates to:
  /// **'Suggested for you'**
  String get suggestedForYou;

  /// No description provided for @nothingArrivedYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing has arrived yet'**
  String get nothingArrivedYet;

  /// No description provided for @updatedAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {ago}'**
  String updatedAgo(String ago);

  /// No description provided for @timeForYou.
  ///
  /// In en, this message translates to:
  /// **'{theirs}, {yours} for you'**
  String timeForYou(String theirs, String yours);

  /// No description provided for @theyPausedSharing.
  ///
  /// In en, this message translates to:
  /// **'{name} has paused sharing for now.'**
  String theyPausedSharing(String name);

  /// No description provided for @youBoth.
  ///
  /// In en, this message translates to:
  /// **'You both: {routine}'**
  String youBoth(String routine);

  /// No description provided for @daysTogether.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day together} other{{count} days together}}'**
  String daysTogether(int count);

  /// No description provided for @yourTurn.
  ///
  /// In en, this message translates to:
  /// **'{name} is done for today. Your turn.'**
  String yourTurn(String name);

  /// No description provided for @theirTurn.
  ///
  /// In en, this message translates to:
  /// **'You are done for today. {name} can still do it.'**
  String theirTurn(String name);

  /// No description provided for @bothDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Both done for today.'**
  String get bothDoneToday;

  /// No description provided for @noneDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Today is still open for both of you.'**
  String get noneDoneToday;

  /// No description provided for @noUpdatesYet.
  ///
  /// In en, this message translates to:
  /// **'No updates yet'**
  String get noUpdatesYet;

  /// No description provided for @kindWordFor.
  ///
  /// In en, this message translates to:
  /// **'A kind word for {name}'**
  String kindWordFor(String name);

  /// No description provided for @kindWordSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. {name} sees it when their phone connects.'**
  String kindWordSent(String name);

  /// No description provided for @nameAcceptsFirst.
  ///
  /// In en, this message translates to:
  /// **'{name} accepts it first'**
  String nameAcceptsFirst(String name);

  /// No description provided for @tellMeWhenUpdateArrives.
  ///
  /// In en, this message translates to:
  /// **'Tell me when an update arrives'**
  String get tellMeWhenUpdateArrives;

  /// No description provided for @onlyNameCanDoThis.
  ///
  /// In en, this message translates to:
  /// **'Only {name} can do this'**
  String onlyNameCanDoThis(String name);

  /// No description provided for @nameCanInviteHelpers.
  ///
  /// In en, this message translates to:
  /// **'{name} can invite helpers from their own phone.'**
  String nameCanInviteHelpers(String name);

  /// No description provided for @nameKeepsTheHistory.
  ///
  /// In en, this message translates to:
  /// **'{name} keeps the history'**
  String nameKeepsTheHistory(String name);

  /// No description provided for @myTimeAt.
  ///
  /// In en, this message translates to:
  /// **'{time} my time'**
  String myTimeAt(String time);

  /// No description provided for @eveningSummaryWhy.
  ///
  /// In en, this message translates to:
  /// **'One reminder with how the day went, as far as this phone knows by then.'**
  String get eveningSummaryWhy;

  /// No description provided for @helperChangeNote.
  ///
  /// In en, this message translates to:
  /// **'{name} will see that you changed it, and can change it back. It counts from their next day.'**
  String helperChangeNote(String name);

  /// No description provided for @takeOutOfThePlan.
  ///
  /// In en, this message translates to:
  /// **'Take it out of the plan'**
  String get takeOutOfThePlan;

  /// No description provided for @takenOutOfThePlan.
  ///
  /// In en, this message translates to:
  /// **'Taken out of the plan'**
  String get takenOutOfThePlan;

  /// No description provided for @planEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get planEnded;

  /// No description provided for @planIsGone.
  ///
  /// In en, this message translates to:
  /// **'This plan has ended.'**
  String get planIsGone;

  /// No description provided for @inviteName.
  ///
  /// In en, this message translates to:
  /// **'Invite {name}'**
  String inviteName(String name);

  /// No description provided for @worksOnceEndsIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Works once. Ends in {count} day.} other{Works once. Ends in {count} days.}}'**
  String worksOnceEndsIn(int count);

  /// No description provided for @endsInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Ends in {count} day} other{Ends in {count} days}}'**
  String endsInDays(int count);

  /// No description provided for @theInviteEnded.
  ///
  /// In en, this message translates to:
  /// **'The last invite has ended'**
  String get theInviteEnded;

  /// No description provided for @makeANewInvite.
  ///
  /// In en, this message translates to:
  /// **'Make a new invite'**
  String get makeANewInvite;

  /// No description provided for @inviteWithCode.
  ///
  /// In en, this message translates to:
  /// **'{link}\nCode: {code}'**
  String inviteWithCode(String link, String code);

  /// No description provided for @suggestedLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get suggestedLabel;

  /// No description provided for @whatShouldPeopleCallYou.
  ///
  /// In en, this message translates to:
  /// **'What should people call you?'**
  String get whatShouldPeopleCallYou;

  /// No description provided for @shareOffline.
  ///
  /// In en, this message translates to:
  /// **'This needs the internet. Try again when you are connected.'**
  String get shareOffline;

  /// No description provided for @shareNeedsSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in again first. Then try once more.'**
  String get shareNeedsSignIn;

  /// No description provided for @shareNeedsSync.
  ///
  /// In en, this message translates to:
  /// **'Sharing needs sync. Turn it on in Data and backup.'**
  String get shareNeedsSync;

  /// No description provided for @shareUnknownCode.
  ///
  /// In en, this message translates to:
  /// **'We do not know this code. Check it, or ask for a new one.'**
  String get shareUnknownCode;

  /// No description provided for @shareUsedCode.
  ///
  /// In en, this message translates to:
  /// **'This invite was used or has ended. Ask for a new one.'**
  String get shareUsedCode;

  /// No description provided for @shareOwnCode.
  ///
  /// In en, this message translates to:
  /// **'This is your own invite. Send it to someone else.'**
  String get shareOwnCode;

  /// No description provided for @shareTooMany.
  ///
  /// In en, this message translates to:
  /// **'You have {count} plans already. End one first.'**
  String shareTooMany(int count);

  /// No description provided for @shareRefused.
  ///
  /// In en, this message translates to:
  /// **'This did not work. Try again later.'**
  String get shareRefused;

  /// No description provided for @madeAPlanForYou.
  ///
  /// In en, this message translates to:
  /// **'{name} made a plan for you'**
  String madeAPlanForYou(String name);

  /// No description provided for @wantsToShareWithYou.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to share with you'**
  String wantsToShareWithYou(String name);

  /// No description provided for @nameWillSee.
  ///
  /// In en, this message translates to:
  /// **'{name} will see'**
  String nameWillSee(String name);

  /// No description provided for @nameWillNotSee.
  ///
  /// In en, this message translates to:
  /// **'{name} will not see'**
  String nameWillNotSee(String name);

  /// No description provided for @bothSeeEachOther.
  ///
  /// In en, this message translates to:
  /// **'{name} does the same routines, and you see each other.'**
  String bothSeeEachOther(String name);

  /// No description provided for @addedNameCanSee.
  ///
  /// In en, this message translates to:
  /// **'Added to your day. {name} can now see these routines.'**
  String addedNameCanSee(String name);

  /// No description provided for @joinedName.
  ///
  /// In en, this message translates to:
  /// **'Done. {name} is now in People.'**
  String joinedName(String name);

  /// No description provided for @theirUpdateIfSent.
  ///
  /// In en, this message translates to:
  /// **'Their daily update, if they send it'**
  String get theirUpdateIfSent;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @nameDecides.
  ///
  /// In en, this message translates to:
  /// **'{name} decides'**
  String nameDecides(String name);

  /// No description provided for @suggestionSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. It starts when {name} accepts.'**
  String suggestionSent(String name);

  /// No description provided for @nameSuggested.
  ///
  /// In en, this message translates to:
  /// **'{name} suggested'**
  String nameSuggested(String name);

  /// No description provided for @onlyYouAndName.
  ///
  /// In en, this message translates to:
  /// **'Only you and {name}'**
  String onlyYouAndName(String name);

  /// No description provided for @suggestionIsGone.
  ///
  /// In en, this message translates to:
  /// **'This suggestion is not there any more.'**
  String get suggestionIsGone;

  /// No description provided for @quoted.
  ///
  /// In en, this message translates to:
  /// **'“{words}”'**
  String quoted(String words);

  /// No description provided for @changeWhatTheySee.
  ///
  /// In en, this message translates to:
  /// **'Change what they see'**
  String get changeWhatTheySee;

  /// No description provided for @heldUntilYouShareAgain.
  ///
  /// In en, this message translates to:
  /// **'Nothing new is sent. What you log meanwhile goes when you share again.'**
  String get heldUntilYouShareAgain;

  /// No description provided for @shareAgain.
  ///
  /// In en, this message translates to:
  /// **'Share again'**
  String get shareAgain;

  /// No description provided for @sharingIsOnAgain.
  ///
  /// In en, this message translates to:
  /// **'Sharing is on again'**
  String get sharingIsOnAgain;

  /// No description provided for @theyLoseAccess.
  ///
  /// In en, this message translates to:
  /// **'Access ends at once when online'**
  String get theyLoseAccess;

  /// No description provided for @nobodySeesMyDay.
  ///
  /// In en, this message translates to:
  /// **'Nobody can see your day.'**
  String get nobodySeesMyDay;

  /// No description provided for @blockedPeople.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get blockedPeople;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @unblocked.
  ///
  /// In en, this message translates to:
  /// **'Unblocked. Sharing does not start again by itself.'**
  String get unblocked;

  /// No description provided for @whoIsItAbout.
  ///
  /// In en, this message translates to:
  /// **'Who is it about?'**
  String get whoIsItAbout;

  /// No description provided for @nobodyToReport.
  ///
  /// In en, this message translates to:
  /// **'You do not share with anyone now.'**
  String get nobodyToReport;

  /// No description provided for @whatShouldTheySee.
  ///
  /// In en, this message translates to:
  /// **'What should they see?'**
  String get whatShouldTheySee;

  /// No description provided for @dailyUpdateWhenYouSend.
  ///
  /// In en, this message translates to:
  /// **'Your daily update, when you send it'**
  String get dailyUpdateWhenYouSend;

  /// No description provided for @alsoTheseRoutines.
  ///
  /// In en, this message translates to:
  /// **'Also these routines'**
  String get alsoTheseRoutines;

  /// No description provided for @sharedFromTodayOn.
  ///
  /// In en, this message translates to:
  /// **'They see a routine from today on. The days before stay yours.'**
  String get sharedFromTodayOn;

  /// No description provided for @sharedWith.
  ///
  /// In en, this message translates to:
  /// **'Shared with {name}'**
  String sharedWith(String name);

  /// No description provided for @countPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} person} other{{count} people}}'**
  String countPeople(int count);

  /// No description provided for @nobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get nobody;

  /// No description provided for @changedByName.
  ///
  /// In en, this message translates to:
  /// **'Changed by {name}'**
  String changedByName(String name);

  /// No description provided for @changeItBack.
  ///
  /// In en, this message translates to:
  /// **'Change it back'**
  String get changeItBack;

  /// No description provided for @keepTheChange.
  ///
  /// In en, this message translates to:
  /// **'Keep the change'**
  String get keepTheChange;

  /// No description provided for @changedBack.
  ///
  /// In en, this message translates to:
  /// **'Changed back'**
  String get changedBack;

  /// No description provided for @onlyWhatNamesSee.
  ///
  /// In en, this message translates to:
  /// **'This is exactly what {name} will see'**
  String onlyWhatNamesSee(String name);

  /// No description provided for @sendToName.
  ///
  /// In en, this message translates to:
  /// **'Send to {name}'**
  String sendToName(String name);

  /// No description provided for @updateSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. It arrives when their phone connects.'**
  String get updateSent;

  /// No description provided for @sentToName.
  ///
  /// In en, this message translates to:
  /// **'Sent to {name}'**
  String sentToName(String name);

  /// No description provided for @seenByName.
  ///
  /// In en, this message translates to:
  /// **'Seen by {name}'**
  String seenByName(String name);

  /// No description provided for @dayOfName.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s day'**
  String dayOfName(String name);

  /// No description provided for @theySeeYourStamp.
  ///
  /// In en, this message translates to:
  /// **'{name} sees your stamp the next time their phone connects.'**
  String theySeeYourStamp(String name);

  /// No description provided for @youCanCorrectFor24Hours.
  ///
  /// In en, this message translates to:
  /// **'You can correct or take back an update for 24 hours.'**
  String get youCanCorrectFor24Hours;

  /// No description provided for @the24HoursAreOver.
  ///
  /// In en, this message translates to:
  /// **'An update can be corrected for 24 hours. You can still take it back.'**
  String get the24HoursAreOver;

  /// No description provided for @goesWhenOnline.
  ///
  /// In en, this message translates to:
  /// **'It goes out when this phone is online'**
  String get goesWhenOnline;

  /// No description provided for @sentByItselfAt.
  ///
  /// In en, this message translates to:
  /// **'Sent by itself, {time}'**
  String sentByItselfAt(String time);

  /// No description provided for @replyLine.
  ///
  /// In en, this message translates to:
  /// **'{name}: {words}'**
  String replyLine(String name, String words);

  /// No description provided for @atTimeFromThisPhone.
  ///
  /// In en, this message translates to:
  /// **'At {time}, from this phone'**
  String atTimeFromThisPhone(String time);

  /// No description provided for @nobodyGetsUpdatesYet.
  ///
  /// In en, this message translates to:
  /// **'Nobody can get your updates yet.'**
  String get nobodyGetsUpdatesYet;

  /// No description provided for @nothingToSendYet.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to send yet.'**
  String get nothingToSendYet;

  /// No description provided for @chooseWhoGetsIt.
  ///
  /// In en, this message translates to:
  /// **'Choose who gets it.'**
  String get chooseWhoGetsIt;

  /// No description provided for @updateGoesLater.
  ///
  /// In en, this message translates to:
  /// **'The update follows 30 minutes after the reminder.'**
  String get updateGoesLater;

  /// No description provided for @updateIsGone.
  ///
  /// In en, this message translates to:
  /// **'This update was taken back.'**
  String get updateIsGone;

  /// No description provided for @sentTheirDay.
  ///
  /// In en, this message translates to:
  /// **'{name} sent their day'**
  String sentTheirDay(String name);

  /// No description provided for @withANote.
  ///
  /// In en, this message translates to:
  /// **'with a note'**
  String get withANote;

  /// No description provided for @nameReplied.
  ///
  /// In en, this message translates to:
  /// **'{name} replied to your update'**
  String nameReplied(String name);

  /// No description provided for @suggestedARoutine.
  ///
  /// In en, this message translates to:
  /// **'{name} suggested a routine'**
  String suggestedARoutine(String name);

  /// No description provided for @nameChangedRoutine.
  ///
  /// In en, this message translates to:
  /// **'{name} changed “{routine}”'**
  String nameChangedRoutine(String name, String routine);

  /// No description provided for @seeOrChangeBack.
  ///
  /// In en, this message translates to:
  /// **'See it, or change it back'**
  String get seeOrChangeBack;

  /// No description provided for @nameAccepted.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted'**
  String nameAccepted(String name);

  /// No description provided for @youAreConnected.
  ///
  /// In en, this message translates to:
  /// **'You are connected now'**
  String get youAreConnected;

  /// No description provided for @kindWordFrom.
  ///
  /// In en, this message translates to:
  /// **'A kind word from {name}'**
  String kindWordFrom(String name);

  /// No description provided for @seeTheUpdateYouSent.
  ///
  /// In en, this message translates to:
  /// **'See the update you sent'**
  String get seeTheUpdateYouSent;

  /// No description provided for @updateGoesAt.
  ///
  /// In en, this message translates to:
  /// **'Your update goes to {name} at {time}'**
  String updateGoesAt(String name, String time);

  /// No description provided for @ofDoneAddAStamp.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done. Tap to add a stamp.'**
  String ofDoneAddAStamp(int done, int total);

  /// No description provided for @summaryAsOf.
  ///
  /// In en, this message translates to:
  /// **'As of {time}'**
  String summaryAsOf(String time);

  /// No description provided for @nameToday.
  ///
  /// In en, this message translates to:
  /// **'{name} today'**
  String nameToday(String name);

  /// No description provided for @together.
  ///
  /// In en, this message translates to:
  /// **'Together'**
  String get together;

  /// No description provided for @prayerStamp.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get prayerStamp;

  /// No description provided for @nToConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count} to confirm'**
  String nToConfirm(String count);

  /// No description provided for @nWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting'**
  String nWaiting(String count);

  /// No description provided for @nothingToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Nothing to confirm right now'**
  String get nothingToConfirm;

  /// No description provided for @markedByAt.
  ///
  /// In en, this message translates to:
  /// **'Marked by {name} at {time}'**
  String markedByAt(String name, String time);

  /// No description provided for @nameAndDay.
  ///
  /// In en, this message translates to:
  /// **'{name}, {day}'**
  String nameAndDay(String name, String day);

  /// No description provided for @greatJob.
  ///
  /// In en, this message translates to:
  /// **'Great job, {name}!'**
  String greatJob(String name);

  /// No description provided for @keepHolding.
  ///
  /// In en, this message translates to:
  /// **'Keep holding the button'**
  String get keepHolding;

  /// No description provided for @showYouAreAGrownUp.
  ///
  /// In en, this message translates to:
  /// **'Use this phone\'s lock to leave child mode'**
  String get showYouAreAGrownUp;

  /// No description provided for @leavingChildMode.
  ///
  /// In en, this message translates to:
  /// **'To leave child mode, hold the button at the bottom. Then this phone asks for its lock, if it has one.'**
  String get leavingChildMode;

  /// No description provided for @childIsGone.
  ///
  /// In en, this message translates to:
  /// **'This profile is not on this phone any more.'**
  String get childIsGone;

  /// No description provided for @addRoutineForName.
  ///
  /// In en, this message translates to:
  /// **'Add a routine for {name}'**
  String addRoutineForName(String name);

  /// No description provided for @removesChildHere.
  ///
  /// In en, this message translates to:
  /// **'Deletes the steps and their history. This cannot be undone.'**
  String get removesChildHere;

  /// No description provided for @removesChildShared.
  ///
  /// In en, this message translates to:
  /// **'Takes the profile off your phone. The other parent keeps it.'**
  String get removesChildShared;

  /// No description provided for @otherParentWhy.
  ///
  /// In en, this message translates to:
  /// **'The name, the steps and what was done go online, so both phones can show them.'**
  String get otherParentWhy;

  /// No description provided for @parentOfName.
  ///
  /// In en, this message translates to:
  /// **'{name} asks you to help with {child}'**
  String parentOfName(String name, String child);

  /// No description provided for @nameNeedsConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} finished some steps'**
  String nameNeedsConfirm(String name);

  /// No description provided for @unlockDaytwine.
  ///
  /// In en, this message translates to:
  /// **'Unlock Daytwine'**
  String get unlockDaytwine;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @daytwineIsLocked.
  ///
  /// In en, this message translates to:
  /// **'Daytwine is locked'**
  String get daytwineIsLocked;

  /// No description provided for @setAScreenLockFirst.
  ///
  /// In en, this message translates to:
  /// **'Set a screen lock on this phone first'**
  String get setAScreenLockFirst;

  /// No description provided for @widgetWhat.
  ///
  /// In en, this message translates to:
  /// **'Your day and the next three routines'**
  String get widgetWhat;

  /// No description provided for @widgetByHand.
  ///
  /// In en, this message translates to:
  /// **'Hold an empty place on your home screen, then choose Widgets and Daytwine.'**
  String get widgetByHand;
}

class _AppTextDelegate extends LocalizationsDelegate<AppText> {
  const _AppTextDelegate();

  @override
  Future<AppText> load(Locale locale) {
    return SynchronousFuture<AppText>(lookupAppText(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppTextDelegate old) => false;
}

AppText lookupAppText(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppTextEn();
    case 'ur':
      return AppTextUr();
  }

  throw FlutterError(
    'AppText.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
