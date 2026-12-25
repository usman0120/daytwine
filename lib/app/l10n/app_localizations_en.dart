// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppTextEn extends AppText {
  AppTextEn([String locale = 'en']) : super(locale);

  @override
  String get fajr => 'Fajr';

  @override
  String done(String name) {
    return '$name, done';
  }

  @override
  String get morningRoutine => 'Morning routine';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get water => 'Water';

  @override
  String markAsDone(String name) {
    return '$name, mark as done';
  }

  @override
  String ofGlasses(int count, int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$count of $target glasses',
      one: '$count of $target glass',
    );
    return '$_temp0';
  }

  @override
  String get meals => 'Meals';

  @override
  String ofMeals(String count, String target) {
    return '$count of $target meals';
  }

  @override
  String get asr => 'Asr';

  @override
  String get study => 'Study';

  @override
  String get start => 'Start';

  @override
  String get sun => 'Sun';

  @override
  String get mon => 'Mon';

  @override
  String get tue => 'Tue';

  @override
  String get wed => 'Wed';

  @override
  String get thu => 'Thu';

  @override
  String get fri => 'Fri';

  @override
  String get sat => 'Sat';

  @override
  String get friday => 'Friday';

  @override
  String get january => 'January';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get jan => 'Jan';

  @override
  String get feb => 'Feb';

  @override
  String get february => 'February';

  @override
  String get mar => 'Mar';

  @override
  String get march => 'March';

  @override
  String get apr => 'Apr';

  @override
  String get april => 'April';

  @override
  String get may => 'May';

  @override
  String get jun => 'Jun';

  @override
  String get june => 'June';

  @override
  String get jul => 'Jul';

  @override
  String get july => 'July';

  @override
  String get aug => 'Aug';

  @override
  String get august => 'August';

  @override
  String get sep => 'Sep';

  @override
  String get september => 'September';

  @override
  String get oct => 'Oct';

  @override
  String get october => 'October';

  @override
  String get nov => 'Nov';

  @override
  String get november => 'November';

  @override
  String get dec => 'Dec';

  @override
  String get december => 'December';

  @override
  String get done2 => 'Done';

  @override
  String get stillOpen => 'Still open';

  @override
  String get missed => 'Missed';

  @override
  String get excused => 'Excused';

  @override
  String get illDoIt => 'I\'ll do it';

  @override
  String get once => 'once';

  @override
  String get everyDay => 'every day';

  @override
  String get noReminder => 'no reminder';

  @override
  String get keepYourDayHelpSomeoneKeepTheirs =>
      'Keep your day. Help someone keep theirs.';

  @override
  String get dawn => 'Dawn';

  @override
  String get notifications => 'Notifications';

  @override
  String get aSimpleDailyListForPrayersMeals =>
      'A simple daily list for prayers, meals, study and everything that repeats. It works without internet.';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get iHaveAnInvite => 'I have an invite';

  @override
  String get restoreABackup => 'Restore a backup';

  @override
  String get back => 'Back';

  @override
  String get addARoutine => 'Add a routine';

  @override
  String get today => 'Today';

  @override
  String get calendar => 'Calendar';

  @override
  String get people => 'People';

  @override
  String get settings => 'Settings';

  @override
  String get close => 'Close';

  @override
  String get ok => 'OK';

  @override
  String get moreLanguagesWillComeLaterTellUs =>
      'More languages will come later. Tell us which one you need.';

  @override
  String get datesAndTime => 'Dates and time';

  @override
  String get timeZone => 'Time zone';

  @override
  String get weekStartsOn => 'Week starts on';

  @override
  String get timeFormat => 'Time format';

  @override
  String get myDayEndsAt => 'My day ends at';

  @override
  String get forPeopleWhoSleepLate => 'For people who sleep late';

  @override
  String get midnight => 'Midnight';

  @override
  String get whenYouTravelYourRoutinesFollowYour =>
      'When you travel, your routines follow your new local time. Your past days stay as they were.';

  @override
  String get languageAndRegion => 'Language and region';

  @override
  String get everydayCare => 'Everyday care';

  @override
  String get brushBathWaterMeals => 'Brush, bath, water, meals';

  @override
  String get moveAndRest => 'Move and rest';

  @override
  String get walkExerciseStretchSleep => 'Walk, exercise, stretch, sleep';

  @override
  String get focusTimeRevisionReading => 'Focus time, revision, reading';

  @override
  String get muslimPrayer => 'Muslim prayer';

  @override
  String get fivePrayersQuranFasting => 'Five prayers, Quran, fasting';

  @override
  String get prayerAndReflection => 'Prayer and reflection';

  @override
  String get yourOwnFaithOrQuietTime => 'Your own faith or quiet time';

  @override
  String get forAChild => 'For a child';

  @override
  String get pictureStepsOnYourPhone => 'Picture steps on your phone';

  @override
  String get forAParent => 'For a parent';

  @override
  String get walkWaterMedicineACall => 'Walk, water, medicine, a call';

  @override
  String get continueLabel => 'Continue';

  @override
  String get whatDoYouWantToKeepUp => 'What do you want to keep up?';

  @override
  String get pickOneOrTwoYouCanAdd =>
      'Pick one or two. You can add more later.';

  @override
  String get inviteCode => 'Invite code';

  @override
  String get orPointYourPhoneCameraAtThe =>
      'Or point your phone camera at the QR code.';

  @override
  String get youWillSeeEverythingBeforeYouAccept =>
      'You will see everything before you accept.';

  @override
  String get signInAndRestore => 'Sign in and restore';

  @override
  String get getYourSyncedRoutinesBack => 'Get your synced routines back';

  @override
  String get openABackupFile => 'Open a backup file';

  @override
  String get savedEarlierFromSettings => 'Saved earlier from Settings';

  @override
  String get aBackupFileNeedsThePasswordYou =>
      'A backup file needs the password you chose when you saved it.';

  @override
  String get restore => 'Restore';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get orUseYourEmail => 'Or use your email';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get youngerChildrenUseAProfileOnA =>
      'Younger children use a profile on a parent’s phone';

  @override
  String get byContinuingYouAgreeToTheTerms =>
      'By continuing you agree to the Terms and Privacy Policy.';

  @override
  String get createAccount => 'Create account';

  @override
  String get iForgotMyPassword => 'I forgot my password';

  @override
  String get signIn => 'Sign in';

  @override
  String get neededOnlyForBackupAndSharing =>
      'Needed only for backup and sharing';

  @override
  String get chooseABackupFileOnYourPhone =>
      'Choose a backup file on your phone';

  @override
  String get city => 'City';

  @override
  String get useMyApproximateLocation => 'Use my approximate location';

  @override
  String get calculationMethod => 'Calculation method';

  @override
  String get ummAlQura => 'Umm al-Qura';

  @override
  String get karachi => 'Karachi';

  @override
  String get muslimWorldLeague => 'Muslim World League';

  @override
  String get egypt => 'Egypt';

  @override
  String get standard => 'Standard';

  @override
  String get hanafi => 'Hanafi';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String get compareWithYourMosqueYouCanAdjust =>
      'Compare with your mosque. You can adjust each time by a few minutes.';

  @override
  String get theseLookRight => 'These look right';

  @override
  String get prayerTimes => 'Prayer times';

  @override
  String get calculatedOnYourPhone => 'Calculated on your phone';

  @override
  String get daytwineNow => 'Daytwine, now';

  @override
  String get asrHasStarted => 'Asr has started';

  @override
  String get later => 'Later';

  @override
  String get remindersComeFromYourOwnPhoneEven =>
      'Reminders come from your own phone, even with no internet. You choose which routines get one.';

  @override
  String get eveningFinishYourDay => 'Evening: finish your day';

  @override
  String get allowReminders => 'Allow reminders';

  @override
  String get notNow => 'Not now';

  @override
  String get wouldRemindersHelp => 'Would reminders help?';

  @override
  String ofDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get day => 'Day';

  @override
  String get previewAnotherTimeOfDay => 'Preview another time of day';

  @override
  String get tapToReadAndReply => 'Tap to read and reply';

  @override
  String get finishMyDay => 'Finish my day';

  @override
  String get name => 'Name';

  @override
  String get thisIsTheNamePeopleYouShare =>
      'This is the name people you share with will see.';

  @override
  String get signedInWithGoogle => 'Signed in with Google';

  @override
  String get homeCity => 'Home city';

  @override
  String get followsThisPhone => 'Follows this phone';

  @override
  String get signOut => 'Sign out';

  @override
  String get yourDataStaysOnThisPhone => 'Your data stays on this phone';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get removesYourAccountAndSyncedData =>
      'Removes your account and synced data';

  @override
  String get profile => 'Profile';

  @override
  String get weSentAResetLinkToYour => 'We sent a reset link to your email';

  @override
  String get dusk => 'Dusk';

  @override
  String get newLabel => 'New';

  @override
  String get earlier => 'Earlier';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get yourWeekIsReady => 'Your week is ready';

  @override
  String get seeHowItWent => 'See how it went';

  @override
  String get finished => 'Finished';

  @override
  String get youAreLookingAtAPastDay =>
      'You are looking at a past day. Tap a circle to correct it: done, missed or excused.';

  @override
  String get backToToday => 'Back to today';

  @override
  String get markAsNotDone => 'Mark as not done';

  @override
  String get doneAtAnotherTime => 'Done at another time';

  @override
  String get chooseTheTime => 'Choose the time';

  @override
  String get excuseIt => 'Excuse it';

  @override
  String get itWillNotCountAsMissed => 'It will not count as missed';

  @override
  String get detailsAndHistory => 'Details and history';

  @override
  String get edit => 'Edit';

  @override
  String get brushTeeth => 'Brush teeth';

  @override
  String stepOf(Object v0, Object v1) {
    return 'Step $v0 of $v1';
  }

  @override
  String get skipThisStep => 'Skip this step';

  @override
  String get doneNow => 'Done now';

  @override
  String get theTimerKeepsCountingIfYouLeave =>
      'The timer keeps counting if you leave the app.';

  @override
  String get finishAndSave => 'Finish and save';

  @override
  String get walk => 'Walk';

  @override
  String get putAStampOnIt => 'Put a stamp on it';

  @override
  String get love => 'Love';

  @override
  String get clap => 'Clap';

  @override
  String get prayer => 'Prayer';

  @override
  String get smile => 'Smile';

  @override
  String get strong => 'Strong';

  @override
  String get rose => 'Rose';

  @override
  String get oneShortLineOptional => 'One short line (optional)';

  @override
  String get soGladToHearIt => 'So glad to hear it!';

  @override
  String get wellDone => 'Well done';

  @override
  String get proudOfYou => 'Proud of you';

  @override
  String get restWell => 'Rest well';

  @override
  String get thinkingOfYou => 'Thinking of you';

  @override
  String get sendMyReply => 'Send my reply';

  @override
  String get report => 'Report';

  @override
  String get didItAlreadyTapDoneIfNot =>
      'Did it already? Tap Done. If not, a reason is optional.';

  @override
  String get addAFewWordsOptional => 'Add a few words (optional)';

  @override
  String get busy => 'Busy';

  @override
  String get unwell => 'Unwell';

  @override
  String get travelling => 'Travelling';

  @override
  String get forgot => 'Forgot';

  @override
  String get resting => 'Resting';

  @override
  String get other => 'Other';

  @override
  String get howWasToday => 'How was today?';

  @override
  String get hardDay => 'Hard day';

  @override
  String get notGreat => 'Not great';

  @override
  String get okay => 'Okay';

  @override
  String get good => 'Good';

  @override
  String get great => 'Great';

  @override
  String get aShortNote => 'A short note';

  @override
  String get oneLineAboutYourDay => 'One line about your day';

  @override
  String get sendTo => 'Send to';

  @override
  String get whatTheyWillSee => 'What they will see';

  @override
  String get doneMissedReasonsMoodAndNote =>
      'Done, missed, reasons, mood and note';

  @override
  String get sendByItselfEveryDay => 'Send by itself every day';

  @override
  String get off => 'Off';

  @override
  String get previewAndSend => 'Preview and send';

  @override
  String get saveOnlyForMe => 'Save only for me';

  @override
  String get finishYourDay => 'Finish your day';

  @override
  String you(Object v0) {
    return 'You: $v0';
  }

  @override
  String get changeMyReply => 'Change my reply';

  @override
  String get backToPeople => 'Back to People';

  @override
  String get myDay => 'My day';

  @override
  String get changeMyUpdate => 'Change my update';

  @override
  String get takeItBack => 'Take it back';

  @override
  String get time => 'Time';

  @override
  String get whoSeesIt => 'Who sees it';

  @override
  String get addToMyDay => 'Add to my day';

  @override
  String get changeItFirst => 'Change it first';

  @override
  String get notForMe => 'Not for me';

  @override
  String get getDressed => 'Get dressed';

  @override
  String get confirmAll => 'Confirm all';

  @override
  String get confirmSteps => 'Confirm steps';

  @override
  String get dayByDay => 'Day by day';

  @override
  String get mostSteady => 'Most steady';

  @override
  String get worthALook => 'Worth a look';

  @override
  String get bestDay => 'Best day';

  @override
  String get oneSmallThingForNextWeek => 'One small thing for next week';

  @override
  String get alarmForSundayFajr => 'Alarm for Sunday Fajr';

  @override
  String get nothingIAmFine => 'Nothing, I am fine';

  @override
  String get shareAsAPicture => 'Share as a picture';

  @override
  String get yourWeek => 'Your week';

  @override
  String get guestsCameOver => 'Guests came over';

  @override
  String get pause => 'Pause';

  @override
  String get all => 'All';

  @override
  String get care => 'Care';

  @override
  String get family => 'Family';

  @override
  String get forASeason => 'For a season';

  @override
  String get ramadan => 'Ramadan';

  @override
  String get fastingTaraweehQuran => 'Fasting, Taraweeh, Quran';

  @override
  String get examWeeks => 'Exam weeks';

  @override
  String get revisionBlocksSleepBreaks => 'Revision blocks, sleep, breaks';

  @override
  String get readyRoutines => 'Ready routines';

  @override
  String get addOneWithATap => 'Add one with a tap';

  @override
  String get morningAndNight => 'Morning and night';

  @override
  String get bath => 'Bath';

  @override
  String get everyDay2 => 'Every day';

  @override
  String get drinkWater => 'Drink water';

  @override
  String get tidyUp => 'Tidy up';

  @override
  String get youCanChangeEveryTargetAndTime =>
      'You can change every target and time later.';

  @override
  String get stretch => 'Stretch';

  @override
  String get everyNight => 'Every night';

  @override
  String get revision => 'Revision';

  @override
  String get read => 'Read';

  @override
  String get suhoorEnds => 'suhoor ends';

  @override
  String get iftar => 'iftar';

  @override
  String get fasts => 'fasts';

  @override
  String get todaysFast => 'Today\'s fast';

  @override
  String get logAtSunset => 'Log at sunset';

  @override
  String get taraweeh => 'Taraweeh';

  @override
  String get afterIsha => 'After Isha';

  @override
  String get quran => 'Quran';

  @override
  String get pauseFastsAndPrayers => 'Pause fasts and prayers';

  @override
  String get privateNeverShownToAnyone => 'Private. Never shown to anyone.';

  @override
  String get startDate => 'Start date';

  @override
  String get followYourLocalMoonSighting => 'Follow your local moon sighting';

  @override
  String get addedToYourDay => 'Added to your day';

  @override
  String get daysDone => 'days done';

  @override
  String get dayStreak => 'day streak';

  @override
  String get bestStreak => 'best streak';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get usualTime => 'Usual time';

  @override
  String get goal => 'Goal';

  @override
  String get travelIllnessOrABreak => 'Travel, illness or a break';

  @override
  String get shareWithSomeone => 'Share with someone';

  @override
  String get theySeeOnlyThisRoutine => 'They see only this routine';

  @override
  String get archive => 'Archive';

  @override
  String get keepsAllHistory => 'Keeps all history';

  @override
  String get toCome => 'To come';

  @override
  String get goalsAddUpByThemselvesFromWhat =>
      'Goals add up by themselves from what you log.';

  @override
  String get newGoal => 'New goal';

  @override
  String get goals => 'Goals';

  @override
  String get pausedDaysAreNeutralTheyNeverCount =>
      'Paused days are neutral. They never count as missed.';

  @override
  String get travel => 'Travel';

  @override
  String get illness => 'Illness';

  @override
  String get aBreak => 'A break';

  @override
  String get untilIReturn => 'Until I return';

  @override
  String get someoneWithAPhone => 'Someone with a phone';

  @override
  String get theyAcceptYourInviteAndStayIn =>
      'They accept your invite and stay in control';

  @override
  String get aChildOnThisPhone => 'A child on this phone';

  @override
  String get noAccountNeeded => 'No account needed';

  @override
  String get theirName => 'Their name';

  @override
  String get theyAreMy => 'They are my';

  @override
  String get parent => 'Parent';

  @override
  String get partner => 'Partner';

  @override
  String get brotherOrSister => 'Brother or sister';

  @override
  String get friend => 'Friend';

  @override
  String get relative => 'Relative';

  @override
  String get whoDoesTheRoutines => 'Who does the routines?';

  @override
  String get forThem => 'For them';

  @override
  String get bothOfUs => 'Both of us';

  @override
  String get theyDoTheRoutinesYouSeeHow =>
      'They do the routines. You see how it goes.';

  @override
  String get next => 'Next';

  @override
  String get whoIsItFor => 'Who is it for?';

  @override
  String get archivedYourHistoryIsKept => 'Archived. Your history is kept.';

  @override
  String get howDoYouTrackIt => 'How do you track it?';

  @override
  String get tick => 'Tick';

  @override
  String get count => 'Count';

  @override
  String get timer => 'Timer';

  @override
  String get clockTime => 'Clock time';

  @override
  String get steps => 'Steps';

  @override
  String get doneOrNotDone => 'Done or not done.';

  @override
  String get colour => 'Colour';

  @override
  String get more => 'More';

  @override
  String get startAndEndDates => 'Start and end dates';

  @override
  String get startsTodayNoEnd => 'Starts today, no end';

  @override
  String get followsMeWhenITravel => 'Follows me when I travel';

  @override
  String get quickAmounts => 'Quick amounts';

  @override
  String get changesStartTodayPastDaysKeepTheir =>
      'Changes start today. Past days keep their old target.';

  @override
  String get save => 'Save';

  @override
  String get editRoutine => 'Edit routine';

  @override
  String get aShortListDoneInOrder => 'A short list done in order.';

  @override
  String get aQuickAnswerLikeHowYouFeel => 'A quick answer, like how you feel.';

  @override
  String get onWeekdays => 'on weekdays';

  @override
  String get chooseADate => 'Choose a date';

  @override
  String get followMeWhenITravel => 'Follow me when I travel';

  @override
  String get goodForCallsHome => 'Good for calls home';

  @override
  String get saved => 'Saved';

  @override
  String get whatIsIt => 'What is it?';

  @override
  String get paySchoolFees => 'Pay school fees';

  @override
  String get oneTime => 'One time';

  @override
  String get everyYear => 'Every year';

  @override
  String get date => 'Date';

  @override
  String get anyTime => 'Any time';

  @override
  String get noneYet => 'None yet';

  @override
  String get reminder => 'Reminder';

  @override
  String get oneDayBefore => 'One day before';

  @override
  String get taskOrDate => 'Task or date';

  @override
  String get youPressSendYourself => 'You press Send yourself';

  @override
  String get showMeFirst => 'Show me first';

  @override
  String get aReminderLetsYouCheckItBefore =>
      'A reminder lets you check it before it goes';

  @override
  String get include => 'Include';

  @override
  String get whatIFinished => 'What I finished';

  @override
  String get whatIMissed => 'What I missed';

  @override
  String get myReasons => 'My reasons';

  @override
  String get moodAndNote => 'Mood and note';

  @override
  String get prayers => 'Prayers';

  @override
  String get offUnlessYouChooseIt => 'Off unless you choose it';

  @override
  String get previewAnUpdate => 'Preview an update';

  @override
  String get dailyUpdates => 'Daily updates';

  @override
  String get whatYouSendAboutYourDay => 'What you send about your day';

  @override
  String get prayersAreNotIncludedYouCanChange =>
      'Prayers are not included. You can change that in Daily updates.';

  @override
  String get yourUpdate => 'Your update';

  @override
  String get yourDayIsSaved => 'Your day is saved';

  @override
  String get bedtime => 'Bedtime';

  @override
  String get yourPhoneSendsItIfThePhone =>
      'Your phone sends it. If the phone is off or offline, it goes when it connects again.';

  @override
  String get opensYourPhonesShareMenu => 'Opens your phone’s share menu';

  @override
  String get insights => 'Insights';

  @override
  String get tapASquareToChangeItDone =>
      'Tap a square to change it: done, missed or excused.';

  @override
  String get missed2 => 'missed';

  @override
  String get done3 => 'done';

  @override
  String get toCome2 => 'to come';

  @override
  String get fillInSeveralDays => 'Fill in several days';

  @override
  String get darkerDaysAreFullerDaysTapA =>
      'Darker days are fuller days. Tap a month to open it.';

  @override
  String get vsLastMonth => 'vs last month';

  @override
  String get fullDays => 'full days';

  @override
  String get whichDaysGoBest => 'Which days go best?';

  @override
  String get whatWeNoticed => 'What we noticed';

  @override
  String get fajrSlipsOnSundays => 'Fajr slips on Sundays';

  @override
  String get waterIsImproving => 'Water is improving';

  @override
  String get milestones => 'Milestones';

  @override
  String get weekRecap => 'Week recap';

  @override
  String get makeUpPrayers => 'Make-up prayers';

  @override
  String get pauseForTravelOrIllness => 'Pause for travel or illness';

  @override
  String get excused2 => 'excused';

  @override
  String get thisWeek => 'This week';

  @override
  String get lastWeek => 'Last week';

  @override
  String get theseEntriesAreMarkedAddedLaterWith =>
      'These entries are marked \"Added later\" with today’s time.';

  @override
  String get tapSquaresToChangeThem => 'Tap squares to change them';

  @override
  String get stillToCome => 'Still to come';

  @override
  String done4(Object v0, Object v1) {
    return '$v0: $v1% done';
  }

  @override
  String get firstFullDay => 'First full day';

  @override
  String get backAgain => 'Back again';

  @override
  String get returnedAfterAWeekAway => 'Returned after a week away';

  @override
  String get anyDayWithAtLeastOneRoutine =>
      'Any day with at least one routine counts';

  @override
  String get theyStayYoursEvenAfterABreak =>
      'They stay yours, even after a break';

  @override
  String get iWantToReach => 'I want to reach';

  @override
  String get thisMonth => 'This month';

  @override
  String get thisYear => 'This year';

  @override
  String get savedMarkedAsAddedLater => 'Saved. Marked as added later.';

  @override
  String left(Object v0) {
    return '$v0 left';
  }

  @override
  String get logOne => 'Log one';

  @override
  String get oneADay => 'One a day';

  @override
  String get aPaceYouChoseChangeItAny =>
      'A pace you chose. Change it any time.';

  @override
  String get setStartingNumbers => 'Set starting numbers';

  @override
  String get anEstimateIsFine => 'An estimate is fine';

  @override
  String get makingUpAPrayerNeverChangesThe =>
      'Making up a prayer never changes the original day. For rulings, ask someone you trust.';

  @override
  String get atYourOwnPace => 'At your own pace';

  @override
  String get moonSightingDiffersByPlaceCorrectThe =>
      'Moon sighting differs by place. Correct the date if needed.';

  @override
  String get hijriDate => 'Hijri date';

  @override
  String get peopleIHelp => 'People I help';

  @override
  String get justNow => 'Just now';

  @override
  String get here => 'Here';

  @override
  String get peopleWhoCareForMe => 'People who care for me';

  @override
  String get getsMyDailyUpdate => 'Gets my daily update';

  @override
  String get makeAPlanForSomeone => 'Make a plan for someone';

  @override
  String get everyoneUnderTheirOwnSky => 'Everyone under their own sky';

  @override
  String get enterACode => 'Enter a code';

  @override
  String get you2 => 'You';

  @override
  String get updates => 'Updates';

  @override
  String get breakfast => 'Breakfast';

  @override
  String get medicine => 'Medicine';

  @override
  String get dinner => 'Dinner';

  @override
  String get sendAKindWord => 'Send a kind word';

  @override
  String get suggestARoutine => 'Suggest a routine';

  @override
  String get planSettings => 'Plan settings';

  @override
  String get today2 => 'today';

  @override
  String get daysThisWeek => 'days this week';

  @override
  String get toConfirm => 'to confirm';

  @override
  String get startChildMode => 'Start child mode';

  @override
  String get bigPicturesNothingElseToTap => 'Big pictures, nothing else to tap';

  @override
  String get editSteps => 'Edit steps';

  @override
  String get morningBedtime => 'Morning, bedtime';

  @override
  String get addAnotherParent => 'Add another parent';

  @override
  String get theyUseTheirOwnPhone => 'They use their own phone';

  @override
  String get onThisPhone => 'On this phone';

  @override
  String get sees => 'Sees';

  @override
  String get dailyUpdateOnly => 'Daily update only';

  @override
  String get since => 'Since';

  @override
  String get pauseSharing => 'Pause sharing';

  @override
  String get nothingNewIsSent => 'Nothing new is sent';

  @override
  String get safety => 'Safety';

  @override
  String get reportOrBlockSomeone => 'Report or block someone';

  @override
  String get weNeverTellThem => 'We never tell them';

  @override
  String get noOneCanBeAddedHereWithout =>
      'No one can be added here without you.';

  @override
  String get whoCanSeeMyDay => 'Who can see my day';

  @override
  String get fromOthers => 'From others';

  @override
  String get fromMe => 'From me';

  @override
  String get oneUpdateADayAndOneReply =>
      'One update a day and one reply each. This is not a chat.';

  @override
  String get seeAllUpdates => 'See all updates';

  @override
  String get aGentleReminder => 'A gentle reminder';

  @override
  String get routine => 'Routine';

  @override
  String get fruit => 'Fruit';

  @override
  String get callAFriend => 'Call a friend';

  @override
  String get whyOptional => 'Why? (optional)';

  @override
  String get itMayHelpYourKnee => 'It may help your knee';

  @override
  String get sendSuggestion => 'Send suggestion';

  @override
  String get routines => 'Routines';

  @override
  String get suggestAnother => 'Suggest another';

  @override
  String get myEveningSummary => 'My evening summary';

  @override
  String get inviteAnotherHelper => 'Invite another helper';

  @override
  String get leaveThisPlan => 'Leave this plan';

  @override
  String get accessEndsWhenBothPhonesAreOnline =>
      'Access ends when both phones are online. No reason is shown to the other person.';

  @override
  String get yesEndIt => 'Yes, end it';

  @override
  String get cancel => 'Cancel';

  @override
  String get areYouSure => 'Are you sure?';

  @override
  String get nameOrNickname => 'Name or nickname';

  @override
  String get pictureSteps => 'Picture steps';

  @override
  String get morning => 'Morning';

  @override
  String get wakeUpBrushDressBreakfast => 'Wake up, brush, dress, breakfast';

  @override
  String get tidyBathTeethStory => 'Tidy, bath, teeth, story';

  @override
  String get afterSchool => 'After school';

  @override
  String get snackHomeworkPlay => 'Snack, homework, play';

  @override
  String get iConfirmFinishedSteps => 'I confirm finished steps';

  @override
  String get offMeansTheyCountAtOnce => 'Off means they count at once';

  @override
  String get noAccountEmailOrBirthDateIs =>
      'No account, email or birth date is needed.';

  @override
  String get addAChild => 'Add a child';

  @override
  String get staysOnYourPhone => 'Stays on your phone';

  @override
  String get youBothDoThemAndSeeEach =>
      'You both do them and see each other. This feels fairer and often lasts longer.';

  @override
  String whatWouldHelp(Object v0) {
    return 'What would help $v0?';
  }

  @override
  String get howAreYouToday => 'How are you today?';

  @override
  String get readTogether => 'Read together';

  @override
  String get callHome => 'Call home';

  @override
  String get writeMyOwn => 'Write my own';

  @override
  String get startSmallThreeOrFourRoutinesAre =>
      'Start small. Three or four routines are easier to accept.';

  @override
  String get waterThePlants => 'Water the plants';

  @override
  String get addToThePlan => 'Add to the plan';

  @override
  String get writeYourOwn => 'Write your own';

  @override
  String get timesAreInTheirLocalTime => 'Times are in their local time';

  @override
  String get youWillSee => 'You will see';

  @override
  String get whatIsDoneAndWhen => 'What is done, and when';

  @override
  String get reasonsTheyChooseToShare => 'Reasons they choose to share';

  @override
  String get theirDailyUpdate => 'Their daily update';

  @override
  String get youWillNeverSee => 'You will never see';

  @override
  String get theirOtherRoutinesAndPrayers => 'Their other routines and prayers';

  @override
  String get locationMessagesOrPhoneUse => 'Location, messages or phone use';

  @override
  String get makeTheInvite => 'Make the invite';

  @override
  String get timesAndSharing => 'Times and sharing';

  @override
  String get inTheirLocalTime => 'In their local time';

  @override
  String get noon => 'Noon';

  @override
  String get afternoon => 'Afternoon';

  @override
  String get evening => 'Evening';

  @override
  String invite(Object v0) {
    return 'Invite $v0';
  }

  @override
  String get inviteQrCode => 'Invite QR code';

  @override
  String get addAShortMessage => 'Add a short message';

  @override
  String get iMadeThisForYouTryIt => 'I made this for you. Try it with me?';

  @override
  String get sendTheLink => 'Send the link';

  @override
  String get copyTheLink => 'Copy the link';

  @override
  String get linkCopied => 'Link copied';

  @override
  String planFor(Object v0) {
    return 'Plan for $v0';
  }

  @override
  String get nothingIsTrackedUntilTheyAccept =>
      'Nothing is tracked until they accept.';

  @override
  String get suggested => 'Suggested';

  @override
  String get showTheInviteAgain => 'Show the invite again';

  @override
  String get changeThePlan => 'Change the plan';

  @override
  String get beforeTheyAccept => 'Before they accept';

  @override
  String get cancelTheInvite => 'Cancel the invite';

  @override
  String get theLinkStopsWorking => 'The link stops working';

  @override
  String get waitingForAnAnswer => 'Waiting for an answer';

  @override
  String get inviteCancelled => 'Invite cancelled';

  @override
  String get chooseWhatYouWant => 'Choose what you want';

  @override
  String get theseRoutinesAndTheirTimes => 'These routines and their times';

  @override
  String get yourDailyUpdateIfYouSendIt => 'Your daily update, if you send it';

  @override
  String get anythingElseInYourApp => 'Anything else in your app';

  @override
  String get yourLocationOrYourPhoneUse => 'Your location or your phone use';

  @override
  String get youCanPauseOrLeaveAtAny => 'You can pause or leave at any time.';

  @override
  String get acceptThese => 'Accept these';

  @override
  String get noThanks => 'No thanks';

  @override
  String get whatIsWrong => 'What is wrong?';

  @override
  String get unkindOrThreateningWords => 'Unkind or threatening words';

  @override
  String get pressureToShareOrLogThings => 'Pressure to share or log things';

  @override
  String get iDoNotKnowThisPerson => 'I do not know this person';

  @override
  String get somethingElse => 'Something else';

  @override
  String get tellUsMoreOptional => 'Tell us more (optional)';

  @override
  String get onlyOurSupportSeesThis => 'Only our support sees this';

  @override
  String get ifYouAreInDangerContactLocal =>
      'If you are in danger, contact local emergency services or someone you trust.';

  @override
  String get blockAndReport => 'Block and report';

  @override
  String get onlyBlock => 'Only block';

  @override
  String get reportOrBlock => 'Report or block';

  @override
  String get updateRemoved => 'Update removed';

  @override
  String get sharingPaused => 'Sharing paused';

  @override
  String get blockedTheyCanNoLongerSeeYour =>
      'Blocked. They can no longer see your day.';

  @override
  String get holdForAGrownUp => 'Hold for a grown-up';

  @override
  String get confirmed => 'Confirmed';

  @override
  String get app => 'App';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeColourTextSize => 'Theme, colour, text size';

  @override
  String get light => 'Light';

  @override
  String get languageDatesTimeZone => 'Language, dates, time zone';

  @override
  String get reminders => 'Reminders';

  @override
  String get soundQuietHoursCheck => 'Sound, quiet hours, check';

  @override
  String get prayerAndHijri => 'Prayer and Hijri';

  @override
  String get timesMethodRamadan => 'Times, method, Ramadan';

  @override
  String get sharingAndPrivacy => 'Sharing and privacy';

  @override
  String get sendYourDayByHandOrBy => 'Send your day, by hand or by itself';

  @override
  String get privacyAndSecurity => 'Privacy and security';

  @override
  String get appLockHiddenReminders => 'App lock, hidden reminders';

  @override
  String get dataAndBackup => 'Data and backup';

  @override
  String get exportRestoreDelete => 'Export, restore, delete';

  @override
  String get helpAndLegal => 'Help and legal';

  @override
  String get helpAndSupport => 'Help and support';

  @override
  String get questionsContactUs => 'Questions, contact us';

  @override
  String get aboutDaytwine => 'About Daytwine';

  @override
  String get versionWhatIsNew => 'Version, what is new';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get theme => 'Theme';

  @override
  String get dark => 'Dark';

  @override
  String get sameAsPhone => 'Same as phone';

  @override
  String get petrol => 'Petrol';

  @override
  String get indigo => 'Indigo';

  @override
  String get forest => 'Forest';

  @override
  String get textSize => 'Text size';

  @override
  String get normal => 'Normal';

  @override
  String get large => 'Large';

  @override
  String get lessMotion => 'Less motion';

  @override
  String get stopsMovingPictures => 'Stops moving pictures';

  @override
  String get preview => 'Preview';

  @override
  String get reminderCheck => 'Reminder check';

  @override
  String get sound => 'Sound';

  @override
  String get vibration => 'Vibration';

  @override
  String get groupRemindersTogether => 'Group reminders together';

  @override
  String get quietHours => 'Quiet hours';

  @override
  String get quietAtNight => 'Quiet at night';

  @override
  String get whatTheyLookLike => 'What they look like';

  @override
  String get cityAndMethod => 'City and method';

  @override
  String get adjustMinutes => 'Adjust minutes';

  @override
  String get noChanges => 'No changes';

  @override
  String get showHijriDate => 'Show Hijri date';

  @override
  String get jumuahOnFridays => 'Jumu\'ah on Fridays';

  @override
  String get inPlaceOfDhuhr => 'In place of Dhuhr';

  @override
  String get askAboutCongregation => 'Ask about congregation';

  @override
  String get aSmallExtraStep => 'A small extra step';

  @override
  String get ramadanMode => 'Ramadan mode';

  @override
  String get asksYouBeforeItStarts => 'Asks you before it starts';

  @override
  String get pausePrayersAndFasts => 'Pause prayers and fasts';

  @override
  String get privateToYou => 'Private to you';

  @override
  String get youCanTurnTheWholePrayerPart =>
      'You can turn the whole prayer part off in Ready routines.';

  @override
  String get appLock => 'App lock';

  @override
  String get fingerprintFaceOrPin => 'Fingerprint, face or PIN';

  @override
  String get hideWordsInReminders => 'Hide words in reminders';

  @override
  String get showsOnlyYouHaveAReminder => 'Shows only \"You have a reminder\"';

  @override
  String get shareUsageStatistics => 'Share usage statistics';

  @override
  String get countsOnlyNeverNamesOrNotes =>
      'Counts only. Never names or notes.';

  @override
  String get daytwineNeverAsksForYourLocationIn =>
      'Daytwine never asks for your location in the background, contacts, camera or messages.';

  @override
  String get syncAndBackup => 'Sync and backup';

  @override
  String get syncNow => 'Sync now';

  @override
  String get everythingIsUpToDate => 'Everything is up to date';

  @override
  String get yourCopy => 'Your copy';

  @override
  String get exportAsATable => 'Export as a table';

  @override
  String get csvOpensInExcelOrSheets => 'CSV, opens in Excel or Sheets';

  @override
  String get saveABackupFile => 'Save a backup file';

  @override
  String get protectedWithAPassword => 'Protected with a password';

  @override
  String get delete => 'Delete';

  @override
  String get clearThisPhone => 'Clear this phone';

  @override
  String get syncedDataStaysInYourAccount =>
      'Synced data stays in your account';

  @override
  String get commonQuestions => 'Common questions';

  @override
  String get whyDidAReminderComeLate => 'Why did a reminder come late?';

  @override
  String get doesItWorkWithoutInternet => 'Does it work without internet?';

  @override
  String get canSomeoneSeeMyPrayers => 'Can someone see my prayers?';

  @override
  String get howDoIFixAPastDay => 'How do I fix a past day?';

  @override
  String get whatHappensIfIChangePhones => 'What happens if I change phones?';

  @override
  String get contact => 'Contact';

  @override
  String get writeToUs => 'Write to us';

  @override
  String get weAnswerByEmail => 'We answer by email';

  @override
  String get suggestAFeatureOrLanguage => 'Suggest a feature or language';

  @override
  String get version => 'Version';

  @override
  String get whatIsNew => 'What is new';

  @override
  String get website => 'Website';

  @override
  String get rateTheApp => 'Rate the app';

  @override
  String get legal => 'Legal';

  @override
  String get healthNotice => 'Health notice';

  @override
  String get openSourceLicences => 'Open-source licences';

  @override
  String get legalPagesAreShownInEnglishUntil =>
      'Legal pages are shown in English until the Urdu text is checked by a professional.';

  @override
  String get on => 'On';

  @override
  String get signedOutYouCanKeepUsingThe =>
      'Signed out. You can keep using the app.';

  @override
  String get thisCannotBeUndone => 'This cannot be undone';

  @override
  String get yourAccountAndProfile => 'Your account and profile';

  @override
  String get deleted => 'Deleted';

  @override
  String get yourRoutinesAndHistory => 'Your routines and history';

  @override
  String get updatesAndRepliesYouSent => 'Updates and replies you sent';

  @override
  String get peopleYouHelp => 'People you help';

  @override
  String get theyKeepTheirOwnHistory => 'They keep their own history';

  @override
  String get kept => 'Kept';

  @override
  String get exportMyDataFirst => 'Export my data first';

  @override
  String get wantABreakInsteadYouCanPause =>
      'Want a break instead? You can pause everything or sign out.';

  @override
  String get keepMyAccount => 'Keep my account';

  @override
  String get notificationsAllowed => 'Notifications allowed';

  @override
  String get exactTimeAllowed => 'Exact time allowed';

  @override
  String get batteryLimits => 'Battery limits';

  @override
  String get somePhonesStopRemindersToSaveBattery =>
      'Some phones stop reminders to save battery';

  @override
  String get onXiaomiOppoAndHuaweiPhonesAlso =>
      'On Xiaomi, Oppo and Huawei phones, also allow \"Autostart\" for Daytwine.';

  @override
  String get sendATestReminder => 'Send a test reminder';

  @override
  String get upToDate => 'Up to date';

  @override
  String get exportSavedToYourPhone => 'Export saved to your phone';

  @override
  String get withoutThisPasswordNobodyCanOpenThe =>
      'Without this password, nobody can open the file. We cannot reset it.';

  @override
  String get saveTheFile => 'Save the file';

  @override
  String get saveABackup => 'Save a backup';

  @override
  String get yourAccountAndSyncedDataStaySafe =>
      'Your account and synced data stay safe. Anything not yet synced is lost.';

  @override
  String get clearThisPhone2 => 'Clear this phone?';

  @override
  String get typeDelete => 'Type DELETE';

  @override
  String get youMayBeAskedToSignIn => 'You may be asked to sign in once more.';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get confirmItIsYou => 'Confirm it is you';

  @override
  String get yourAccountIsDeleted => 'Your account is deleted';

  @override
  String get syncedDataIsRemovedFromOurServers =>
      'Synced data is removed from our servers. Copies in system backups can take longer to disappear. The app on this phone is now empty.';

  @override
  String get startAgain => 'Start again';

  @override
  String get somePhonesStopAppsToSaveBattery =>
      'Some phones stop apps to save battery. Open Reminders, then Reminder check, and follow the steps for your phone.';

  @override
  String get yesLoggingRemindersAndHistoryWorkOffline =>
      'Yes. Logging, reminders and history work offline. Updates to other people go out when you connect.';

  @override
  String get noUnlessYouAddThemToA =>
      'No, unless you add them to a plan or turn them on in Daily updates.';

  @override
  String get openCalendarChooseWeekAndTapThe =>
      'Open Calendar, choose Week, and tap the square.';

  @override
  String get signInOnTheNewPhoneOr =>
      'Sign in on the new phone, or restore a backup file.';

  @override
  String get problem => 'Problem';

  @override
  String get question => 'Question';

  @override
  String get idea => 'Idea';

  @override
  String get whatHappened => 'What happened?';

  @override
  String get tellUsInAFewWords => 'Tell us in a few words';

  @override
  String get addPhoneDetails => 'Add phone details';

  @override
  String get phoneModelAndAppVersionOnly => 'Phone model and app version only';

  @override
  String get doNotSendPasswordsOrPrivateNotes =>
      'Do not send passwords or private notes.';

  @override
  String get send => 'Send';

  @override
  String get opensYourEmailApp => 'Opens your email app';

  @override
  String get sendYourDayAndGetAStamp => 'Send your day and get a stamp back';

  @override
  String get plansForPeopleYouLove => 'Plans for people you love';

  @override
  String get theyAcceptTheyStayInControl => 'They accept, they stay in control';

  @override
  String get worksOffline => 'Works offline';

  @override
  String get everythingImportantWithoutInternet =>
      'Everything important, without internet';

  @override
  String get opensInYourBrowser => 'Opens in your browser';

  @override
  String get opensGooglePlay => 'Opens Google Play';

  @override
  String get notAMedicalDevice => 'Not a medical device';

  @override
  String get daytwineDoesNotDiagnoseTreatCureOr =>
      'Daytwine does not diagnose, treat, cure or prevent any condition. Medicine reminders are plain reminders. They do not check doses or interactions.';

  @override
  String get alwaysFollowYourDoctorOrPharmacistIn =>
      'Always follow your doctor or pharmacist. In an emergency, contact local emergency services.';

  @override
  String get readexProFont => 'Readex Pro font';

  @override
  String get silOpenFontLicense => 'SIL Open Font License';

  @override
  String get cityList => 'City list';

  @override
  String get dailyUpdateArrives => 'Daily update arrives';

  @override
  String get open => 'Open';

  @override
  String get beforeYourUpdateGoes => 'Before your update goes';

  @override
  String get tapToCheckItFirst => 'Tap to check it first';

  @override
  String get check => 'Check';

  @override
  String get sendNow => 'Send now';

  @override
  String get homeScreenWidget => 'Home screen widget';

  @override
  String get walkAfterDinner => 'Walk after dinner';

  @override
  String get sevenPacks => 'Seven packs';

  @override
  String get somethingWithADueDate => 'Something with a due date';

  @override
  String get moreSettings => 'More settings';

  @override
  String get typeColourDates => 'Type, colour, dates';

  @override
  String get planForSomeoneElse => 'Plan for someone else';

  @override
  String get whatWouldYouLikeToKeepUp => 'What would you like to keep up?';

  @override
  String get anyTimeToday => 'Any time today';

  @override
  String get timeSaved => 'Time saved';

  @override
  String get aReasonIsOnlyForYouUnless =>
      'A reason is only for you, unless you add it to your daily update.';

  @override
  String get aFewWordsOptional => 'A few words (optional)';

  @override
  String get whyNotToday => 'Why not today?';

  @override
  String get excusedYourStreakIsSafe => 'Excused. Your streak is safe.';

  @override
  String get everyRoutineIsFinishedWouldYouLike =>
      'Every routine is finished. Would you like to tell someone?';

  @override
  String get allDoneToday => 'All done today';

  @override
  String get pausedComeBackWhenYouAreReady =>
      'Paused. Come back when you are ready.';

  @override
  String get goalSaved => 'Goal saved';

  @override
  String get addedToThePlan => 'Added to the plan';

  @override
  String get ended => 'Ended';

  @override
  String get backupSavedToYourPhone => 'Backup saved to your phone';

  @override
  String get thisPhoneIsCleared => 'This phone is cleared';

  @override
  String get min => 'min';

  @override
  String ofDays(Object v0, Object v1) {
    return '$v0 of $v1 days';
  }

  @override
  String ofHours(String count, String target) {
    return '$count of $target hours';
  }

  @override
  String ofPages(String count, String target) {
    return '$count of $target pages';
  }

  @override
  String get aRingMarksADayWhenEverything =>
      'A ring marks a day when everything was done.';

  @override
  String done5(Object v0) {
    return '$v0 done';
  }

  @override
  String get prayersAreIncludedBecauseYouChoseIt =>
      'Prayers are included, because you chose it.';

  @override
  String get aFreshStart => 'A fresh start';

  @override
  String get addYourFirstRoutine => 'Add your first routine';

  @override
  String get tapThePlusButton =>
      'Tap the plus button, or start from a ready pack.';

  @override
  String get browseReadyRoutines => 'Browse ready routines';

  @override
  String get paused => 'Paused';

  @override
  String prayedAt(String time) {
    return 'Prayed at $time';
  }

  @override
  String doneAtTime(String time) {
    return 'Done at $time';
  }

  @override
  String byTime(String time) {
    return 'By $time';
  }

  @override
  String countSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '$count step',
    );
    return '$_temp0';
  }

  @override
  String ofSteps(String count, String target) {
    return '$count of $target steps';
  }

  @override
  String countMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String ofMinutes(String count, String target) {
    return '$count of $target minutes';
  }

  @override
  String ofAmount(String count, String target) {
    return '$count of $target';
  }

  @override
  String ofUnit(String count, String target, String unit) {
    return '$count of $target $unit';
  }

  @override
  String timesAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times a week',
      one: 'Once a week',
    );
    return '$_temp0';
  }

  @override
  String twoDetails(String first, String second) {
    return '$first, $second';
  }

  @override
  String addAmountTo(String amount, String name) {
    return 'Add $amount to $name';
  }

  @override
  String amountTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    return '$_temp0';
  }

  @override
  String forMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'for $count minutes',
      one: 'for $count minute',
    );
    return '$_temp0';
  }

  @override
  String amountWithUnit(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String untilTime(String time) {
    return 'by $time';
  }

  @override
  String get withRating => 'with a 1 to 5 answer';

  @override
  String repeatTimesAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times a week',
      one: 'once a week',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'every $count days',
      one: 'every day',
    );
    return '$_temp0';
  }

  @override
  String repeatMonthly(int day) {
    return 'on day $day of each month';
  }

  @override
  String repeatYearly(String date) {
    return 'every year on $date';
  }

  @override
  String repeatOnce(String date) {
    return 'only on $date';
  }

  @override
  String repeatOnDays(String days) {
    return 'on $days';
  }

  @override
  String get anyTimeInSentence => 'any time';

  @override
  String get inTheMorning => 'in the morning';

  @override
  String get atNoon => 'at noon';

  @override
  String get inTheAfternoon => 'in the afternoon';

  @override
  String get inTheEvening => 'in the evening';

  @override
  String atTime(String time) {
    return 'at $time';
  }

  @override
  String get chosenDays => 'Chosen days';

  @override
  String get timesAWeekChoice => 'Times a week';

  @override
  String get everyFewDays => 'Every few days';

  @override
  String get onceAMonthChoice => 'Once a month';

  @override
  String get onceAYear => 'Once a year';

  @override
  String get justOnce => 'Just once';

  @override
  String get timesWeek => 'Times in a week';

  @override
  String get daysBetween => 'Every how many days?';

  @override
  String get dayOfTheMonth => 'Day of the month';

  @override
  String get shortMonthsUseTheirLastDay => 'Shorter months use their last day.';

  @override
  String get target => 'Target';

  @override
  String get minutesLabel => 'Minutes';

  @override
  String get unitLabel => 'Unit';

  @override
  String get unitTimes => 'times';

  @override
  String get unitGlasses => 'glasses';

  @override
  String get unitMl => 'ml';

  @override
  String get unitPages => 'pages';

  @override
  String get unitMeals => 'meals';

  @override
  String get unitHours => 'hours';

  @override
  String get anotherUnit => 'Another unit';

  @override
  String get oneLess => 'Less';

  @override
  String get oneMore => 'More';

  @override
  String get addAStep => 'Add a step';

  @override
  String stepNumber(int number) {
    return 'Step $number';
  }

  @override
  String removeName(String name) {
    return 'Remove $name';
  }

  @override
  String get endDate => 'End date';

  @override
  String get noEndDate => 'No end';

  @override
  String startsOn(String date) {
    return 'Starts $date';
  }

  @override
  String startedOn(String date) {
    return 'Started $date';
  }

  @override
  String endsOn(String date) {
    return 'ends $date';
  }

  @override
  String get noEndInDetail => 'no end';

  @override
  String get howYouTrackItStays =>
      'This routine has history, so the way you track it stays the same. To track it another way, add a new routine.';

  @override
  String get nothingPlanned => 'Nothing planned';

  @override
  String get newRoutine => 'New routine';

  @override
  String quickAmountNumber(int number) {
    return 'Button $number';
  }

  @override
  String get skyBlue => 'Sky blue';

  @override
  String get leafGreen => 'Leaf green';

  @override
  String get goldColour => 'Gold';

  @override
  String get roseColour => 'Rose';

  @override
  String get plumColour => 'Plum';

  @override
  String get clayColour => 'Clay';

  @override
  String get sleepBy11 => 'Sleep by 11';

  @override
  String get oneToFive => '1 to 5';

  @override
  String get addAmountsUntil =>
      'Add amounts until you reach a target, like 8 glasses or 2,000 ml.';

  @override
  String get countMinutesLike => 'Count minutes, like 30 minutes of study.';

  @override
  String get doItByATime => 'Do it by a time, like in bed by 11 PM.';

  @override
  String get listComma => ', ';

  @override
  String get addAtAnotherTime => 'Add at another time';

  @override
  String get thatTimeHasNotComeYet => 'That time has not come yet.';

  @override
  String get addedLater => 'Added later';

  @override
  String get removeTheExcuse => 'Remove the excuse';

  @override
  String takeAmountOff(String amount, String name) {
    return 'Take $amount off $name';
  }

  @override
  String ofGoalMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'of $count minutes',
      one: 'of $count minute',
    );
    return '$_temp0';
  }

  @override
  String shortMinutes(int count) {
    return '$count min';
  }

  @override
  String timerBeganOn(String date) {
    return 'Started $date. The minutes are saved on that day.';
  }

  @override
  String get clearTheTimer => 'Clear the timer';

  @override
  String get underAMinuteNothingSaved =>
      'Under a minute, so nothing was saved.';

  @override
  String stepsSaved(int count, int total) {
    return '$count of $total steps saved';
  }

  @override
  String get allStepsDone => 'All done!';

  @override
  String startNamed(String name) {
    return 'Start $name';
  }

  @override
  String continueNamed(String name) {
    return 'Continue $name';
  }

  @override
  String answerNamed(String name) {
    return 'Answer $name';
  }

  @override
  String get timerRunning => 'Timer running';

  @override
  String get timerPaused => 'Timer paused';

  @override
  String get earlierPeriod => 'Go back';

  @override
  String get laterPeriod => 'Go forward';

  @override
  String get partlyDone => 'Partly done';

  @override
  String cellMeaning(String name, String day, String state) {
    return '$name, $day, $state';
  }

  @override
  String percentOf(String name, String percent) {
    return '$name $percent';
  }

  @override
  String fullDay(String day) {
    return '$day, everything done';
  }

  @override
  String goalWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String goalOnDays(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name on $count days',
      one: '$name on $count day',
    );
    return '$_temp0';
  }

  @override
  String goalDaysLeft(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '$days day left',
    );
    return '$_temp0. About $amount a day.';
  }

  @override
  String goalDaysToGo(int days, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '$days day left',
    );
    return '$_temp0 and $left to go.';
  }

  @override
  String reachedOnDate(String date) {
    return 'Reached on $date';
  }

  @override
  String endedOnDate(String date) {
    return 'Ended on $date';
  }

  @override
  String labelWithUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get unitDays => 'days';

  @override
  String countHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '$count hour',
    );
    return '$_temp0';
  }

  @override
  String countDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String countWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '$count week',
    );
    return '$_temp0';
  }

  @override
  String get oneWeek => '1 week';

  @override
  String countMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '$count month',
    );
    return '$_temp0';
  }

  @override
  String hoursAndMinutes(String hours, String minutes) {
    return '$hours $minutes';
  }

  @override
  String get editGoal => 'Edit goal';

  @override
  String get deleteGoal => 'Delete goal';

  @override
  String get goalDeleted => 'Goal deleted';

  @override
  String get noGoalsYet => 'No goals yet';

  @override
  String get setSomethingToReach => 'Set something to reach';

  @override
  String statOfDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'of $count days',
      one: 'of $count day',
    );
    return '$_temp0';
  }

  @override
  String statOfWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'of $count weeks',
      one: 'of $count week',
    );
    return '$_temp0';
  }

  @override
  String get weekStreak => 'week streak';

  @override
  String missedMostlyOn(int count, int total, String weekday) {
    return '$count of the last $total misses were on ${weekday}s. A reminder may help.';
  }

  @override
  String betweenTimes(String from, String to) {
    return 'Between $from and $to';
  }

  @override
  String pausedUntil(String date) {
    return 'Paused until $date';
  }

  @override
  String get pausedUntilYouReturn => 'Paused until you return';

  @override
  String get endThePause => 'End the pause';

  @override
  String get welcomeBackTodayCounts => 'Welcome back. Today counts again.';

  @override
  String get undo => 'Undo';

  @override
  String twoDays(String from, String to) {
    return '$from to $to';
  }

  @override
  String get addARoutineFirst =>
      'Add a routine first. A goal counts what you log for it.';

  @override
  String get allChecksPassed => 'All 3 checks passed';

  @override
  String checksToFix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things to fix',
      one: '$count thing to fix',
    );
    return '$_temp0';
  }

  @override
  String get notAllowedYet => 'Tap to allow';

  @override
  String get mayComeLate => 'Reminders may come some minutes late';

  @override
  String get when3OrMoreComeAtOnce => 'When 3 or more come at once';

  @override
  String get aTestReminderWillArrive =>
      'A test reminder will arrive in 10 seconds';

  @override
  String get thisIsATestReminder => 'This is how a reminder looks';

  @override
  String aReminderAt(String time) {
    return 'a reminder at $time';
  }

  @override
  String get aReminderEachTime => 'a reminder each time';

  @override
  String get noReminderChoice => 'No reminder';

  @override
  String reminderAtTime(String time) {
    return 'At $time';
  }

  @override
  String get eachTime => 'Each time';

  @override
  String get anotherTime => 'Another time';

  @override
  String get soundInQuietHours => 'Sound in quiet hours too';

  @override
  String remindersTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines now',
      one: '$count routine now',
    );
    return '$_temp0';
  }

  @override
  String get youHaveAReminder => 'You have a reminder';

  @override
  String timeIsUp(String name) {
    return '$name: time is up';
  }

  @override
  String get silentReminders => 'Quiet reminders';

  @override
  String get exactTimeQuestion => 'Remind me at the exact time?';

  @override
  String get exactTimeReason =>
      'Your phone may hold reminders back for some minutes to save battery. On the next page you can allow Daytwine to be on time.';

  @override
  String get allowExactTime => 'Allow exact time';

  @override
  String get remindersAreOffInYourPhone =>
      'Reminders are off in your phone. Tap to allow them.';

  @override
  String timeRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String quietFromTime(String time) {
    return 'From $time';
  }

  @override
  String quietToTime(String time) {
    return 'Until $time';
  }

  @override
  String get soundsDuringQuietHoursOff =>
      'Reminders still arrive, without a sound.';

  @override
  String get aReminderEveryTwoHours => 'a reminder every 2 hours';

  @override
  String get everyTwoHours => 'Every 2 hours';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get exceptWhatYouHave => 'What you already have is not ticked.';

  @override
  String get waterEvery2Hours => 'Water, every 2 hours';

  @override
  String get onlyOnThisPhone => 'Everything stays on this phone';

  @override
  String get youUseItAsAGuest => 'You use Daytwine without an account';

  @override
  String zoneFollowsPhone(String zone) {
    return '$zone, follows this phone';
  }

  @override
  String get hours12 => '12-hour';

  @override
  String get hours24 => '24-hour';

  @override
  String get dayEndsLater =>
      'Until then, what you log counts for the day before.';

  @override
  String get clearGuest =>
      'Everything on this phone is deleted: routines, history and settings. Save a backup file first if you want to keep them.';

  @override
  String get clearGuestDetail => 'Deletes everything on it';

  @override
  String get backupTakesAMoment => 'This takes a few seconds.';

  @override
  String get backupRestored => 'Your backup is back';

  @override
  String get wrongBackupPassword =>
      'That password does not open this file. Nothing has changed.';

  @override
  String get notABackupFile =>
      'This is not a Daytwine backup file. Nothing has changed.';

  @override
  String get backupTooNew =>
      'This file was made by a newer Daytwine. Update the app first.';

  @override
  String get couldNotSaveFile => 'The file could not be saved';

  @override
  String get openTheBackup => 'Open the backup';

  @override
  String get replacesThisPhone =>
      'The backup takes the place of everything that is on this phone now.';

  @override
  String get csvResult => 'Result';

  @override
  String get csvAmount => 'Amount';

  @override
  String get csvNote => 'Note';

  @override
  String get statusSkipped => 'skipped';

  @override
  String versionNumber(String version) {
    return 'Version $version';
  }

  @override
  String get draftVersion => 'Draft, version 0.1';

  @override
  String get atLeast10Characters => 'At least 10 characters';

  @override
  String get showThePassword => 'Show the password';

  @override
  String get passwordOfTheFile => 'The password you chose for this file';

  @override
  String get couldNotOpenFile => 'The file could not be opened';

  @override
  String get noEmailApp => 'No email app was found on this phone';

  @override
  String get couldNotOpenLink => 'This could not be opened';

  @override
  String get yourProfile => 'You';

  @override
  String mailSubject(String topic) {
    return 'Daytwine: $topic';
  }

  @override
  String get jumuah => 'Jumu\'ah';

  @override
  String hasStarted(String name) {
    return '$name has started';
  }

  @override
  String prayedLateAt(String time) {
    return 'Prayed at $time, late';
  }

  @override
  String prayedInCongregationAt(String time) {
    return 'In congregation at $time';
  }

  @override
  String get inCongregation => 'In congregation';

  @override
  String get notRequired => 'Not required';

  @override
  String get markedNotRequired => 'Marked as not required';

  @override
  String get lastNight => 'Last night';

  @override
  String atPrayer(String prayer) {
    return 'at $prayer';
  }

  @override
  String afterPrayer(int minutes, String prayer) {
    return '$minutes minutes after $prayer';
  }

  @override
  String beforePrayer(int minutes, String prayer) {
    return '$minutes minutes before $prayer';
  }

  @override
  String minutesAfter(int minutes) {
    return '$minutes minutes after';
  }

  @override
  String minutesBefore(int minutes) {
    return '$minutes minutes before';
  }

  @override
  String get whenItStarts => 'When it starts';

  @override
  String get aReminderWhenItStarts => 'a reminder when it starts';

  @override
  String aReminderBefore(int minutes) {
    return 'a reminder $minutes minutes before';
  }

  @override
  String aReminderAfter(int minutes) {
    return 'a reminder $minutes minutes after';
  }

  @override
  String get hijriMonth1 => 'Muharram';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabi al-Awwal';

  @override
  String get hijriMonth4 => 'Rabi al-Thani';

  @override
  String get hijriMonth5 => 'Jumada al-Ula';

  @override
  String get hijriMonth6 => 'Jumada al-Thani';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Shaban';

  @override
  String get hijriMonth10 => 'Shawwal';

  @override
  String get hijriMonth11 => 'Dhu al-Qadah';

  @override
  String get hijriMonth12 => 'Dhu al-Hijjah';

  @override
  String hijriNoCorrection(String date) {
    return '$date, no correction';
  }

  @override
  String hijriCorrected(String date, String days) {
    return '$date, corrected by $days';
  }

  @override
  String todayIs(String date) {
    return 'Today is $date';
  }

  @override
  String signedMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String timesAdjusted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times changed',
      one: '$count time changed',
    );
    return '$_temp0';
  }

  @override
  String get isna => 'ISNA';

  @override
  String get typeYourCity => 'Type the name of your city';

  @override
  String get cityNotFound => 'No city with this name. Try a larger one nearby.';

  @override
  String citySetTo(String city) {
    return 'City set to $city';
  }

  @override
  String get placeNotFound =>
      'Your phone gave no place. Choose your city from the list.';

  @override
  String get chooseCityFirst => 'Choose your city to see the times.';

  @override
  String get chooseYourCity => 'Choose your city';

  @override
  String get farFromTheEquator => 'Fajr and Isha in summer';

  @override
  String get farFromTheEquatorWhy =>
      'Where you live, the sky hardly gets dark in summer. This rule keeps both times usable.';

  @override
  String get seventhOfNight => 'One seventh of the night';

  @override
  String get middleOfNight => 'Middle of the night';

  @override
  String get byTwilightAngle => 'By the angle';

  @override
  String get addPrayersFirst => 'Add the five prayers in Ready routines';

  @override
  String get turnPrayersOff => 'Turn the prayer part off';

  @override
  String get prayersAreOff => 'The prayer part is off. Your history is kept.';

  @override
  String perDay(int count) {
    return '$count a day';
  }

  @override
  String makeupLogged(String prayer) {
    return 'One make-up $prayer logged';
  }

  @override
  String get nothingToMakeUp => 'Nothing left to make up';

  @override
  String get howManyADay => 'How many a day?';

  @override
  String get howManyAreLeft => 'How many are left?';

  @override
  String expectedOn(String date) {
    return 'Expected $date';
  }

  @override
  String dayPreview(int day) {
    return 'Day $day preview';
  }

  @override
  String dayOfRamadan(int day) {
    return 'Day $day of Ramadan';
  }

  @override
  String iftarAt(String time) {
    return 'Iftar at $time';
  }

  @override
  String nOfTotal(int count, int total) {
    return '$count of $total';
  }

  @override
  String beginRamadanOn(String date) {
    return 'Begin on $date';
  }

  @override
  String get ramadanAdds =>
      'These three are added to your day when you begin. You can leave any out.';

  @override
  String ramadanBegins(String date) {
    return 'Ramadan is set to begin on $date';
  }

  @override
  String ramadanExpectedNote(String date) {
    return 'Ramadan is expected on $date. Tap to confirm when it begins.';
  }

  @override
  String get itHasNotBegun => 'It has not begun yet';

  @override
  String get lengthOfRamadan => 'Length of the month';

  @override
  String pagesToday(int count) {
    return '$count pages today';
  }

  @override
  String savedFor(String date) {
    return 'Saved for $date';
  }

  @override
  String get onTheDay => 'On the day';

  @override
  String dayBeforeAt(String time) {
    return 'One day before, $time';
  }

  @override
  String onTheDayAt(String time) {
    return 'On the day, $time';
  }

  @override
  String get editTask => 'Edit task or date';

  @override
  String get deleteTask => 'Remove it';

  @override
  String get everythingIsDoneLovely => 'Everything is done. Lovely.';

  @override
  String doneNamed(String name) {
    return '$name, done';
  }

  @override
  String get sevenDays => '7 days';

  @override
  String get thirtyDays => '30 days';

  @override
  String get ninetyDays => '90 days';

  @override
  String get oneYear => '1 year';

  @override
  String get vsLastWeek => 'vs last week';

  @override
  String vsPeriodBefore(int days) {
    return 'vs $days days before';
  }

  @override
  String get vsLastYear => 'vs last year';

  @override
  String percentDoneOn(String day, String percent) {
    return '$day: $percent done';
  }

  @override
  String slipsMostlyOn(String name, String weekday) {
    return '$name slips mostly on $weekday';
  }

  @override
  String missesOnThatDay(int misses, int all) {
    return '$misses of $all misses were on that day';
  }

  @override
  String isBetterBefore(String name, String time) {
    return '$name is better before $time';
  }

  @override
  String earlyAndLate(int early, int earlyAll, int late, int lateAll) {
    return '$early of $earlyAll early, $late of $lateAll late';
  }

  @override
  String isImproving(String name) {
    return '$name is improving';
  }

  @override
  String fromToADay(String before, String now) {
    return 'From $before to $now a day';
  }

  @override
  String fromToOfDays(String before, String now) {
    return 'From $before to $now of days';
  }

  @override
  String get nothingStandsOut => 'Nothing stands out in this time.';

  @override
  String get moreToSeeSoon => 'More to see soon';

  @override
  String get moreToSeeSoonWhy =>
      'After about 4 weeks of your own records, patterns show here.';

  @override
  String basedOnlyOnYourRecords(String from, String to) {
    return 'Based only on your own records, from $from to $to.';
  }

  @override
  String countActive(int count) {
    return '$count active';
  }

  @override
  String countReached(int count) {
    return '$count reached';
  }

  @override
  String countReachedNew(int count, int fresh) {
    return '$count reached, $fresh new';
  }

  @override
  String get compareTwoMonths => 'Compare two months';

  @override
  String get chooseAMonth => 'Choose a month';

  @override
  String percentAndFullDays(String percent, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count full days',
      one: '$count full day',
    );
    return '$percent done, $_temp0';
  }

  @override
  String get nothingPlannedThen => 'Nothing planned then';

  @override
  String daysLogged(int count) {
    return '$count days logged';
  }

  @override
  String prayersCount(int count) {
    return '$count prayers';
  }

  @override
  String hoursOf(int count, String name) {
    return '$count hours of $name';
  }

  @override
  String sentUpdates(int count) {
    return 'Sent $count daily updates';
  }

  @override
  String togetherForDays(String name, int count) {
    return '$name together for $count days';
  }

  @override
  String ofPrayers(int have, int count) {
    return '$have of $count prayers';
  }

  @override
  String ofUpdates(int have, int count) {
    return '$have of $count updates';
  }

  @override
  String get addsUpByItself => 'It adds up by itself from what you log';

  @override
  String get noMilestonesYet =>
      'Your first milestone comes with your first full day.';

  @override
  String nameOfTotal(String name, int done, int total) {
    return '$name, $done of $total';
  }

  @override
  String nameBefore(String name, String time) {
    return '$name before $time';
  }

  @override
  String reminderFor(String name) {
    return 'A reminder for $name';
  }

  @override
  String get goodYouCanSetItUp => 'Good. You can set it up now.';

  @override
  String get niceWeek => 'Nice. Have a calm week.';

  @override
  String get nothingThatWeek => 'Nothing was planned that week.';

  @override
  String get noNamesInThePicture => 'The picture shows only numbers, no names.';

  @override
  String get couldNotShare => 'The picture could not be shared.';

  @override
  String get nothingNew => 'Nothing new';

  @override
  String get nothingNewWhy =>
      'Your week and news from people you share with appear here.';

  @override
  String get newOnes => 'New';

  @override
  String minutesAgo(int count) {
    return '$count min';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '$count hour',
    );
    return '$_temp0';
  }

  @override
  String notificationsNew(int count) {
    return 'Notifications, $count new';
  }

  @override
  String iAm16OrOlder(int age) {
    return 'I am $age or older';
  }

  @override
  String get emailExample => 'you@example.com';

  @override
  String signedInBackedUp(String when) {
    return 'Signed in. Backed up $when.';
  }

  @override
  String get signedInNotBackedUp => 'Signed in. Not backed up yet.';

  @override
  String get signedInSyncOff => 'Signed in. Sync is off.';

  @override
  String get signInAgain => 'Sign in again to go on syncing';

  @override
  String lastSynced(String when) {
    return 'Last synced $when';
  }

  @override
  String get notSyncedYet => 'Not synced yet';

  @override
  String get syncIsOff => 'Off. Everything stays on this phone.';

  @override
  String get momentAgo => 'a moment ago';

  @override
  String longMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String longHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String longDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get changesWaiting => 'Changes wait to be sent';

  @override
  String changesRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes could not be sent',
      one: '1 change could not be sent',
    );
    return '$_temp0';
  }

  @override
  String get syncing => 'Syncing…';

  @override
  String get noConnectionTryLater =>
      'No connection now. It goes on by itself later.';

  @override
  String get signInNoConnection =>
      'There is no connection. Check the internet and try again.';

  @override
  String get signInWrong => 'This email and password do not match an account.';

  @override
  String get signInWeak => 'Choose a longer password that is harder to guess.';

  @override
  String get signInBadEmail => 'Check the email address.';

  @override
  String get signInTooMany => 'Too many tries. Wait a little and try again.';

  @override
  String get signInOther => 'That did not work. Try again later.';

  @override
  String get signInOtherOwner =>
      'This phone holds the routines of another account. Sign in with that one, or clear this phone first.';

  @override
  String get writeYourEmailFirst => 'Write your email first';

  @override
  String get yourRoutinesAreBack => 'Your routines are back';

  @override
  String get gettingYourRoutines => 'Getting your routines';

  @override
  String get unsentChanges =>
      'Some changes on this phone were not sent yet. They will be lost.';

  @override
  String get deletingAccount => 'Deleting. Keep the app open.';

  @override
  String get deleteWordHint => 'DELETE';

  @override
  String get chooseACity => 'Not chosen';

  @override
  String sayYourAgeFirst(int age) {
    return 'First tick that you are $age or older.';
  }

  @override
  String get usageCounter => 'Cloud use per day';

  @override
  String usageOfDay(int reads, int writes) {
    return '$reads of 50 reads, $writes of 16 writes';
  }

  @override
  String placeAndTime(String place, String time) {
    return '$place, $time';
  }

  @override
  String get nobodyHereYet => 'Nobody here yet';

  @override
  String get nobodyHereYetWhy =>
      'Make a plan for someone you love, or enter the code they sent you.';

  @override
  String get letSomeoneSeeMyDay => 'Let someone see my day';

  @override
  String get suggestedForYou => 'Suggested for you';

  @override
  String get nothingArrivedYet => 'Nothing has arrived yet';

  @override
  String updatedAgo(String ago) {
    return 'Updated $ago';
  }

  @override
  String timeForYou(String theirs, String yours) {
    return '$theirs, $yours for you';
  }

  @override
  String theyPausedSharing(String name) {
    return '$name has paused sharing for now.';
  }

  @override
  String youBoth(String routine) {
    return 'You both: $routine';
  }

  @override
  String daysTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days together',
      one: '$count day together',
    );
    return '$_temp0';
  }

  @override
  String yourTurn(String name) {
    return '$name is done for today. Your turn.';
  }

  @override
  String theirTurn(String name) {
    return 'You are done for today. $name can still do it.';
  }

  @override
  String get bothDoneToday => 'Both done for today.';

  @override
  String get noneDoneToday => 'Today is still open for both of you.';

  @override
  String get noUpdatesYet => 'No updates yet';

  @override
  String kindWordFor(String name) {
    return 'A kind word for $name';
  }

  @override
  String kindWordSent(String name) {
    return 'Sent. $name sees it when their phone connects.';
  }

  @override
  String nameAcceptsFirst(String name) {
    return '$name accepts it first';
  }

  @override
  String get tellMeWhenUpdateArrives => 'Tell me when an update arrives';

  @override
  String onlyNameCanDoThis(String name) {
    return 'Only $name can do this';
  }

  @override
  String nameCanInviteHelpers(String name) {
    return '$name can invite helpers from their own phone.';
  }

  @override
  String nameKeepsTheHistory(String name) {
    return '$name keeps the history';
  }

  @override
  String myTimeAt(String time) {
    return '$time my time';
  }

  @override
  String get eveningSummaryWhy =>
      'One reminder with how the day went, as far as this phone knows by then.';

  @override
  String helperChangeNote(String name) {
    return '$name will see that you changed it, and can change it back. It counts from their next day.';
  }

  @override
  String get takeOutOfThePlan => 'Take it out of the plan';

  @override
  String get takenOutOfThePlan => 'Taken out of the plan';

  @override
  String get planEnded => 'Ended';

  @override
  String get planIsGone => 'This plan has ended.';

  @override
  String inviteName(String name) {
    return 'Invite $name';
  }

  @override
  String worksOnceEndsIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Works once. Ends in $count days.',
      one: 'Works once. Ends in $count day.',
    );
    return '$_temp0';
  }

  @override
  String endsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ends in $count days',
      one: 'Ends in $count day',
    );
    return '$_temp0';
  }

  @override
  String get theInviteEnded => 'The last invite has ended';

  @override
  String get makeANewInvite => 'Make a new invite';

  @override
  String inviteWithCode(String link, String code) {
    return '$link\nCode: $code';
  }

  @override
  String get suggestedLabel => 'Suggested';

  @override
  String get whatShouldPeopleCallYou => 'What should people call you?';

  @override
  String get shareOffline =>
      'This needs the internet. Try again when you are connected.';

  @override
  String get shareNeedsSignIn => 'Sign in again first. Then try once more.';

  @override
  String get shareNeedsSync =>
      'Sharing needs sync. Turn it on in Data and backup.';

  @override
  String get shareUnknownCode =>
      'We do not know this code. Check it, or ask for a new one.';

  @override
  String get shareUsedCode =>
      'This invite was used or has ended. Ask for a new one.';

  @override
  String get shareOwnCode =>
      'This is your own invite. Send it to someone else.';

  @override
  String shareTooMany(int count) {
    return 'You have $count plans already. End one first.';
  }

  @override
  String get shareRefused => 'This did not work. Try again later.';

  @override
  String madeAPlanForYou(String name) {
    return '$name made a plan for you';
  }

  @override
  String wantsToShareWithYou(String name) {
    return '$name wants to share with you';
  }

  @override
  String nameWillSee(String name) {
    return '$name will see';
  }

  @override
  String nameWillNotSee(String name) {
    return '$name will not see';
  }

  @override
  String bothSeeEachOther(String name) {
    return '$name does the same routines, and you see each other.';
  }

  @override
  String addedNameCanSee(String name) {
    return 'Added to your day. $name can now see these routines.';
  }

  @override
  String joinedName(String name) {
    return 'Done. $name is now in People.';
  }

  @override
  String get theirUpdateIfSent => 'Their daily update, if they send it';

  @override
  String get accept => 'Accept';

  @override
  String nameDecides(String name) {
    return '$name decides';
  }

  @override
  String suggestionSent(String name) {
    return 'Sent. It starts when $name accepts.';
  }

  @override
  String nameSuggested(String name) {
    return '$name suggested';
  }

  @override
  String onlyYouAndName(String name) {
    return 'Only you and $name';
  }

  @override
  String get suggestionIsGone => 'This suggestion is not there any more.';

  @override
  String quoted(String words) {
    return '“$words”';
  }

  @override
  String get changeWhatTheySee => 'Change what they see';

  @override
  String get heldUntilYouShareAgain =>
      'Nothing new is sent. What you log meanwhile goes when you share again.';

  @override
  String get shareAgain => 'Share again';

  @override
  String get sharingIsOnAgain => 'Sharing is on again';

  @override
  String get theyLoseAccess => 'Access ends at once when online';

  @override
  String get nobodySeesMyDay => 'Nobody can see your day.';

  @override
  String get blockedPeople => 'Blocked people';

  @override
  String get unblock => 'Unblock';

  @override
  String get unblocked => 'Unblocked. Sharing does not start again by itself.';

  @override
  String get whoIsItAbout => 'Who is it about?';

  @override
  String get nobodyToReport => 'You do not share with anyone now.';

  @override
  String get whatShouldTheySee => 'What should they see?';

  @override
  String get dailyUpdateWhenYouSend => 'Your daily update, when you send it';

  @override
  String get alsoTheseRoutines => 'Also these routines';

  @override
  String get sharedFromTodayOn =>
      'They see a routine from today on. The days before stay yours.';

  @override
  String sharedWith(String name) {
    return 'Shared with $name';
  }

  @override
  String countPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '$count person',
    );
    return '$_temp0';
  }

  @override
  String get nobody => 'Nobody';

  @override
  String changedByName(String name) {
    return 'Changed by $name';
  }

  @override
  String get changeItBack => 'Change it back';

  @override
  String get keepTheChange => 'Keep the change';

  @override
  String get changedBack => 'Changed back';

  @override
  String onlyWhatNamesSee(String name) {
    return 'This is exactly what $name will see';
  }

  @override
  String sendToName(String name) {
    return 'Send to $name';
  }

  @override
  String get updateSent => 'Sent. It arrives when their phone connects.';

  @override
  String sentToName(String name) {
    return 'Sent to $name';
  }

  @override
  String seenByName(String name) {
    return 'Seen by $name';
  }

  @override
  String dayOfName(String name) {
    return '$name\'s day';
  }

  @override
  String theySeeYourStamp(String name) {
    return '$name sees your stamp the next time their phone connects.';
  }

  @override
  String get youCanCorrectFor24Hours =>
      'You can correct or take back an update for 24 hours.';

  @override
  String get the24HoursAreOver =>
      'An update can be corrected for 24 hours. You can still take it back.';

  @override
  String get goesWhenOnline => 'It goes out when this phone is online';

  @override
  String sentByItselfAt(String time) {
    return 'Sent by itself, $time';
  }

  @override
  String replyLine(String name, String words) {
    return '$name: $words';
  }

  @override
  String atTimeFromThisPhone(String time) {
    return 'At $time, from this phone';
  }

  @override
  String get nobodyGetsUpdatesYet => 'Nobody can get your updates yet.';

  @override
  String get nothingToSendYet => 'There is nothing to send yet.';

  @override
  String get chooseWhoGetsIt => 'Choose who gets it.';

  @override
  String get updateGoesLater =>
      'The update follows 30 minutes after the reminder.';

  @override
  String get updateIsGone => 'This update was taken back.';

  @override
  String sentTheirDay(String name) {
    return '$name sent their day';
  }

  @override
  String get withANote => 'with a note';

  @override
  String nameReplied(String name) {
    return '$name replied to your update';
  }

  @override
  String suggestedARoutine(String name) {
    return '$name suggested a routine';
  }

  @override
  String nameChangedRoutine(String name, String routine) {
    return '$name changed “$routine”';
  }

  @override
  String get seeOrChangeBack => 'See it, or change it back';

  @override
  String nameAccepted(String name) {
    return '$name accepted';
  }

  @override
  String get youAreConnected => 'You are connected now';

  @override
  String kindWordFrom(String name) {
    return 'A kind word from $name';
  }

  @override
  String get seeTheUpdateYouSent => 'See the update you sent';

  @override
  String updateGoesAt(String name, String time) {
    return 'Your update goes to $name at $time';
  }

  @override
  String ofDoneAddAStamp(int done, int total) {
    return '$done of $total done. Tap to add a stamp.';
  }

  @override
  String summaryAsOf(String time) {
    return 'As of $time';
  }

  @override
  String nameToday(String name) {
    return '$name today';
  }

  @override
  String get together => 'Together';

  @override
  String get prayerStamp => 'Prayer';

  @override
  String nToConfirm(String count) {
    return '$count to confirm';
  }

  @override
  String nWaiting(String count) {
    return '$count waiting';
  }

  @override
  String get nothingToConfirm => 'Nothing to confirm right now';

  @override
  String markedByAt(String name, String time) {
    return 'Marked by $name at $time';
  }

  @override
  String nameAndDay(String name, String day) {
    return '$name, $day';
  }

  @override
  String greatJob(String name) {
    return 'Great job, $name!';
  }

  @override
  String get keepHolding => 'Keep holding the button';

  @override
  String get showYouAreAGrownUp => 'Use this phone\'s lock to leave child mode';

  @override
  String get leavingChildMode =>
      'To leave child mode, hold the button at the bottom. Then this phone asks for its lock, if it has one.';

  @override
  String get childIsGone => 'This profile is not on this phone any more.';

  @override
  String addRoutineForName(String name) {
    return 'Add a routine for $name';
  }

  @override
  String get removesChildHere =>
      'Deletes the steps and their history. This cannot be undone.';

  @override
  String get removesChildShared =>
      'Takes the profile off your phone. The other parent keeps it.';

  @override
  String get otherParentWhy =>
      'The name, the steps and what was done go online, so both phones can show them.';

  @override
  String parentOfName(String name, String child) {
    return '$name asks you to help with $child';
  }

  @override
  String nameNeedsConfirm(String name) {
    return '$name finished some steps';
  }

  @override
  String get unlockDaytwine => 'Unlock Daytwine';

  @override
  String get unlock => 'Unlock';

  @override
  String get daytwineIsLocked => 'Daytwine is locked';

  @override
  String get setAScreenLockFirst => 'Set a screen lock on this phone first';

  @override
  String get widgetWhat => 'Your day and the next three routines';

  @override
  String get widgetByHand =>
      'Hold an empty place on your home screen, then choose Widgets and Daytwine.';
}
