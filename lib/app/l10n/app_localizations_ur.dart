// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppTextUr extends AppText {
  AppTextUr([String locale = 'ur']) : super(locale);

  @override
  String get fajr => 'فجر';

  @override
  String done(String name) {
    return '$name، مکمل';
  }

  @override
  String get morningRoutine => 'صبح کا معمول';

  @override
  String get dhuhr => 'ظہر';

  @override
  String get water => 'پانی';

  @override
  String markAsDone(String name) {
    return '$name، مکمل کا نشان لگائیں';
  }

  @override
  String ofGlasses(int count, int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$target میں سے $count گلاس',
    );
    return '$_temp0';
  }

  @override
  String get meals => 'کھانا';

  @override
  String ofMeals(String count, String target) {
    return '$target میں سے $count کھانے';
  }

  @override
  String get asr => 'عصر';

  @override
  String get study => 'پڑھائی';

  @override
  String get start => 'شروع';

  @override
  String get sun => 'اتوار';

  @override
  String get mon => 'پیر';

  @override
  String get tue => 'منگل';

  @override
  String get wed => 'بدھ';

  @override
  String get thu => 'جمعرات';

  @override
  String get fri => 'جمعہ';

  @override
  String get sat => 'ہفتہ';

  @override
  String get friday => 'جمعہ';

  @override
  String get january => 'جنوری';

  @override
  String get saturday => 'ہفتہ';

  @override
  String get sunday => 'اتوار';

  @override
  String get monday => 'پیر';

  @override
  String get tuesday => 'منگل';

  @override
  String get wednesday => 'بدھ';

  @override
  String get thursday => 'جمعرات';

  @override
  String get jan => 'جنوری';

  @override
  String get feb => 'فروری';

  @override
  String get february => 'فروری';

  @override
  String get mar => 'مارچ';

  @override
  String get march => 'مارچ';

  @override
  String get apr => 'اپریل';

  @override
  String get april => 'اپریل';

  @override
  String get may => 'مئی';

  @override
  String get jun => 'جون';

  @override
  String get june => 'جون';

  @override
  String get jul => 'جولائی';

  @override
  String get july => 'جولائی';

  @override
  String get aug => 'اگست';

  @override
  String get august => 'اگست';

  @override
  String get sep => 'ستمبر';

  @override
  String get september => 'ستمبر';

  @override
  String get oct => 'اکتوبر';

  @override
  String get october => 'اکتوبر';

  @override
  String get nov => 'نومبر';

  @override
  String get november => 'نومبر';

  @override
  String get dec => 'دسمبر';

  @override
  String get december => 'دسمبر';

  @override
  String get done2 => 'مکمل';

  @override
  String get stillOpen => 'ابھی باقی';

  @override
  String get missed => 'رہ گیا';

  @override
  String get excused => 'عذر';

  @override
  String get illDoIt => 'مجھے یہ کرنا ہے';

  @override
  String get once => 'ایک بار';

  @override
  String get everyDay => 'ہر روز';

  @override
  String get noReminder => 'بغیر یاد دہانی';

  @override
  String get keepYourDayHelpSomeoneKeepTheirs =>
      'اپنا دن سنبھالیں۔ کسی اپنے کا دن سنبھالنے میں مدد کریں۔';

  @override
  String get dawn => 'سحر';

  @override
  String get notifications => 'اطلاعات';

  @override
  String get aSimpleDailyListForPrayersMeals =>
      'نماز، کھانے، پڑھائی اور روز دہرائے جانے والے ہر کام کی سادہ فہرست۔ انٹرنیٹ کے بغیر بھی چلتی ہے۔';

  @override
  String get language => 'زبان';

  @override
  String get english => 'انگریزی';

  @override
  String get iHaveAnInvite => 'میرے پاس دعوت ہے';

  @override
  String get restoreABackup => 'بیک اپ واپس لائیں';

  @override
  String get back => 'واپس';

  @override
  String get addARoutine => 'نیا معمول شامل کریں';

  @override
  String get today => 'آج';

  @override
  String get calendar => 'کیلنڈر';

  @override
  String get people => 'لوگ';

  @override
  String get settings => 'ترتیبات';

  @override
  String get close => 'بند کریں';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String get moreLanguagesWillComeLaterTellUs =>
      'مزید زبانیں بعد میں آئیں گی۔ ہمیں بتائیں آپ کو کون سی چاہیے۔';

  @override
  String get datesAndTime => 'تاریخ اور وقت';

  @override
  String get timeZone => 'ٹائم زون';

  @override
  String get weekStartsOn => 'ہفتے کا پہلا دن';

  @override
  String get timeFormat => 'وقت کا انداز';

  @override
  String get myDayEndsAt => 'میرا دن ختم ہوتا ہے';

  @override
  String get forPeopleWhoSleepLate => 'دیر سے سونے والوں کے لیے';

  @override
  String get midnight => 'آدھی رات';

  @override
  String get whenYouTravelYourRoutinesFollowYour =>
      'سفر میں آپ کے معمولات نئے مقامی وقت پر چلتے ہیں۔ پچھلے دن ویسے ہی رہتے ہیں۔';

  @override
  String get languageAndRegion => 'زبان اور علاقہ';

  @override
  String get everydayCare => 'روزمرہ کی دیکھ بھال';

  @override
  String get brushBathWaterMeals => 'دانت، غسل، پانی، کھانا';

  @override
  String get moveAndRest => 'حرکت اور آرام';

  @override
  String get walkExerciseStretchSleep => 'چہل قدمی، ورزش، اسٹریچ، نیند';

  @override
  String get focusTimeRevisionReading => 'یکسوئی، دہرائی، مطالعہ';

  @override
  String get muslimPrayer => 'مسلم نماز';

  @override
  String get fivePrayersQuranFasting => 'پانچ نمازیں، قرآن، روزے';

  @override
  String get prayerAndReflection => 'عبادت اور غور و فکر';

  @override
  String get yourOwnFaithOrQuietTime => 'آپ کا اپنا عقیدہ یا خاموش وقت';

  @override
  String get forAChild => 'بچے کے لیے';

  @override
  String get pictureStepsOnYourPhone => 'آپ کے فون پر تصویری قدم';

  @override
  String get forAParent => 'والدین کے لیے';

  @override
  String get walkWaterMedicineACall => 'چہل قدمی، پانی، دوا، فون';

  @override
  String get continueLabel => 'آگے بڑھیں';

  @override
  String get whatDoYouWantToKeepUp => 'آپ کیا باقاعدگی سے کرنا چاہتے ہیں؟';

  @override
  String get pickOneOrTwoYouCanAdd =>
      'ایک یا دو چنیں۔ بعد میں اور شامل کر سکتے ہیں۔';

  @override
  String get inviteCode => 'دعوت کا کوڈ';

  @override
  String get orPointYourPhoneCameraAtThe => 'یا فون کا کیمرا QR کوڈ پر کریں۔';

  @override
  String get youWillSeeEverythingBeforeYouAccept =>
      'قبول کرنے سے پہلے آپ سب کچھ دیکھ لیں گے۔';

  @override
  String get signInAndRestore => 'سائن اِن کر کے واپس لائیں';

  @override
  String get getYourSyncedRoutinesBack => 'اپنے محفوظ معمولات واپس پائیں';

  @override
  String get openABackupFile => 'بیک اپ فائل کھولیں';

  @override
  String get savedEarlierFromSettings => 'جو پہلے ترتیبات سے محفوظ کی تھی';

  @override
  String get aBackupFileNeedsThePasswordYou =>
      'بیک اپ فائل کے لیے وہی پاس ورڈ چاہیے جو محفوظ کرتے وقت رکھا تھا۔';

  @override
  String get restore => 'واپس لائیں';

  @override
  String get continueWithGoogle => 'گوگل کے ساتھ جاری رکھیں';

  @override
  String get orUseYourEmail => 'یا اپنا ای میل استعمال کریں';

  @override
  String get email => 'ای میل';

  @override
  String get password => 'پاس ورڈ';

  @override
  String get youngerChildrenUseAProfileOnA =>
      'چھوٹے بچے والدین کے فون پر پروفائل استعمال کرتے ہیں';

  @override
  String get byContinuingYouAgreeToTheTerms =>
      'آگے بڑھنے سے آپ شرائط اور رازداری کی پالیسی سے اتفاق کرتے ہیں۔';

  @override
  String get createAccount => 'اکاؤنٹ بنائیں';

  @override
  String get iForgotMyPassword => 'پاس ورڈ بھول گئے';

  @override
  String get signIn => 'سائن اِن';

  @override
  String get neededOnlyForBackupAndSharing =>
      'صرف بیک اپ اور شیئر کرنے کے لیے ضروری';

  @override
  String get chooseABackupFileOnYourPhone => 'اپنے فون سے بیک اپ فائل چنیں';

  @override
  String get city => 'شہر';

  @override
  String get useMyApproximateLocation => 'میرا تقریبی مقام استعمال کریں';

  @override
  String get calculationMethod => 'حساب کا طریقہ';

  @override
  String get ummAlQura => 'ام القریٰ';

  @override
  String get karachi => 'کراچی';

  @override
  String get muslimWorldLeague => 'مسلم ورلڈ لیگ';

  @override
  String get egypt => 'مصر';

  @override
  String get standard => 'معیاری';

  @override
  String get hanafi => 'حنفی';

  @override
  String get maghrib => 'مغرب';

  @override
  String get isha => 'عشاء';

  @override
  String get compareWithYourMosqueYouCanAdjust =>
      'اپنی مسجد کے وقت سے ملائیں۔ ہر وقت میں چند منٹ کا فرق کر سکتے ہیں۔';

  @override
  String get theseLookRight => 'یہ درست ہیں';

  @override
  String get prayerTimes => 'نماز کے اوقات';

  @override
  String get calculatedOnYourPhone => 'آپ کے فون پر حساب کیے گئے';

  @override
  String get daytwineNow => 'Daytwine، ابھی';

  @override
  String get asrHasStarted => 'عصر کا وقت شروع ہو گیا';

  @override
  String get later => 'بعد میں';

  @override
  String get remindersComeFromYourOwnPhoneEven =>
      'یاد دہانیاں آپ کے اپنے فون سے آتی ہیں، انٹرنیٹ کے بغیر بھی۔ آپ چنتے ہیں کس معمول کے لیے۔';

  @override
  String get eveningFinishYourDay => 'شام: اپنا دن مکمل کریں';

  @override
  String get allowReminders => 'یاد دہانیوں کی اجازت دیں';

  @override
  String get notNow => 'ابھی نہیں';

  @override
  String get wouldRemindersHelp => 'کیا یاد دہانی مددگار ہو گی؟';

  @override
  String ofDone(int done, int total) {
    return '$total میں سے $done مکمل';
  }

  @override
  String get day => 'دن';

  @override
  String get previewAnotherTimeOfDay => 'دن کا دوسرا وقت دیکھیں';

  @override
  String get tapToReadAndReply => 'پڑھنے اور جواب دینے کے لیے دبائیں';

  @override
  String get finishMyDay => 'میرا دن مکمل کریں';

  @override
  String get name => 'نام';

  @override
  String get thisIsTheNamePeopleYouShare =>
      'جن سے آپ شیئر کرتے ہیں وہ یہ نام دیکھیں گے۔';

  @override
  String get signedInWithGoogle => 'گوگل سے سائن اِن';

  @override
  String get homeCity => 'گھر کا شہر';

  @override
  String get followsThisPhone => 'اس فون کے مطابق';

  @override
  String get signOut => 'سائن آؤٹ';

  @override
  String get yourDataStaysOnThisPhone => 'آپ کا ڈیٹا اسی فون پر رہتا ہے';

  @override
  String get deleteAccount => 'اکاؤنٹ حذف کریں';

  @override
  String get removesYourAccountAndSyncedData =>
      'آپ کا اکاؤنٹ اور محفوظ ڈیٹا ہٹا دیتا ہے';

  @override
  String get profile => 'پروفائل';

  @override
  String get weSentAResetLinkToYour => 'ہم نے آپ کے ای میل پر لنک بھیج دیا';

  @override
  String get dusk => 'شام';

  @override
  String get newLabel => 'نیا';

  @override
  String get earlier => 'پہلے';

  @override
  String get yesterday => 'کل';

  @override
  String get yourWeekIsReady => 'آپ کا ہفتہ تیار ہے';

  @override
  String get seeHowItWent => 'دیکھیں کیسا رہا';

  @override
  String get finished => 'مکمل ہوا';

  @override
  String get youAreLookingAtAPastDay =>
      'آپ ایک پچھلا دن دیکھ رہے ہیں۔ درست کرنے کے لیے دائرہ دبائیں: مکمل، رہ گیا یا عذر۔';

  @override
  String get backToToday => 'آج پر واپس';

  @override
  String get markAsNotDone => 'نامکمل کریں';

  @override
  String get doneAtAnotherTime => 'کسی اور وقت کیا';

  @override
  String get chooseTheTime => 'وقت چنیں';

  @override
  String get excuseIt => 'عذر لکھیں';

  @override
  String get itWillNotCountAsMissed => 'یہ رہ جانے میں شمار نہیں ہو گا';

  @override
  String get detailsAndHistory => 'تفصیل اور تاریخ';

  @override
  String get edit => 'تبدیل کریں';

  @override
  String get brushTeeth => 'دانت صاف کرنا';

  @override
  String stepOf(Object v0, Object v1) {
    return 'قدم $v0 از $v1';
  }

  @override
  String get skipThisStep => 'یہ قدم چھوڑیں';

  @override
  String get doneNow => 'ابھی کر لیا';

  @override
  String get theTimerKeepsCountingIfYouLeave =>
      'ایپ بند کرنے پر بھی ٹائمر چلتا رہتا ہے۔';

  @override
  String get finishAndSave => 'ختم کر کے محفوظ کریں';

  @override
  String get walk => 'چہل قدمی';

  @override
  String get putAStampOnIt => 'اس پر مہر لگائیں';

  @override
  String get love => 'محبت';

  @override
  String get clap => 'تالی';

  @override
  String get prayer => 'نماز';

  @override
  String get smile => 'مسکراہٹ';

  @override
  String get strong => 'ہمت';

  @override
  String get rose => 'گلاب';

  @override
  String get oneShortLineOptional => 'ایک مختصر سطر (اختیاری)';

  @override
  String get soGladToHearIt => 'سن کر بہت خوشی ہوئی!';

  @override
  String get wellDone => 'بہت خوب';

  @override
  String get proudOfYou => 'آپ پر فخر ہے';

  @override
  String get restWell => 'آرام کریں';

  @override
  String get thinkingOfYou => 'آپ کی یاد آ رہی ہے';

  @override
  String get sendMyReply => 'جواب بھیجیں';

  @override
  String get report => 'رپورٹ';

  @override
  String get didItAlreadyTapDoneIfNot =>
      'پہلے ہی کر لیا؟ مکمل دبائیں۔ ورنہ وجہ لکھنا اختیاری ہے۔';

  @override
  String get addAFewWordsOptional => 'چند الفاظ لکھیں (اختیاری)';

  @override
  String get busy => 'مصروف';

  @override
  String get unwell => 'طبیعت خراب';

  @override
  String get travelling => 'سفر';

  @override
  String get forgot => 'یاد نہیں رہا';

  @override
  String get resting => 'آرام';

  @override
  String get other => 'کچھ اور';

  @override
  String get howWasToday => 'آج کا دن کیسا رہا؟';

  @override
  String get hardDay => 'مشکل دن';

  @override
  String get notGreat => 'زیادہ اچھا نہیں';

  @override
  String get okay => 'ٹھیک';

  @override
  String get good => 'اچھا';

  @override
  String get great => 'بہترین';

  @override
  String get aShortNote => 'مختصر نوٹ';

  @override
  String get oneLineAboutYourDay => 'اپنے دن کے بارے میں ایک سطر';

  @override
  String get sendTo => 'بھیجیں';

  @override
  String get whatTheyWillSee => 'وہ کیا دیکھیں گے';

  @override
  String get doneMissedReasonsMoodAndNote =>
      'مکمل، رہ گئے، وجوہات، موڈ اور نوٹ';

  @override
  String get sendByItselfEveryDay => 'ہر روز خود بھیجے';

  @override
  String get off => 'بند';

  @override
  String get previewAndSend => 'دیکھ کر بھیجیں';

  @override
  String get saveOnlyForMe => 'صرف میرے لیے محفوظ کریں';

  @override
  String get finishYourDay => 'اپنا دن مکمل کریں';

  @override
  String you(Object v0) {
    return 'آپ: $v0';
  }

  @override
  String get changeMyReply => 'میرا جواب بدلیں';

  @override
  String get backToPeople => 'لوگوں پر واپس';

  @override
  String get myDay => 'میرا دن';

  @override
  String get changeMyUpdate => 'میری اپ ڈیٹ بدلیں';

  @override
  String get takeItBack => 'واپس لے لیں';

  @override
  String get time => 'وقت';

  @override
  String get whoSeesIt => 'کون دیکھتا ہے';

  @override
  String get addToMyDay => 'میرے دن میں شامل کریں';

  @override
  String get changeItFirst => 'پہلے بدلیں';

  @override
  String get notForMe => 'میرے لیے نہیں';

  @override
  String get getDressed => 'کپڑے پہننا';

  @override
  String get confirmAll => 'سب کی تصدیق کریں';

  @override
  String get confirmSteps => 'قدموں کی تصدیق';

  @override
  String get dayByDay => 'روز بہ روز';

  @override
  String get mostSteady => 'سب سے باقاعدہ';

  @override
  String get worthALook => 'توجہ کے قابل';

  @override
  String get bestDay => 'بہترین دن';

  @override
  String get oneSmallThingForNextWeek => 'اگلے ہفتے کے لیے ایک چھوٹی بات';

  @override
  String get alarmForSundayFajr => 'اتوار کی فجر کا الارم';

  @override
  String get nothingIAmFine => 'کچھ نہیں، سب ٹھیک ہے';

  @override
  String get shareAsAPicture => 'تصویر کے طور پر شیئر کریں';

  @override
  String get yourWeek => 'آپ کا ہفتہ';

  @override
  String get guestsCameOver => 'مہمان آ گئے تھے';

  @override
  String get pause => 'وقفہ';

  @override
  String get all => 'سب';

  @override
  String get care => 'دیکھ بھال';

  @override
  String get family => 'خاندان';

  @override
  String get forASeason => 'کچھ عرصے کے لیے';

  @override
  String get ramadan => 'رمضان';

  @override
  String get fastingTaraweehQuran => 'روزہ، تراویح، قرآن';

  @override
  String get examWeeks => 'امتحان کے ہفتے';

  @override
  String get revisionBlocksSleepBreaks => 'دہرائی، نیند، وقفے';

  @override
  String get readyRoutines => 'تیار معمولات';

  @override
  String get addOneWithATap => 'ایک بار دبا کر شامل کریں';

  @override
  String get morningAndNight => 'صبح اور رات';

  @override
  String get bath => 'غسل';

  @override
  String get everyDay2 => 'ہر روز';

  @override
  String get drinkWater => 'پانی پینا';

  @override
  String get tidyUp => 'صفائی';

  @override
  String get youCanChangeEveryTargetAndTime =>
      'ہر ہدف اور وقت بعد میں بدلا جا سکتا ہے۔';

  @override
  String get stretch => 'اسٹریچ';

  @override
  String get everyNight => 'ہر رات';

  @override
  String get revision => 'دہرائی';

  @override
  String get read => 'مطالعہ';

  @override
  String get suhoorEnds => 'سحری ختم';

  @override
  String get iftar => 'افطار';

  @override
  String get fasts => 'روزے';

  @override
  String get todaysFast => 'آج کا روزہ';

  @override
  String get logAtSunset => 'غروب پر درج کریں';

  @override
  String get taraweeh => 'تراویح';

  @override
  String get afterIsha => 'عشاء کے بعد';

  @override
  String get quran => 'قرآن';

  @override
  String get pauseFastsAndPrayers => 'روزے اور نماز میں وقفہ';

  @override
  String get privateNeverShownToAnyone => 'ذاتی۔ کسی کو نہیں دکھایا جاتا۔';

  @override
  String get startDate => 'آغاز کی تاریخ';

  @override
  String get followYourLocalMoonSighting => 'اپنے علاقے کی رویتِ ہلال کے مطابق';

  @override
  String get addedToYourDay => 'آپ کے دن میں شامل ہو گیا';

  @override
  String get daysDone => 'دن مکمل';

  @override
  String get dayStreak => 'دن مسلسل';

  @override
  String get bestStreak => 'بہترین تسلسل';

  @override
  String get week => 'ہفتہ';

  @override
  String get month => 'مہینہ';

  @override
  String get year => 'سال';

  @override
  String get usualTime => 'عام وقت';

  @override
  String get goal => 'ہدف';

  @override
  String get travelIllnessOrABreak => 'سفر، بیماری یا وقفہ';

  @override
  String get shareWithSomeone => 'کسی سے شیئر کریں';

  @override
  String get theySeeOnlyThisRoutine => 'وہ صرف یہی معمول دیکھیں گے';

  @override
  String get archive => 'محفوظ خانے میں رکھیں';

  @override
  String get keepsAllHistory => 'پوری تاریخ برقرار رہتی ہے';

  @override
  String get toCome => 'آنے والا';

  @override
  String get goalsAddUpByThemselvesFromWhat =>
      'اہداف آپ کے اندراجات سے خود جمع ہوتے ہیں۔';

  @override
  String get newGoal => 'نیا ہدف';

  @override
  String get goals => 'اہداف';

  @override
  String get pausedDaysAreNeutralTheyNeverCount =>
      'وقفے کے دن رہ جانے میں شمار نہیں ہوتے۔';

  @override
  String get travel => 'سفر';

  @override
  String get illness => 'بیماری';

  @override
  String get aBreak => 'وقفہ';

  @override
  String get untilIReturn => 'جب تک واپس نہ آؤں';

  @override
  String get someoneWithAPhone => 'جس کے پاس فون ہے';

  @override
  String get theyAcceptYourInviteAndStayIn =>
      'وہ آپ کی دعوت قبول کرتے ہیں اور اختیار انہی کے پاس رہتا ہے';

  @override
  String get aChildOnThisPhone => 'اس فون پر بچہ';

  @override
  String get noAccountNeeded => 'اکاؤنٹ کی ضرورت نہیں';

  @override
  String get theirName => 'ان کا نام';

  @override
  String get theyAreMy => 'میرا رشتہ';

  @override
  String get parent => 'والد یا والدہ';

  @override
  String get partner => 'شریکِ حیات';

  @override
  String get brotherOrSister => 'بھائی یا بہن';

  @override
  String get friend => 'دوست';

  @override
  String get relative => 'رشتہ دار';

  @override
  String get whoDoesTheRoutines => 'معمولات کون کرے گا؟';

  @override
  String get forThem => 'ان کے لیے';

  @override
  String get bothOfUs => 'ہم دونوں';

  @override
  String get theyDoTheRoutinesYouSeeHow =>
      'معمولات وہ کریں گے۔ آپ دیکھیں گے کیسا چل رہا ہے۔';

  @override
  String get next => 'آگے';

  @override
  String get whoIsItFor => 'یہ کس کے لیے ہے؟';

  @override
  String get archivedYourHistoryIsKept =>
      'محفوظ ہو گیا۔ آپ کی تاریخ برقرار ہے۔';

  @override
  String get howDoYouTrackIt => 'آپ اسے کیسے ناپیں گے؟';

  @override
  String get tick => 'نشان';

  @override
  String get count => 'گنتی';

  @override
  String get timer => 'ٹائمر';

  @override
  String get clockTime => 'گھڑی کا وقت';

  @override
  String get steps => 'قدم';

  @override
  String get doneOrNotDone => 'کیا یا نہیں کیا۔';

  @override
  String get colour => 'رنگ';

  @override
  String get more => 'مزید';

  @override
  String get startAndEndDates => 'آغاز اور اختتام';

  @override
  String get startsTodayNoEnd => 'آج سے، کوئی اختتام نہیں';

  @override
  String get followsMeWhenITravel => 'سفر میں میرے ساتھ بدلے';

  @override
  String get quickAmounts => 'فوری مقدار';

  @override
  String get changesStartTodayPastDaysKeepTheir =>
      'تبدیلی آج سے لاگو ہو گی۔ پچھلے دنوں کا ہدف وہی رہے گا۔';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get editRoutine => 'معمول بدلیں';

  @override
  String get aShortListDoneInOrder => 'ترتیب سے کرنے والی مختصر فہرست۔';

  @override
  String get aQuickAnswerLikeHowYouFeel =>
      'فوری جواب، جیسے آپ کیسا محسوس کر رہے ہیں۔';

  @override
  String get onWeekdays => 'ہفتے کے کام کے دنوں میں';

  @override
  String get chooseADate => 'تاریخ چنیں';

  @override
  String get followMeWhenITravel => 'سفر میں میرے ساتھ بدلے';

  @override
  String get goodForCallsHome => 'گھر فون کرنے کے لیے اچھا';

  @override
  String get saved => 'محفوظ ہو گیا';

  @override
  String get whatIsIt => 'یہ کیا ہے؟';

  @override
  String get paySchoolFees => 'اسکول کی فیس';

  @override
  String get oneTime => 'ایک بار';

  @override
  String get everyYear => 'ہر سال';

  @override
  String get date => 'تاریخ';

  @override
  String get anyTime => 'کسی بھی وقت';

  @override
  String get noneYet => 'ابھی کوئی نہیں';

  @override
  String get reminder => 'یاد دہانی';

  @override
  String get oneDayBefore => 'ایک دن پہلے';

  @override
  String get taskOrDate => 'کام یا تاریخ';

  @override
  String get youPressSendYourself => 'آپ خود بھیجیں دبائیں گے';

  @override
  String get showMeFirst => 'پہلے مجھے دکھائیں';

  @override
  String get aReminderLetsYouCheckItBefore =>
      'جانے سے پہلے دیکھنے کی یاد دہانی';

  @override
  String get include => 'شامل کریں';

  @override
  String get whatIFinished => 'جو مکمل کیا';

  @override
  String get whatIMissed => 'جو رہ گیا';

  @override
  String get myReasons => 'میری وجوہات';

  @override
  String get moodAndNote => 'موڈ اور نوٹ';

  @override
  String get prayers => 'نمازیں';

  @override
  String get offUnlessYouChooseIt => 'بند، جب تک آپ نہ چنیں';

  @override
  String get previewAnUpdate => 'اپ ڈیٹ کی جھلک';

  @override
  String get dailyUpdates => 'روزانہ اپ ڈیٹ';

  @override
  String get whatYouSendAboutYourDay => 'آپ اپنے دن کے بارے میں کیا بھیجتے ہیں';

  @override
  String get prayersAreNotIncludedYouCanChange =>
      'نمازیں شامل نہیں ہیں۔ روزانہ اپ ڈیٹ میں بدل سکتے ہیں۔';

  @override
  String get yourUpdate => 'آپ کی اپ ڈیٹ';

  @override
  String get yourDayIsSaved => 'آپ کا دن محفوظ ہو گیا';

  @override
  String get bedtime => 'سونے کے وقت';

  @override
  String get yourPhoneSendsItIfThePhone =>
      'آپ کا فون بھیجتا ہے۔ فون بند یا آف لائن ہو تو دوبارہ جڑنے پر جائے گی۔';

  @override
  String get opensYourPhonesShareMenu => 'آپ کے فون کا شیئر مینو کھلتا ہے';

  @override
  String get insights => 'جائزہ';

  @override
  String get tapASquareToChangeItDone =>
      'بدلنے کے لیے خانہ دبائیں: مکمل، رہ گیا یا عذر۔';

  @override
  String get missed2 => 'رہ گیا';

  @override
  String get done3 => 'مکمل';

  @override
  String get toCome2 => 'آنے والا';

  @override
  String get fillInSeveralDays => 'کئی دن ایک ساتھ بھریں';

  @override
  String get darkerDaysAreFullerDaysTapA =>
      'گہرا رنگ یعنی بھرپور دن۔ کھولنے کے لیے مہینہ دبائیں۔';

  @override
  String get vsLastMonth => 'پچھلے مہینے سے';

  @override
  String get fullDays => 'مکمل دن';

  @override
  String get whichDaysGoBest => 'کون سے دن بہتر جاتے ہیں؟';

  @override
  String get whatWeNoticed => 'ہم نے کیا دیکھا';

  @override
  String get fajrSlipsOnSundays => 'اتوار کو فجر رہ جاتی ہے';

  @override
  String get waterIsImproving => 'پانی بہتر ہو رہا ہے';

  @override
  String get milestones => 'سنگِ میل';

  @override
  String get weekRecap => 'ہفتے کا خلاصہ';

  @override
  String get makeUpPrayers => 'قضا نمازیں';

  @override
  String get pauseForTravelOrIllness => 'سفر یا بیماری کے لیے وقفہ';

  @override
  String get excused2 => 'عذر';

  @override
  String get thisWeek => 'یہ ہفتہ';

  @override
  String get lastWeek => 'پچھلا ہفتہ';

  @override
  String get theseEntriesAreMarkedAddedLaterWith =>
      'یہ اندراجات آج کے وقت کے ساتھ \"بعد میں شامل\" لکھے جائیں گے۔';

  @override
  String get tapSquaresToChangeThem => 'بدلنے کے لیے خانے دبائیں';

  @override
  String get stillToCome => 'ابھی آنا باقی';

  @override
  String done4(Object v0, Object v1) {
    return '$v0: $v1% مکمل';
  }

  @override
  String get firstFullDay => 'پہلا مکمل دن';

  @override
  String get backAgain => 'دوبارہ واپسی';

  @override
  String get returnedAfterAWeekAway => 'ایک ہفتے بعد واپس آئے';

  @override
  String get anyDayWithAtLeastOneRoutine =>
      'جس دن کم از کم ایک معمول ہو وہ شمار ہوتا ہے';

  @override
  String get theyStayYoursEvenAfterABreak => 'وقفے کے بعد بھی یہ آپ کے ہیں';

  @override
  String get iWantToReach => 'میرا ہدف';

  @override
  String get thisMonth => 'یہ مہینہ';

  @override
  String get thisYear => 'یہ سال';

  @override
  String get savedMarkedAsAddedLater => 'محفوظ۔ بعد میں شامل لکھا گیا۔';

  @override
  String left(Object v0) {
    return '$v0 باقی';
  }

  @override
  String get logOne => 'ایک درج کریں';

  @override
  String get oneADay => 'روز ایک';

  @override
  String get aPaceYouChoseChangeItAny =>
      'آپ کی اپنی چنی ہوئی رفتار۔ کبھی بھی بدلیں۔';

  @override
  String get setStartingNumbers => 'ابتدائی تعداد رکھیں';

  @override
  String get anEstimateIsFine => 'اندازہ بھی ٹھیک ہے';

  @override
  String get makingUpAPrayerNeverChangesThe =>
      'قضا ادا کرنے سے اصل دن کبھی نہیں بدلتا۔ مسائل کے لیے کسی قابلِ اعتماد عالم سے پوچھیں۔';

  @override
  String get atYourOwnPace => 'اپنی رفتار سے';

  @override
  String get moonSightingDiffersByPlaceCorrectThe =>
      'رویتِ ہلال ہر جگہ مختلف ہو سکتی ہے۔ ضرورت ہو تو تاریخ درست کریں۔';

  @override
  String get hijriDate => 'ہجری تاریخ';

  @override
  String get peopleIHelp => 'میری مدد پانے والے';

  @override
  String get justNow => 'ابھی ابھی';

  @override
  String get here => 'یہیں';

  @override
  String get peopleWhoCareForMe => 'جو میرا خیال رکھتے ہیں';

  @override
  String get getsMyDailyUpdate => 'میری روزانہ اپ ڈیٹ ملتی ہے';

  @override
  String get makeAPlanForSomeone => 'کسی کے لیے منصوبہ بنائیں';

  @override
  String get everyoneUnderTheirOwnSky => 'ہر کوئی اپنے آسمان تلے';

  @override
  String get enterACode => 'کوڈ درج کریں';

  @override
  String get you2 => 'آپ';

  @override
  String get updates => 'اپ ڈیٹس';

  @override
  String get breakfast => 'ناشتہ';

  @override
  String get medicine => 'دوا';

  @override
  String get dinner => 'رات کا کھانا';

  @override
  String get sendAKindWord => 'اچھا سا پیغام بھیجیں';

  @override
  String get suggestARoutine => 'معمول تجویز کریں';

  @override
  String get planSettings => 'منصوبے کی ترتیبات';

  @override
  String get today2 => 'آج';

  @override
  String get daysThisWeek => 'دن اس ہفتے';

  @override
  String get toConfirm => 'تصدیق باقی';

  @override
  String get startChildMode => 'بچوں کا موڈ شروع کریں';

  @override
  String get bigPicturesNothingElseToTap => 'بڑی تصویریں، اور کچھ نہیں کھلتا';

  @override
  String get editSteps => 'قدم بدلیں';

  @override
  String get morningBedtime => 'صبح، سونے کا وقت';

  @override
  String get addAnotherParent => 'دوسرے والدین کو شامل کریں';

  @override
  String get theyUseTheirOwnPhone => 'وہ اپنا فون استعمال کرتے ہیں';

  @override
  String get onThisPhone => 'اس فون پر';

  @override
  String get sees => 'کیا نظر آتا ہے';

  @override
  String get dailyUpdateOnly => 'صرف روزانہ اپ ڈیٹ';

  @override
  String get since => 'کب سے';

  @override
  String get pauseSharing => 'شیئر کرنا روکیں';

  @override
  String get nothingNewIsSent => 'کچھ نیا نہیں بھیجا جائے گا';

  @override
  String get safety => 'حفاظت';

  @override
  String get reportOrBlockSomeone => 'کسی کی رپورٹ کریں یا بلاک کریں';

  @override
  String get weNeverTellThem => 'ہم انہیں کبھی نہیں بتاتے';

  @override
  String get noOneCanBeAddedHereWithout =>
      'آپ کے بغیر یہاں کوئی شامل نہیں ہو سکتا۔';

  @override
  String get whoCanSeeMyDay => 'میرا دن کون دیکھ سکتا ہے';

  @override
  String get fromOthers => 'دوسروں سے';

  @override
  String get fromMe => 'میری طرف سے';

  @override
  String get oneUpdateADayAndOneReply =>
      'روز ایک اپ ڈیٹ اور ہر ایک کا ایک جواب۔ یہ چیٹ نہیں ہے۔';

  @override
  String get seeAllUpdates => 'سب اپ ڈیٹس دیکھیں';

  @override
  String get aGentleReminder => 'ہلکی سی یاد دہانی';

  @override
  String get routine => 'معمول';

  @override
  String get fruit => 'پھل';

  @override
  String get callAFriend => 'دوست کو فون';

  @override
  String get whyOptional => 'کیوں؟ (اختیاری)';

  @override
  String get itMayHelpYourKnee => 'شاید آپ کے گھٹنے کو آرام ملے';

  @override
  String get sendSuggestion => 'تجویز بھیجیں';

  @override
  String get routines => 'معمولات';

  @override
  String get suggestAnother => 'ایک اور تجویز کریں';

  @override
  String get myEveningSummary => 'میرا شام کا خلاصہ';

  @override
  String get inviteAnotherHelper => 'ایک اور مددگار بلائیں';

  @override
  String get leaveThisPlan => 'یہ منصوبہ چھوڑیں';

  @override
  String get accessEndsWhenBothPhonesAreOnline =>
      'دونوں فون آن لائن ہونے پر رسائی ختم ہوتی ہے۔ دوسرے کو وجہ نہیں دکھائی جاتی۔';

  @override
  String get yesEndIt => 'ہاں، ختم کریں';

  @override
  String get cancel => 'منسوخ';

  @override
  String get areYouSure => 'کیا آپ کو یقین ہے؟';

  @override
  String get nameOrNickname => 'نام یا عرفیت';

  @override
  String get pictureSteps => 'تصویری قدم';

  @override
  String get morning => 'صبح';

  @override
  String get wakeUpBrushDressBreakfast => 'جاگنا، دانت، کپڑے، ناشتہ';

  @override
  String get tidyBathTeethStory => 'صفائی، غسل، دانت، کہانی';

  @override
  String get afterSchool => 'اسکول کے بعد';

  @override
  String get snackHomeworkPlay => 'کھانا، ہوم ورک، کھیل';

  @override
  String get iConfirmFinishedSteps => 'مکمل قدموں کی تصدیق میں کروں گا';

  @override
  String get offMeansTheyCountAtOnce => 'بند ہو تو فوراً شمار ہوں گے';

  @override
  String get noAccountEmailOrBirthDateIs =>
      'اکاؤنٹ، ای میل یا تاریخِ پیدائش کی ضرورت نہیں۔';

  @override
  String get addAChild => 'بچہ شامل کریں';

  @override
  String get staysOnYourPhone => 'آپ کے فون پر ہی رہتا ہے';

  @override
  String get youBothDoThemAndSeeEach =>
      'آپ دونوں کرتے ہیں اور ایک دوسرے کو دیکھتے ہیں۔ یہ زیادہ برابری محسوس ہوتی ہے۔';

  @override
  String whatWouldHelp(Object v0) {
    return '$v0 کے لیے کیا مددگار ہو گا؟';
  }

  @override
  String get howAreYouToday => 'آج آپ کیسے ہیں؟';

  @override
  String get readTogether => 'ساتھ مطالعہ';

  @override
  String get callHome => 'گھر فون';

  @override
  String get writeMyOwn => 'اپنا لکھیں';

  @override
  String get startSmallThreeOrFourRoutinesAre =>
      'تھوڑے سے شروع کریں۔ تین یا چار معمولات قبول کرنا آسان ہے۔';

  @override
  String get waterThePlants => 'پودوں کو پانی';

  @override
  String get addToThePlan => 'منصوبے میں شامل کریں';

  @override
  String get writeYourOwn => 'اپنا لکھیں';

  @override
  String get timesAreInTheirLocalTime => 'اوقات ان کے مقامی وقت میں ہیں';

  @override
  String get youWillSee => 'آپ دیکھیں گے';

  @override
  String get whatIsDoneAndWhen => 'کیا مکمل ہوا، اور کب';

  @override
  String get reasonsTheyChooseToShare => 'جو وجوہات وہ بتانا چاہیں';

  @override
  String get theirDailyUpdate => 'ان کی روزانہ اپ ڈیٹ';

  @override
  String get youWillNeverSee => 'آپ کبھی نہیں دیکھیں گے';

  @override
  String get theirOtherRoutinesAndPrayers => 'ان کے دوسرے معمولات اور نمازیں';

  @override
  String get locationMessagesOrPhoneUse => 'مقام، پیغامات یا فون کا استعمال';

  @override
  String get makeTheInvite => 'دعوت بنائیں';

  @override
  String get timesAndSharing => 'اوقات اور شیئرنگ';

  @override
  String get inTheirLocalTime => 'ان کے مقامی وقت میں';

  @override
  String get noon => 'دوپہر';

  @override
  String get afternoon => 'سہ پہر';

  @override
  String get evening => 'شام';

  @override
  String invite(Object v0) {
    return '$v0 کو دعوت دیں';
  }

  @override
  String get inviteQrCode => 'دعوت کا QR کوڈ';

  @override
  String get addAShortMessage => 'مختصر پیغام شامل کریں';

  @override
  String get iMadeThisForYouTryIt =>
      'یہ میں نے آپ کے لیے بنایا ہے۔ میرے ساتھ آزمائیں؟';

  @override
  String get sendTheLink => 'لنک بھیجیں';

  @override
  String get copyTheLink => 'لنک کاپی کریں';

  @override
  String get linkCopied => 'لنک کاپی ہو گیا';

  @override
  String planFor(Object v0) {
    return '$v0 کا منصوبہ';
  }

  @override
  String get nothingIsTrackedUntilTheyAccept =>
      'ان کے قبول کرنے تک کچھ درج نہیں ہوتا۔';

  @override
  String get suggested => 'تجویز';

  @override
  String get showTheInviteAgain => 'دعوت دوبارہ دکھائیں';

  @override
  String get changeThePlan => 'منصوبہ بدلیں';

  @override
  String get beforeTheyAccept => 'ان کے قبول کرنے سے پہلے';

  @override
  String get cancelTheInvite => 'دعوت منسوخ کریں';

  @override
  String get theLinkStopsWorking => 'لنک کام کرنا بند کر دے گا';

  @override
  String get waitingForAnAnswer => 'جواب کا انتظار';

  @override
  String get inviteCancelled => 'دعوت منسوخ ہو گئی';

  @override
  String get chooseWhatYouWant => 'جو چاہیں چنیں';

  @override
  String get theseRoutinesAndTheirTimes => 'یہ معمولات اور ان کے اوقات';

  @override
  String get yourDailyUpdateIfYouSendIt => 'آپ کی روزانہ اپ ڈیٹ، اگر آپ بھیجیں';

  @override
  String get anythingElseInYourApp => 'آپ کی ایپ میں کچھ اور';

  @override
  String get yourLocationOrYourPhoneUse => 'آپ کا مقام یا فون کا استعمال';

  @override
  String get youCanPauseOrLeaveAtAny => 'آپ کبھی بھی روک یا چھوڑ سکتے ہیں۔';

  @override
  String get acceptThese => 'یہ قبول کریں';

  @override
  String get noThanks => 'نہیں، شکریہ';

  @override
  String get whatIsWrong => 'کیا مسئلہ ہے؟';

  @override
  String get unkindOrThreateningWords => 'برے یا دھمکی والے الفاظ';

  @override
  String get pressureToShareOrLogThings => 'شیئر یا درج کرنے کا دباؤ';

  @override
  String get iDoNotKnowThisPerson => 'یہ شخص میرے لیے اجنبی ہے';

  @override
  String get somethingElse => 'کچھ اور';

  @override
  String get tellUsMoreOptional => 'مزید بتائیں (اختیاری)';

  @override
  String get onlyOurSupportSeesThis => 'یہ صرف ہماری سپورٹ ٹیم دیکھتی ہے';

  @override
  String get ifYouAreInDangerContactLocal =>
      'اگر آپ خطرے میں ہیں تو مقامی ہنگامی سروس یا کسی قابلِ اعتماد شخص سے رابطہ کریں۔';

  @override
  String get blockAndReport => 'بلاک اور رپورٹ کریں';

  @override
  String get onlyBlock => 'صرف بلاک کریں';

  @override
  String get reportOrBlock => 'رپورٹ یا بلاک';

  @override
  String get updateRemoved => 'اپ ڈیٹ ہٹا دی گئی';

  @override
  String get sharingPaused => 'شیئرنگ رک گئی';

  @override
  String get blockedTheyCanNoLongerSeeYour =>
      'بلاک ہو گیا۔ اب وہ آپ کا دن نہیں دیکھ سکتے۔';

  @override
  String get holdForAGrownUp => 'بڑوں کے لیے دبائے رکھیں';

  @override
  String get confirmed => 'تصدیق ہو گئی';

  @override
  String get app => 'ایپ';

  @override
  String get appearance => 'ظاہری شکل';

  @override
  String get themeColourTextSize => 'تھیم، رنگ، تحریر کا سائز';

  @override
  String get light => 'روشن';

  @override
  String get languageDatesTimeZone => 'زبان، تاریخیں، ٹائم زون';

  @override
  String get reminders => 'یاد دہانیاں';

  @override
  String get soundQuietHoursCheck => 'آواز، خاموش اوقات، جانچ';

  @override
  String get prayerAndHijri => 'نماز اور ہجری';

  @override
  String get timesMethodRamadan => 'اوقات، طریقہ، رمضان';

  @override
  String get sharingAndPrivacy => 'شیئرنگ اور رازداری';

  @override
  String get sendYourDayByHandOrBy => 'اپنا دن بھیجیں، خود یا خودکار';

  @override
  String get privacyAndSecurity => 'رازداری اور حفاظت';

  @override
  String get appLockHiddenReminders => 'ایپ لاک، چھپی یاد دہانیاں';

  @override
  String get dataAndBackup => 'ڈیٹا اور بیک اپ';

  @override
  String get exportRestoreDelete => 'ایکسپورٹ، واپسی، حذف';

  @override
  String get helpAndLegal => 'مدد اور قانونی';

  @override
  String get helpAndSupport => 'مدد اور سپورٹ';

  @override
  String get questionsContactUs => 'سوالات، ہم سے رابطہ';

  @override
  String get aboutDaytwine => 'Daytwine کے بارے میں';

  @override
  String get versionWhatIsNew => 'ورژن، نیا کیا ہے';

  @override
  String get privacyPolicy => 'رازداری کی پالیسی';

  @override
  String get termsOfUse => 'استعمال کی شرائط';

  @override
  String get theme => 'تھیم';

  @override
  String get dark => 'گہرا';

  @override
  String get sameAsPhone => 'فون کے مطابق';

  @override
  String get petrol => 'پیٹرول';

  @override
  String get indigo => 'نیل';

  @override
  String get forest => 'جنگل';

  @override
  String get textSize => 'تحریر کا سائز';

  @override
  String get normal => 'عام';

  @override
  String get large => 'بڑا';

  @override
  String get lessMotion => 'کم حرکت';

  @override
  String get stopsMovingPictures => 'حرکت کرتی تصویریں روکتا ہے';

  @override
  String get preview => 'جھلک';

  @override
  String get reminderCheck => 'یاد دہانی کی جانچ';

  @override
  String get sound => 'آواز';

  @override
  String get vibration => 'تھرتھراہٹ';

  @override
  String get groupRemindersTogether => 'یاد دہانیاں اکٹھی کریں';

  @override
  String get quietHours => 'خاموش اوقات';

  @override
  String get quietAtNight => 'رات کو خاموش';

  @override
  String get whatTheyLookLike => 'یہ کیسی دکھتی ہیں';

  @override
  String get cityAndMethod => 'شہر اور طریقہ';

  @override
  String get adjustMinutes => 'منٹ درست کریں';

  @override
  String get noChanges => 'کوئی تبدیلی نہیں';

  @override
  String get showHijriDate => 'ہجری تاریخ دکھائیں';

  @override
  String get jumuahOnFridays => 'جمعہ کو نمازِ جمعہ';

  @override
  String get inPlaceOfDhuhr => 'ظہر کی جگہ';

  @override
  String get askAboutCongregation => 'جماعت کے بارے میں پوچھیں';

  @override
  String get aSmallExtraStep => 'ایک چھوٹا اضافی قدم';

  @override
  String get ramadanMode => 'رمضان موڈ';

  @override
  String get asksYouBeforeItStarts => 'شروع ہونے سے پہلے پوچھتا ہے';

  @override
  String get pausePrayersAndFasts => 'نماز اور روزے میں وقفہ';

  @override
  String get privateToYou => 'صرف آپ کے لیے';

  @override
  String get youCanTurnTheWholePrayerPart =>
      'نماز کا پورا حصہ تیار معمولات میں بند کیا جا سکتا ہے۔';

  @override
  String get appLock => 'ایپ لاک';

  @override
  String get fingerprintFaceOrPin => 'فنگر پرنٹ، چہرہ یا PIN';

  @override
  String get hideWordsInReminders => 'یاد دہانی میں الفاظ چھپائیں';

  @override
  String get showsOnlyYouHaveAReminder =>
      'صرف \"آپ کی ایک یاد دہانی ہے\" دکھاتا ہے';

  @override
  String get shareUsageStatistics => 'استعمال کے اعداد شیئر کریں';

  @override
  String get countsOnlyNeverNamesOrNotes => 'صرف گنتی۔ نام یا نوٹ کبھی نہیں۔';

  @override
  String get daytwineNeverAsksForYourLocationIn =>
      'Daytwine پس منظر میں مقام، رابطے، کیمرا یا پیغامات کبھی نہیں مانگتا۔';

  @override
  String get syncAndBackup => 'سنک اور بیک اپ';

  @override
  String get syncNow => 'ابھی سنک کریں';

  @override
  String get everythingIsUpToDate => 'سب کچھ تازہ ہے';

  @override
  String get yourCopy => 'آپ کی نقل';

  @override
  String get exportAsATable => 'جدول کے طور پر نکالیں';

  @override
  String get csvOpensInExcelOrSheets => 'CSV، ایکسل یا شیٹس میں کھلتی ہے';

  @override
  String get saveABackupFile => 'بیک اپ فائل محفوظ کریں';

  @override
  String get protectedWithAPassword => 'پاس ورڈ سے محفوظ';

  @override
  String get delete => 'حذف';

  @override
  String get clearThisPhone => 'یہ فون صاف کریں';

  @override
  String get syncedDataStaysInYourAccount => 'سنک شدہ ڈیٹا اکاؤنٹ میں رہتا ہے';

  @override
  String get commonQuestions => 'عام سوالات';

  @override
  String get whyDidAReminderComeLate => 'یاد دہانی دیر سے کیوں آئی؟';

  @override
  String get doesItWorkWithoutInternet => 'کیا یہ انٹرنیٹ کے بغیر چلتی ہے؟';

  @override
  String get canSomeoneSeeMyPrayers => 'کیا کوئی میری نمازیں دیکھ سکتا ہے؟';

  @override
  String get howDoIFixAPastDay => 'پچھلا دن کیسے درست کروں؟';

  @override
  String get whatHappensIfIChangePhones => 'فون بدلنے پر کیا ہو گا؟';

  @override
  String get contact => 'رابطہ';

  @override
  String get writeToUs => 'ہمیں لکھیں';

  @override
  String get weAnswerByEmail => 'ہم ای میل سے جواب دیتے ہیں';

  @override
  String get suggestAFeatureOrLanguage => 'خصوصیت یا زبان تجویز کریں';

  @override
  String get version => 'ورژن';

  @override
  String get whatIsNew => 'نیا کیا ہے';

  @override
  String get website => 'ویب سائٹ';

  @override
  String get rateTheApp => 'ایپ کو درجہ دیں';

  @override
  String get legal => 'قانونی';

  @override
  String get healthNotice => 'صحت کا نوٹس';

  @override
  String get openSourceLicences => 'اوپن سورس لائسنس';

  @override
  String get legalPagesAreShownInEnglishUntil =>
      'پیشہ ورانہ جانچ تک قانونی صفحات انگریزی میں دکھائے جاتے ہیں۔';

  @override
  String get on => 'چالو';

  @override
  String get signedOutYouCanKeepUsingThe =>
      'سائن آؤٹ ہو گیا۔ آپ ایپ استعمال کرتے رہ سکتے ہیں۔';

  @override
  String get thisCannotBeUndone => 'یہ واپس نہیں ہو سکتا';

  @override
  String get yourAccountAndProfile => 'آپ کا اکاؤنٹ اور پروفائل';

  @override
  String get deleted => 'حذف';

  @override
  String get yourRoutinesAndHistory => 'آپ کے معمولات اور تاریخ';

  @override
  String get updatesAndRepliesYouSent => 'آپ کی بھیجی اپ ڈیٹس اور جواب';

  @override
  String get peopleYouHelp => 'جن کی آپ مدد کرتے ہیں';

  @override
  String get theyKeepTheirOwnHistory => 'ان کی تاریخ ان کے پاس رہتی ہے';

  @override
  String get kept => 'برقرار';

  @override
  String get exportMyDataFirst => 'پہلے میرا ڈیٹا نکالیں';

  @override
  String get wantABreakInsteadYouCanPause =>
      'صرف وقفہ چاہیے؟ آپ سب کچھ روک سکتے ہیں یا سائن آؤٹ کر سکتے ہیں۔';

  @override
  String get keepMyAccount => 'میرا اکاؤنٹ رکھیں';

  @override
  String get notificationsAllowed => 'اطلاعات کی اجازت ہے';

  @override
  String get exactTimeAllowed => 'درست وقت کی اجازت ہے';

  @override
  String get batteryLimits => 'بیٹری کی پابندیاں';

  @override
  String get somePhonesStopRemindersToSaveBattery =>
      'کچھ فون بیٹری بچانے کے لیے یاد دہانیاں روک دیتے ہیں';

  @override
  String get onXiaomiOppoAndHuaweiPhonesAlso =>
      'Xiaomi، Oppo اور Huawei فون پر Daytwine کے لیے \"Autostart\" کی اجازت بھی دیں۔';

  @override
  String get sendATestReminder => 'آزمائشی یاد دہانی بھیجیں';

  @override
  String get upToDate => 'تازہ ہے';

  @override
  String get exportSavedToYourPhone => 'فائل آپ کے فون پر محفوظ ہو گئی';

  @override
  String get withoutThisPasswordNobodyCanOpenThe =>
      'اس پاس ورڈ کے بغیر کوئی فائل نہیں کھول سکتا۔ ہم اسے بدل نہیں سکتے۔';

  @override
  String get saveTheFile => 'فائل محفوظ کریں';

  @override
  String get saveABackup => 'بیک اپ محفوظ کریں';

  @override
  String get yourAccountAndSyncedDataStaySafe =>
      'آپ کا اکاؤنٹ اور سنک شدہ ڈیٹا محفوظ رہتا ہے۔ جو ابھی سنک نہیں ہوا وہ ضائع ہو جائے گا۔';

  @override
  String get clearThisPhone2 => 'یہ فون صاف کریں؟';

  @override
  String get typeDelete => 'DELETE لکھیں';

  @override
  String get youMayBeAskedToSignIn => 'ایک بار پھر سائن اِن کرنا پڑ سکتا ہے۔';

  @override
  String get deleteMyAccount => 'میرا اکاؤنٹ حذف کریں';

  @override
  String get confirmItIsYou => 'تصدیق کریں کہ یہ آپ ہیں';

  @override
  String get yourAccountIsDeleted => 'آپ کا اکاؤنٹ حذف ہو گیا';

  @override
  String get syncedDataIsRemovedFromOurServers =>
      'سنک شدہ ڈیٹا ہمارے سرور سے ہٹا دیا گیا۔ سسٹم بیک اپ کی نقلیں ختم ہونے میں زیادہ وقت لگ سکتا ہے۔ اس فون پر ایپ اب خالی ہے۔';

  @override
  String get startAgain => 'دوبارہ شروع کریں';

  @override
  String get somePhonesStopAppsToSaveBattery =>
      'کچھ فون بیٹری بچانے کے لیے ایپس روک دیتے ہیں۔ یاد دہانیاں کھولیں، پھر یاد دہانی کی جانچ، اور اپنے فون کے قدم دیکھیں۔';

  @override
  String get yesLoggingRemindersAndHistoryWorkOffline =>
      'جی ہاں۔ اندراج، یاد دہانیاں اور تاریخ آف لائن چلتی ہیں۔ دوسروں کی اپ ڈیٹس انٹرنیٹ آنے پر جاتی ہیں۔';

  @override
  String get noUnlessYouAddThemToA =>
      'نہیں، جب تک آپ انہیں منصوبے میں شامل نہ کریں یا روزانہ اپ ڈیٹ میں چالو نہ کریں۔';

  @override
  String get openCalendarChooseWeekAndTapThe =>
      'کیلنڈر کھولیں، ہفتہ چنیں، اور خانہ دبائیں۔';

  @override
  String get signInOnTheNewPhoneOr =>
      'نئے فون پر سائن اِن کریں، یا بیک اپ فائل واپس لائیں۔';

  @override
  String get problem => 'مسئلہ';

  @override
  String get question => 'سوال';

  @override
  String get idea => 'خیال';

  @override
  String get whatHappened => 'کیا ہوا؟';

  @override
  String get tellUsInAFewWords => 'چند الفاظ میں بتائیں';

  @override
  String get addPhoneDetails => 'فون کی تفصیل شامل کریں';

  @override
  String get phoneModelAndAppVersionOnly => 'صرف فون کا ماڈل اور ایپ کا ورژن';

  @override
  String get doNotSendPasswordsOrPrivateNotes =>
      'پاس ورڈ یا ذاتی نوٹ نہ بھیجیں۔';

  @override
  String get send => 'بھیجیں';

  @override
  String get opensYourEmailApp => 'آپ کی ای میل ایپ کھلتی ہے';

  @override
  String get sendYourDayAndGetAStamp => 'اپنا دن بھیجیں اور جواب میں مہر پائیں';

  @override
  String get plansForPeopleYouLove => 'اپنے پیاروں کے لیے منصوبے';

  @override
  String get theyAcceptTheyStayInControl => 'وہ قبول کرتے ہیں، اختیار انہی کا';

  @override
  String get worksOffline => 'آف لائن چلتی ہے';

  @override
  String get everythingImportantWithoutInternet =>
      'ہر اہم کام، انٹرنیٹ کے بغیر';

  @override
  String get opensInYourBrowser => 'آپ کے براؤزر میں کھلتا ہے';

  @override
  String get opensGooglePlay => 'Google Play کھلتا ہے';

  @override
  String get notAMedicalDevice => 'یہ طبی آلہ نہیں ہے';

  @override
  String get daytwineDoesNotDiagnoseTreatCureOr =>
      'Daytwine کسی بیماری کی تشخیص، علاج یا روک تھام نہیں کرتی۔ دوا کی یاد دہانی صرف یاد دہانی ہے۔ یہ خوراک یا دواؤں کے آپسی اثر کی جانچ نہیں کرتی۔';

  @override
  String get alwaysFollowYourDoctorOrPharmacistIn =>
      'ہمیشہ اپنے ڈاکٹر یا فارماسسٹ کی ہدایت پر عمل کریں۔ ہنگامی صورت میں مقامی ہنگامی سروس سے رابطہ کریں۔';

  @override
  String get readexProFont => 'Readex Pro فونٹ';

  @override
  String get silOpenFontLicense => 'SIL اوپن فونٹ لائسنس';

  @override
  String get cityList => 'شہروں کی فہرست';

  @override
  String get dailyUpdateArrives => 'روزانہ اپ ڈیٹ آتی ہے';

  @override
  String get open => 'کھولیں';

  @override
  String get beforeYourUpdateGoes => 'آپ کی اپ ڈیٹ جانے سے پہلے';

  @override
  String get tapToCheckItFirst => 'پہلے دیکھنے کے لیے دبائیں';

  @override
  String get check => 'دیکھیں';

  @override
  String get sendNow => 'ابھی بھیجیں';

  @override
  String get homeScreenWidget => 'ہوم اسکرین ویجٹ';

  @override
  String get walkAfterDinner => 'کھانے کے بعد چہل قدمی';

  @override
  String get sevenPacks => 'سات پیک';

  @override
  String get somethingWithADueDate => 'جس کی کوئی آخری تاریخ ہو';

  @override
  String get moreSettings => 'مزید ترتیبات';

  @override
  String get typeColourDates => 'قسم، رنگ، تاریخیں';

  @override
  String get planForSomeoneElse => 'کسی اور کے لیے منصوبہ';

  @override
  String get whatWouldYouLikeToKeepUp => 'آپ کیا باقاعدگی سے کرنا چاہیں گے؟';

  @override
  String get anyTimeToday => 'آج کسی بھی وقت';

  @override
  String get timeSaved => 'وقت محفوظ ہو گیا';

  @override
  String get aReasonIsOnlyForYouUnless =>
      'وجہ صرف آپ کے لیے ہے، جب تک آپ اسے روزانہ اپ ڈیٹ میں شامل نہ کریں۔';

  @override
  String get aFewWordsOptional => 'چند الفاظ (اختیاری)';

  @override
  String get whyNotToday => 'آج کیوں نہیں؟';

  @override
  String get excusedYourStreakIsSafe => 'عذر درج ہو گیا۔ آپ کا تسلسل محفوظ ہے۔';

  @override
  String get everyRoutineIsFinishedWouldYouLike =>
      'تمام معمولات مکمل ہیں۔ کیا آپ کسی کو بتانا چاہیں گے؟';

  @override
  String get allDoneToday => 'آج سب مکمل';

  @override
  String get pausedComeBackWhenYouAreReady =>
      'وقفہ ہو گیا۔ جب تیار ہوں واپس آئیں۔';

  @override
  String get goalSaved => 'ہدف محفوظ ہو گیا';

  @override
  String get addedToThePlan => 'منصوبے میں شامل ہو گیا';

  @override
  String get ended => 'ختم ہو گیا';

  @override
  String get backupSavedToYourPhone => 'بیک اپ آپ کے فون پر محفوظ ہو گیا';

  @override
  String get thisPhoneIsCleared => 'یہ فون صاف ہو گیا';

  @override
  String get min => 'منٹ';

  @override
  String ofDays(Object v0, Object v1) {
    return '$v1 میں سے $v0 دن';
  }

  @override
  String ofHours(String count, String target) {
    return '$target میں سے $count گھنٹے';
  }

  @override
  String ofPages(String count, String target) {
    return '$target میں سے $count صفحات';
  }

  @override
  String get aRingMarksADayWhenEverything =>
      'دائرہ اُس دن پر ہے جب سب کچھ مکمل ہوا۔';

  @override
  String done5(Object v0) {
    return '$v0 مکمل';
  }

  @override
  String get prayersAreIncludedBecauseYouChoseIt =>
      'نمازیں شامل ہیں، کیونکہ آپ نے یہ چنا ہے۔';

  @override
  String get aFreshStart => 'ایک نئی شروعات';

  @override
  String get addYourFirstRoutine => 'اپنا پہلا معمول شامل کریں';

  @override
  String get tapThePlusButton =>
      'جمع کا بٹن دبائیں، یا کسی تیار پیک سے شروع کریں۔';

  @override
  String get browseReadyRoutines => 'تیار معمولات دیکھیں';

  @override
  String get paused => 'وقفہ';

  @override
  String prayedAt(String time) {
    return '$time پر ادا کی';
  }

  @override
  String doneAtTime(String time) {
    return '$time پر مکمل';
  }

  @override
  String byTime(String time) {
    return '$time تک';
  }

  @override
  String countSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قدم',
    );
    return '$_temp0';
  }

  @override
  String ofSteps(String count, String target) {
    return '$target میں سے $count قدم';
  }

  @override
  String countMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منٹ',
    );
    return '$_temp0';
  }

  @override
  String ofMinutes(String count, String target) {
    return '$target میں سے $count منٹ';
  }

  @override
  String ofAmount(String count, String target) {
    return '$target میں سے $count';
  }

  @override
  String ofUnit(String count, String target, String unit) {
    return '$target میں سے $count $unit';
  }

  @override
  String timesAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ہفتے میں $count بار',
    );
    return '$_temp0';
  }

  @override
  String twoDetails(String first, String second) {
    return '$first، $second';
  }

  @override
  String addAmountTo(String amount, String name) {
    return '$name میں $amount شامل کریں';
  }

  @override
  String amountTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بار',
    );
    return '$_temp0';
  }

  @override
  String forMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منٹ',
    );
    return '$_temp0';
  }

  @override
  String amountWithUnit(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String untilTime(String time) {
    return '$time تک';
  }

  @override
  String get withRating => '1 سے 5 کے جواب کے ساتھ';

  @override
  String repeatTimesAWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ہفتے میں $count بار',
    );
    return '$_temp0';
  }

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ہر $count دن بعد',
      one: 'ہر روز',
    );
    return '$_temp0';
  }

  @override
  String repeatMonthly(int day) {
    return 'ہر مہینے کی $day تاریخ کو';
  }

  @override
  String repeatYearly(String date) {
    return 'ہر سال $date کو';
  }

  @override
  String repeatOnce(String date) {
    return 'صرف $date کو';
  }

  @override
  String repeatOnDays(String days) {
    return '$days کو';
  }

  @override
  String get anyTimeInSentence => 'کسی بھی وقت';

  @override
  String get inTheMorning => 'صبح کو';

  @override
  String get atNoon => 'دوپہر کو';

  @override
  String get inTheAfternoon => 'سہ پہر کو';

  @override
  String get inTheEvening => 'شام کو';

  @override
  String atTime(String time) {
    return '$time پر';
  }

  @override
  String get chosenDays => 'چنے ہوئے دن';

  @override
  String get timesAWeekChoice => 'ہفتے میں چند بار';

  @override
  String get everyFewDays => 'ہر چند دن بعد';

  @override
  String get onceAMonthChoice => 'مہینے میں ایک بار';

  @override
  String get onceAYear => 'سال میں ایک بار';

  @override
  String get justOnce => 'صرف ایک بار';

  @override
  String get timesWeek => 'ہفتے میں کتنی بار';

  @override
  String get daysBetween => 'کتنے دن بعد؟';

  @override
  String get dayOfTheMonth => 'مہینے کی تاریخ';

  @override
  String get shortMonthsUseTheirLastDay =>
      'چھوٹے مہینوں میں آخری دن شمار ہو گا۔';

  @override
  String get target => 'ہدف';

  @override
  String get minutesLabel => 'منٹ';

  @override
  String get unitLabel => 'اکائی';

  @override
  String get unitTimes => 'بار';

  @override
  String get unitGlasses => 'گلاس';

  @override
  String get unitMl => 'ملی لیٹر';

  @override
  String get unitPages => 'صفحات';

  @override
  String get unitMeals => 'کھانے';

  @override
  String get unitHours => 'گھنٹے';

  @override
  String get anotherUnit => 'کوئی اور اکائی';

  @override
  String get oneLess => 'کم';

  @override
  String get oneMore => 'زیادہ';

  @override
  String get addAStep => 'قدم شامل کریں';

  @override
  String stepNumber(int number) {
    return 'قدم $number';
  }

  @override
  String removeName(String name) {
    return '$name ہٹائیں';
  }

  @override
  String get endDate => 'اختتام کی تاریخ';

  @override
  String get noEndDate => 'کوئی اختتام نہیں';

  @override
  String startsOn(String date) {
    return 'آغاز $date';
  }

  @override
  String startedOn(String date) {
    return 'آغاز $date';
  }

  @override
  String endsOn(String date) {
    return 'اختتام $date';
  }

  @override
  String get noEndInDetail => 'کوئی اختتام نہیں';

  @override
  String get howYouTrackItStays =>
      'اس معمول کی تاریخ موجود ہے، اس لیے ناپنے کا طریقہ وہی رہے گا۔ دوسرے طریقے کے لیے نیا معمول شامل کریں۔';

  @override
  String get nothingPlanned => 'کچھ طے نہیں';

  @override
  String get newRoutine => 'نیا معمول';

  @override
  String quickAmountNumber(int number) {
    return 'بٹن $number';
  }

  @override
  String get skyBlue => 'آسمانی';

  @override
  String get leafGreen => 'سبز';

  @override
  String get goldColour => 'سنہرا';

  @override
  String get roseColour => 'گلابی';

  @override
  String get plumColour => 'جامنی';

  @override
  String get clayColour => 'مٹیالا';

  @override
  String get sleepBy11 => '11 بجے تک سونا';

  @override
  String get oneToFive => '1 سے 5';

  @override
  String get addAmountsUntil =>
      'ہدف تک مقدار جمع کریں، جیسے 8 گلاس یا 2,000 ملی لیٹر۔';

  @override
  String get countMinutesLike => 'منٹ گنیں، جیسے 30 منٹ پڑھائی۔';

  @override
  String get doItByATime => 'مقررہ وقت تک کریں، جیسے 11 PM تک بستر میں۔';

  @override
  String get listComma => '، ';

  @override
  String get addAtAnotherTime => 'کسی اور وقت کا شامل کریں';

  @override
  String get thatTimeHasNotComeYet => 'یہ وقت ابھی نہیں آیا۔';

  @override
  String get addedLater => 'بعد میں شامل';

  @override
  String get removeTheExcuse => 'عذر ہٹائیں';

  @override
  String takeAmountOff(String amount, String name) {
    return '$name سے $amount کم کریں';
  }

  @override
  String ofGoalMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منٹ میں سے',
    );
    return '$_temp0';
  }

  @override
  String shortMinutes(int count) {
    return '$count منٹ';
  }

  @override
  String timerBeganOn(String date) {
    return 'آغاز $date۔ منٹ اسی دن میں محفوظ ہوں گے۔';
  }

  @override
  String get clearTheTimer => 'ٹائمر صاف کریں';

  @override
  String get underAMinuteNothingSaved =>
      'ایک منٹ سے کم تھا، اس لیے کچھ محفوظ نہیں ہوا۔';

  @override
  String stepsSaved(int count, int total) {
    return '$total میں سے $count قدم محفوظ';
  }

  @override
  String get allStepsDone => 'سب مکمل!';

  @override
  String startNamed(String name) {
    return '$name شروع کریں';
  }

  @override
  String continueNamed(String name) {
    return '$name جاری رکھیں';
  }

  @override
  String answerNamed(String name) {
    return '$name کا جواب دیں';
  }

  @override
  String get timerRunning => 'ٹائمر چل رہا ہے';

  @override
  String get timerPaused => 'ٹائمر رکا ہوا ہے';

  @override
  String get earlierPeriod => 'پیچھے جائیں';

  @override
  String get laterPeriod => 'آگے جائیں';

  @override
  String get partlyDone => 'کچھ حصہ مکمل';

  @override
  String cellMeaning(String name, String day, String state) {
    return '$name، $day، $state';
  }

  @override
  String percentOf(String name, String percent) {
    return '$name $percent';
  }

  @override
  String fullDay(String day) {
    return '$day، سب مکمل';
  }

  @override
  String goalWithAmount(String name, String amount) {
    return '$amount $name';
  }

  @override
  String goalOnDays(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن $name',
    );
    return '$_temp0';
  }

  @override
  String goalDaysLeft(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن باقی',
    );
    return '$_temp0۔ روز تقریباً $amount۔';
  }

  @override
  String goalDaysToGo(int days, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن باقی',
    );
    return '$_temp0، $left بار اور۔';
  }

  @override
  String reachedOnDate(String date) {
    return '$date کو مکمل';
  }

  @override
  String endedOnDate(String date) {
    return '$date کو ختم ہوا';
  }

  @override
  String labelWithUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get unitDays => 'دن';

  @override
  String countHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count گھنٹے',
    );
    return '$_temp0';
  }

  @override
  String countDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن',
    );
    return '$_temp0';
  }

  @override
  String countWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ہفتے',
    );
    return '$_temp0';
  }

  @override
  String get oneWeek => '1 ہفتہ';

  @override
  String countMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مہینے',
    );
    return '$_temp0';
  }

  @override
  String hoursAndMinutes(String hours, String minutes) {
    return '$hours $minutes';
  }

  @override
  String get editGoal => 'ہدف بدلیں';

  @override
  String get deleteGoal => 'ہدف حذف کریں';

  @override
  String get goalDeleted => 'ہدف حذف ہو گیا';

  @override
  String get noGoalsYet => 'ابھی کوئی ہدف نہیں';

  @override
  String get setSomethingToReach => 'کوئی ہدف رکھیں';

  @override
  String statOfDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن میں سے',
    );
    return '$_temp0';
  }

  @override
  String statOfWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ہفتوں میں سے',
    );
    return '$_temp0';
  }

  @override
  String get weekStreak => 'ہفتے مسلسل';

  @override
  String missedMostlyOn(int count, int total, String weekday) {
    return 'پچھلی $total بار رہ جانے میں سے $count بار $weekday کا دن تھا۔ یاد دہانی مدد کر سکتی ہے۔';
  }

  @override
  String betweenTimes(String from, String to) {
    return '$from اور $to کے درمیان';
  }

  @override
  String pausedUntil(String date) {
    return '$date تک وقفہ';
  }

  @override
  String get pausedUntilYouReturn => 'واپسی تک وقفہ';

  @override
  String get endThePause => 'وقفہ ختم کریں';

  @override
  String get welcomeBackTodayCounts => 'خوش آمدید۔ آج پھر سے شمار ہو گا۔';

  @override
  String get undo => 'واپس لائیں';

  @override
  String twoDays(String from, String to) {
    return '$from سے $to';
  }

  @override
  String get addARoutineFirst =>
      'پہلے ایک معمول شامل کریں۔ ہدف اسی کے اندراجات گنتا ہے۔';

  @override
  String get allChecksPassed => 'تینوں جانچیں درست';

  @override
  String checksToFix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count چیز ٹھیک کریں',
    );
    return '$_temp0';
  }

  @override
  String get notAllowedYet => 'اجازت کے لیے دبائیں';

  @override
  String get mayComeLate => 'یاد دہانی کچھ منٹ دیر سے آ سکتی ہے';

  @override
  String get when3OrMoreComeAtOnce => 'جب 3 یا زیادہ ایک ساتھ آئیں';

  @override
  String get aTestReminderWillArrive => '10 سیکنڈ میں آزمائشی یاد دہانی آئے گی';

  @override
  String get thisIsATestReminder => 'یاد دہانی ایسی دکھتی ہے';

  @override
  String aReminderAt(String time) {
    return '$time پر یاد دہانی';
  }

  @override
  String get aReminderEachTime => 'ہر وقت پر یاد دہانی';

  @override
  String get noReminderChoice => 'یاد دہانی نہیں';

  @override
  String reminderAtTime(String time) {
    return '$time پر';
  }

  @override
  String get eachTime => 'ہر وقت پر';

  @override
  String get anotherTime => 'کوئی اور وقت';

  @override
  String get soundInQuietHours => 'خاموش اوقات میں بھی آواز';

  @override
  String remindersTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ابھی $count معمولات',
    );
    return '$_temp0';
  }

  @override
  String get youHaveAReminder => 'آپ کی ایک یاد دہانی ہے';

  @override
  String timeIsUp(String name) {
    return '$name: وقت پورا ہوا';
  }

  @override
  String get silentReminders => 'خاموش یاد دہانیاں';

  @override
  String get exactTimeQuestion => 'بالکل وقت پر یاد دلائیں؟';

  @override
  String get exactTimeReason =>
      'بیٹری بچانے کے لیے فون یاد دہانی کچھ منٹ روک سکتا ہے۔ اگلے صفحے پر آپ Daytwine کو وقت پر یاد دلانے کی اجازت دے سکتے ہیں۔';

  @override
  String get allowExactTime => 'بالکل وقت کی اجازت دیں';

  @override
  String get remindersAreOffInYourPhone =>
      'آپ کے فون میں یاد دہانیاں بند ہیں۔ اجازت دینے کے لیے دبائیں۔';

  @override
  String timeRange(String from, String to) {
    return '$from سے $to';
  }

  @override
  String quietFromTime(String time) {
    return '$time سے';
  }

  @override
  String quietToTime(String time) {
    return '$time تک';
  }

  @override
  String get soundsDuringQuietHoursOff =>
      'یاد دہانیاں آتی رہیں گی، مگر بغیر آواز۔';

  @override
  String get aReminderEveryTwoHours => 'ہر 2 گھنٹے بعد یاد دہانی';

  @override
  String get everyTwoHours => 'ہر 2 گھنٹے بعد';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageUrdu => 'اردو';

  @override
  String get exceptWhatYouHave => 'جو آپ کے پاس پہلے سے ہے اس پر نشان نہیں۔';

  @override
  String get waterEvery2Hours => 'پانی، ہر 2 گھنٹے';

  @override
  String get onlyOnThisPhone => 'سب کچھ اسی فون میں رہتا ہے';

  @override
  String get youUseItAsAGuest => 'آپ Daytwine بغیر اکاؤنٹ استعمال کر رہے ہیں';

  @override
  String zoneFollowsPhone(String zone) {
    return '$zone، اس فون کے مطابق';
  }

  @override
  String get hours12 => '12 گھنٹے';

  @override
  String get hours24 => '24 گھنٹے';

  @override
  String get dayEndsLater => 'اس وقت تک کا اندراج پچھلے دن میں گنا جاتا ہے۔';

  @override
  String get clearGuest =>
      'اس فون سے سب کچھ مٹ جائے گا: معمولات، تاریخ اور ترتیبات۔ رکھنا چاہیں تو پہلے بیک اپ فائل محفوظ کریں۔';

  @override
  String get clearGuestDetail => 'اس کا سب کچھ مٹا دیتا ہے';

  @override
  String get backupTakesAMoment => 'اس میں چند سیکنڈ لگتے ہیں۔';

  @override
  String get backupRestored => 'آپ کا بیک اپ واپس آ گیا';

  @override
  String get wrongBackupPassword =>
      'اس پاس ورڈ سے فائل نہیں کھلتی۔ کچھ نہیں بدلا۔';

  @override
  String get notABackupFile =>
      'یہ Daytwine کی بیک اپ فائل نہیں۔ کچھ نہیں بدلا۔';

  @override
  String get backupTooNew =>
      'یہ فائل Daytwine کے نئے ورژن میں بنی ہے۔ پہلے ایپ اپ ڈیٹ کریں۔';

  @override
  String get couldNotSaveFile => 'فائل محفوظ نہیں ہو سکی';

  @override
  String get openTheBackup => 'بیک اپ کھولیں';

  @override
  String get replacesThisPhone =>
      'بیک اپ اس فون پر موجود ہر چیز کی جگہ لے لے گا۔';

  @override
  String get csvResult => 'نتیجہ';

  @override
  String get csvAmount => 'مقدار';

  @override
  String get csvNote => 'نوٹ';

  @override
  String get statusSkipped => 'چھوڑا';

  @override
  String versionNumber(String version) {
    return 'ورژن $version';
  }

  @override
  String get draftVersion => 'مسودہ، ورژن 0.1';

  @override
  String get atLeast10Characters => 'کم از کم 10 حروف';

  @override
  String get showThePassword => 'پاس ورڈ دکھائیں';

  @override
  String get passwordOfTheFile => 'وہ پاس ورڈ جو آپ نے اس فائل کے لیے چنا';

  @override
  String get couldNotOpenFile => 'فائل نہیں کھل سکی';

  @override
  String get noEmailApp => 'اس فون پر کوئی ای میل ایپ نہیں ملی';

  @override
  String get couldNotOpenLink => 'یہ نہیں کھل سکا';

  @override
  String get yourProfile => 'آپ';

  @override
  String mailSubject(String topic) {
    return 'Daytwine: $topic';
  }

  @override
  String get jumuah => 'جمعہ';

  @override
  String hasStarted(String name) {
    return '$name کا وقت شروع ہو گیا';
  }

  @override
  String prayedLateAt(String time) {
    return '$time پر ادا کی، دیر سے';
  }

  @override
  String prayedInCongregationAt(String time) {
    return '$time پر جماعت کے ساتھ';
  }

  @override
  String get inCongregation => 'جماعت کے ساتھ';

  @override
  String get notRequired => 'لازم نہیں';

  @override
  String get markedNotRequired => 'لازم نہیں لکھ دیا گیا';

  @override
  String get lastNight => 'گزشتہ رات';

  @override
  String atPrayer(String prayer) {
    return '$prayer کے وقت';
  }

  @override
  String afterPrayer(int minutes, String prayer) {
    return '$prayer کے $minutes منٹ بعد';
  }

  @override
  String beforePrayer(int minutes, String prayer) {
    return '$prayer سے $minutes منٹ پہلے';
  }

  @override
  String minutesAfter(int minutes) {
    return '$minutes منٹ بعد';
  }

  @override
  String minutesBefore(int minutes) {
    return '$minutes منٹ پہلے';
  }

  @override
  String get whenItStarts => 'شروع ہوتے ہی';

  @override
  String get aReminderWhenItStarts => 'شروع ہوتے ہی یاد دہانی';

  @override
  String aReminderBefore(int minutes) {
    return '$minutes منٹ پہلے یاد دہانی';
  }

  @override
  String aReminderAfter(int minutes) {
    return '$minutes منٹ بعد یاد دہانی';
  }

  @override
  String get hijriMonth1 => 'محرم';

  @override
  String get hijriMonth2 => 'صفر';

  @override
  String get hijriMonth3 => 'ربیع الاول';

  @override
  String get hijriMonth4 => 'ربیع الثانی';

  @override
  String get hijriMonth5 => 'جمادی الاول';

  @override
  String get hijriMonth6 => 'جمادی الثانی';

  @override
  String get hijriMonth7 => 'رجب';

  @override
  String get hijriMonth8 => 'شعبان';

  @override
  String get hijriMonth10 => 'شوال';

  @override
  String get hijriMonth11 => 'ذوالقعدہ';

  @override
  String get hijriMonth12 => 'ذوالحجہ';

  @override
  String hijriNoCorrection(String date) {
    return '$date، کوئی درستی نہیں';
  }

  @override
  String hijriCorrected(String date, String days) {
    return '$date، درستی $days';
  }

  @override
  String todayIs(String date) {
    return 'آج $date ہے';
  }

  @override
  String signedMinutes(String minutes) {
    return '$minutes منٹ';
  }

  @override
  String timesAdjusted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وقت بدلے گئے',
    );
    return '$_temp0';
  }

  @override
  String get isna => 'اسنا';

  @override
  String get typeYourCity => 'اپنے شہر کا نام لکھیں';

  @override
  String get cityNotFound =>
      'اس نام کا کوئی شہر نہیں ملا۔ قریب کا بڑا شہر لکھ کر دیکھیں۔';

  @override
  String citySetTo(String city) {
    return 'شہر $city رکھ دیا گیا';
  }

  @override
  String get placeNotFound => 'فون سے مقام نہیں ملا۔ فہرست سے اپنا شہر چنیں۔';

  @override
  String get chooseCityFirst => 'اوقات دیکھنے کے لیے اپنا شہر چنیں۔';

  @override
  String get chooseYourCity => 'اپنا شہر چنیں';

  @override
  String get farFromTheEquator => 'گرمیوں میں فجر اور عشاء';

  @override
  String get farFromTheEquatorWhy =>
      'آپ کے علاقے میں گرمیوں کی رات پوری تاریک نہیں ہوتی۔ یہ اصول دونوں اوقات کو قابلِ عمل رکھتا ہے۔';

  @override
  String get seventhOfNight => 'رات کا ساتواں حصہ';

  @override
  String get middleOfNight => 'آدھی رات';

  @override
  String get byTwilightAngle => 'زاویے کے مطابق';

  @override
  String get addPrayersFirst => 'تیار معمولات میں پانچ نمازیں شامل کریں';

  @override
  String get turnPrayersOff => 'نماز کا حصہ بند کریں';

  @override
  String get prayersAreOff => 'نماز کا حصہ بند ہے۔ آپ کی تاریخ محفوظ ہے۔';

  @override
  String perDay(int count) {
    return 'روز $count';
  }

  @override
  String makeupLogged(String prayer) {
    return '$prayer کی ایک قضا درج ہو گئی';
  }

  @override
  String get nothingToMakeUp => 'کوئی قضا باقی نہیں';

  @override
  String get howManyADay => 'روز کتنی؟';

  @override
  String get howManyAreLeft => 'کتنی باقی ہیں؟';

  @override
  String expectedOn(String date) {
    return 'متوقع $date';
  }

  @override
  String dayPreview(int day) {
    return 'دن $day کی جھلک';
  }

  @override
  String dayOfRamadan(int day) {
    return 'رمضان کا دن $day';
  }

  @override
  String iftarAt(String time) {
    return 'افطار $time پر';
  }

  @override
  String nOfTotal(int count, int total) {
    return '$total میں سے $count';
  }

  @override
  String beginRamadanOn(String date) {
    return '$date سے شروع کریں';
  }

  @override
  String get ramadanAdds =>
      'شروع کرنے پر یہ تینوں آپ کے دن میں شامل ہوں گے۔ کوئی بھی چھوڑ سکتے ہیں۔';

  @override
  String ramadanBegins(String date) {
    return 'رمضان $date سے شروع ہوگا';
  }

  @override
  String ramadanExpectedNote(String date) {
    return 'رمضان $date کو متوقع ہے۔ آغاز کی تصدیق کے لیے ٹیپ کریں۔';
  }

  @override
  String get itHasNotBegun => 'ابھی شروع نہیں ہوا';

  @override
  String get lengthOfRamadan => 'مہینے کی لمبائی';

  @override
  String pagesToday(int count) {
    return 'آج $count صفحے';
  }

  @override
  String savedFor(String date) {
    return '$date کے لیے محفوظ';
  }

  @override
  String get onTheDay => 'اسی دن';

  @override
  String dayBeforeAt(String time) {
    return 'ایک دن پہلے، $time';
  }

  @override
  String onTheDayAt(String time) {
    return 'اسی دن، $time';
  }

  @override
  String get editTask => 'کام یا تاریخ بدلیں';

  @override
  String get deleteTask => 'ہٹا دیں';

  @override
  String get everythingIsDoneLovely => 'سب مکمل ہو گیا۔ بہت خوب۔';

  @override
  String doneNamed(String name) {
    return '$name، مکمل';
  }

  @override
  String get sevenDays => '7 دن';

  @override
  String get thirtyDays => '30 دن';

  @override
  String get ninetyDays => '90 دن';

  @override
  String get oneYear => '1 سال';

  @override
  String get vsLastWeek => 'گزشتہ ہفتے سے';

  @override
  String vsPeriodBefore(int days) {
    return 'پچھلے $days دن سے';
  }

  @override
  String get vsLastYear => 'گزشتہ سال سے';

  @override
  String percentDoneOn(String day, String percent) {
    return '$day: $percent مکمل';
  }

  @override
  String slipsMostlyOn(String name, String weekday) {
    return 'زیادہ تر $weekday کو ناغہ: $name';
  }

  @override
  String missesOnThatDay(int misses, int all) {
    return '$all میں سے $misses ناغے اسی دن ہوئے';
  }

  @override
  String isBetterBefore(String name, String time) {
    return '$name: $time سے پہلے بہتر';
  }

  @override
  String earlyAndLate(int early, int earlyAll, int late, int lateAll) {
    return 'جلدی: $earlyAll میں سے $early، دیر سے: $lateAll میں سے $late';
  }

  @override
  String isImproving(String name) {
    return '$name میں بہتری';
  }

  @override
  String fromToADay(String before, String now) {
    return 'روزانہ $before سے $now تک';
  }

  @override
  String fromToOfDays(String before, String now) {
    return '$before سے $now دنوں تک';
  }

  @override
  String get nothingStandsOut => 'اس عرصے میں کوئی خاص بات نہیں۔';

  @override
  String get moreToSeeSoon => 'جلد مزید نظر آئے گا';

  @override
  String get moreToSeeSoonWhy =>
      'آپ کے تقریباً 4 ہفتوں کے ریکارڈ کے بعد یہاں معمول کے رجحان نظر آئیں گے۔';

  @override
  String basedOnlyOnYourRecords(String from, String to) {
    return 'صرف آپ کے اپنے ریکارڈ پر مبنی، $from سے $to تک۔';
  }

  @override
  String countActive(int count) {
    return '$count جاری';
  }

  @override
  String countReached(int count) {
    return '$count حاصل';
  }

  @override
  String countReachedNew(int count, int fresh) {
    return '$count حاصل، $fresh نئے';
  }

  @override
  String get compareTwoMonths => 'دو مہینوں کا موازنہ';

  @override
  String get chooseAMonth => 'مہینہ چنیں';

  @override
  String percentAndFullDays(String percent, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مکمل دن',
    );
    return '$percent مکمل، $_temp0';
  }

  @override
  String get nothingPlannedThen => 'اس وقت کچھ طے نہیں تھا';

  @override
  String daysLogged(int count) {
    return '$count دن درج';
  }

  @override
  String prayersCount(int count) {
    return '$count نمازیں';
  }

  @override
  String hoursOf(int count, String name) {
    return '$name: $count گھنٹے';
  }

  @override
  String sentUpdates(int count) {
    return '$count روزانہ کے احوال بھیجے';
  }

  @override
  String togetherForDays(String name, int count) {
    return '$name: $count دن ساتھ';
  }

  @override
  String ofPrayers(int have, int count) {
    return '$count میں سے $have نمازیں';
  }

  @override
  String ofUpdates(int have, int count) {
    return '$count میں سے $have احوال';
  }

  @override
  String get addsUpByItself => 'آپ کے اندراج سے خود جمع ہوتا ہے';

  @override
  String get noMilestonesYet =>
      'آپ کا پہلا سنگِ میل پہلے مکمل دن کے ساتھ آئے گا۔';

  @override
  String nameOfTotal(String name, int done, int total) {
    return '$name، $total میں سے $done';
  }

  @override
  String nameBefore(String name, String time) {
    return '$name: $time سے پہلے';
  }

  @override
  String reminderFor(String name) {
    return '$name کے لیے یاد دہانی';
  }

  @override
  String get goodYouCanSetItUp => 'ٹھیک ہے۔ اسے ابھی ترتیب دے سکتے ہیں۔';

  @override
  String get niceWeek => 'بہت خوب۔ ہفتہ سکون سے گزرے۔';

  @override
  String get nothingThatWeek => 'اس ہفتے کچھ طے نہیں تھا۔';

  @override
  String get noNamesInThePicture => 'تصویر میں صرف گنتی ہے، کوئی نام نہیں۔';

  @override
  String get couldNotShare => 'تصویر شیئر نہیں ہو سکی۔';

  @override
  String get nothingNew => 'کچھ نیا نہیں';

  @override
  String get nothingNewWhy =>
      'آپ کا ہفتہ اور جن لوگوں سے آپ شیئر کرتے ہیں ان کی خبریں یہاں آتی ہیں۔';

  @override
  String get newOnes => 'نیا';

  @override
  String minutesAgo(int count) {
    return '$count منٹ';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count گھنٹے',
    );
    return '$_temp0';
  }

  @override
  String notificationsNew(int count) {
    return 'اطلاعات، $count نئی';
  }

  @override
  String iAm16OrOlder(int age) {
    return 'میری عمر $age سال یا زیادہ ہے';
  }

  @override
  String get emailExample => 'you@example.com';

  @override
  String signedInBackedUp(String when) {
    return 'سائن اِن ہے۔ بیک اپ: $when۔';
  }

  @override
  String get signedInNotBackedUp => 'سائن اِن ہے۔ ابھی بیک اپ نہیں ہوا۔';

  @override
  String get signedInSyncOff => 'سائن اِن ہے۔ سنک بند ہے۔';

  @override
  String get signInAgain => 'سنک جاری رکھنے کے لیے دوبارہ سائن اِن کریں';

  @override
  String lastSynced(String when) {
    return 'آخری سنک: $when';
  }

  @override
  String get notSyncedYet => 'ابھی سنک نہیں ہوا';

  @override
  String get syncIsOff => 'بند۔ سب کچھ اسی فون پر رہتا ہے۔';

  @override
  String get momentAgo => 'ابھی';

  @override
  String longMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منٹ پہلے',
      one: '1 منٹ پہلے',
    );
    return '$_temp0';
  }

  @override
  String longHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count گھنٹے پہلے',
      one: '1 گھنٹہ پہلے',
    );
    return '$_temp0';
  }

  @override
  String longDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن پہلے',
      one: '1 دن پہلے',
    );
    return '$_temp0';
  }

  @override
  String get changesWaiting => 'تبدیلیاں بھیجے جانے کی منتظر ہیں';

  @override
  String changesRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تبدیلیاں نہیں بھیجی جا سکیں',
      one: '1 تبدیلی نہیں بھیجی جا سکی',
    );
    return '$_temp0';
  }

  @override
  String get syncing => 'سنک ہو رہا ہے…';

  @override
  String get noConnectionTryLater =>
      'ابھی انٹرنیٹ نہیں۔ بعد میں خود جاری ہو جائے گا۔';

  @override
  String get signInNoConnection => 'انٹرنیٹ نہیں ہے۔ دیکھ کر دوبارہ کوشش کریں۔';

  @override
  String get signInWrong => 'یہ ای میل اور پاس ورڈ کسی اکاؤنٹ سے نہیں ملتے۔';

  @override
  String get signInWeak => 'لمبا پاس ورڈ چنیں جس کا اندازہ لگانا مشکل ہو۔';

  @override
  String get signInBadEmail => 'ای میل پتا دیکھ لیں۔';

  @override
  String get signInTooMany =>
      'بہت زیادہ کوششیں ہوئیں۔ تھوڑا رک کر دوبارہ کریں۔';

  @override
  String get signInOther => 'یہ نہیں ہو سکا۔ بعد میں دوبارہ کوشش کریں۔';

  @override
  String get signInOtherOwner =>
      'اس فون پر کسی دوسرے اکاؤنٹ کے معمولات ہیں۔ اسی سے سائن اِن کریں، یا پہلے یہ فون صاف کریں۔';

  @override
  String get writeYourEmailFirst => 'پہلے اپنا ای میل لکھیں';

  @override
  String get yourRoutinesAreBack => 'آپ کے معمولات واپس آ گئے';

  @override
  String get gettingYourRoutines => 'آپ کے معمولات لائے جا رہے ہیں';

  @override
  String get unsentChanges =>
      'اس فون کی کچھ تبدیلیاں ابھی نہیں بھیجی گئیں۔ وہ ضائع ہو جائیں گی۔';

  @override
  String get deletingAccount => 'حذف ہو رہا ہے۔ ایپ کھلی رکھیں۔';

  @override
  String get deleteWordHint => 'DELETE';

  @override
  String get chooseACity => 'منتخب نہیں';

  @override
  String sayYourAgeFirst(int age) {
    return 'پہلے نشان لگائیں کہ آپ کی عمر $age سال یا زیادہ ہے۔';
  }

  @override
  String get usageCounter => 'روزانہ کلاؤڈ استعمال';

  @override
  String usageOfDay(int reads, int writes) {
    return '50 میں سے $reads پڑھے، 16 میں سے $writes لکھے';
  }

  @override
  String placeAndTime(String place, String time) {
    return '$place، $time';
  }

  @override
  String get nobodyHereYet => 'ابھی یہاں کوئی نہیں';

  @override
  String get nobodyHereYetWhy =>
      'کسی اپنے کے لیے منصوبہ بنائیں، یا ان کا بھیجا ہوا کوڈ درج کریں۔';

  @override
  String get letSomeoneSeeMyDay => 'کسی کو اپنا دن دکھائیں';

  @override
  String get suggestedForYou => 'آپ کے لیے تجویز';

  @override
  String get nothingArrivedYet => 'ابھی کچھ نہیں پہنچا';

  @override
  String updatedAgo(String ago) {
    return '$ago تازہ ہوا';
  }

  @override
  String timeForYou(String theirs, String yours) {
    return '$theirs، آپ کے $yours';
  }

  @override
  String theyPausedSharing(String name) {
    return '$name نے فی الحال شیئرنگ روک رکھی ہے۔';
  }

  @override
  String youBoth(String routine) {
    return 'آپ دونوں: $routine';
  }

  @override
  String daysTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن ساتھ',
    );
    return '$_temp0';
  }

  @override
  String yourTurn(String name) {
    return '$name کا آج مکمل۔ اب آپ کی باری۔';
  }

  @override
  String theirTurn(String name) {
    return 'آپ کا آج مکمل۔ $name کے پاس ابھی وقت ہے۔';
  }

  @override
  String get bothDoneToday => 'آج دونوں کا مکمل۔';

  @override
  String get noneDoneToday => 'آج دونوں کا ابھی باقی ہے۔';

  @override
  String get noUpdatesYet => 'ابھی کوئی اپ ڈیٹ نہیں';

  @override
  String kindWordFor(String name) {
    return '$name کے لیے اچھا سا پیغام';
  }

  @override
  String kindWordSent(String name) {
    return 'بھیج دیا۔ فون جڑنے پر $name کو نظر آئے گا۔';
  }

  @override
  String nameAcceptsFirst(String name) {
    return 'پہلے $name کی منظوری';
  }

  @override
  String get tellMeWhenUpdateArrives => 'اپ ڈیٹ آنے پر بتائیں';

  @override
  String onlyNameCanDoThis(String name) {
    return 'یہ صرف $name کے اختیار میں ہے';
  }

  @override
  String nameCanInviteHelpers(String name) {
    return '$name اپنے فون سے مددگار بلا سکتے ہیں۔';
  }

  @override
  String nameKeepsTheHistory(String name) {
    return 'تاریخ $name کے پاس رہتی ہے';
  }

  @override
  String myTimeAt(String time) {
    return 'میرے وقت سے $time';
  }

  @override
  String get eveningSummaryWhy =>
      'ایک یاد دہانی کہ دن کیسا گزرا، جتنا اس وقت تک اس فون کو معلوم ہو۔';

  @override
  String helperChangeNote(String name) {
    return '$name کو نظر آئے گا کہ آپ نے بدلا، اور وہ واپس بدل سکتے ہیں۔ یہ ان کے اگلے دن سے شمار ہو گا۔';
  }

  @override
  String get takeOutOfThePlan => 'منصوبے سے نکالیں';

  @override
  String get takenOutOfThePlan => 'منصوبے سے نکال دیا گیا';

  @override
  String get planEnded => 'ختم ہو گیا';

  @override
  String get planIsGone => 'یہ منصوبہ ختم ہو چکا ہے۔';

  @override
  String inviteName(String name) {
    return '$name کو دعوت دیں';
  }

  @override
  String worksOnceEndsIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ایک بار چلتا ہے۔ $count دن میں ختم۔',
    );
    return '$_temp0';
  }

  @override
  String endsInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن میں ختم',
    );
    return '$_temp0';
  }

  @override
  String get theInviteEnded => 'پچھلی دعوت ختم ہو چکی ہے';

  @override
  String get makeANewInvite => 'نئی دعوت بنائیں';

  @override
  String inviteWithCode(String link, String code) {
    return '$link\nکوڈ: $code';
  }

  @override
  String get suggestedLabel => 'تجویز';

  @override
  String get whatShouldPeopleCallYou => 'لوگ آپ کو کس نام سے جانیں؟';

  @override
  String get shareOffline =>
      'اس کے لیے انٹرنیٹ چاہیے۔ جڑنے پر دوبارہ کوشش کریں۔';

  @override
  String get shareNeedsSignIn => 'پہلے دوبارہ سائن اِن کریں، پھر کوشش کریں۔';

  @override
  String get shareNeedsSync =>
      'شیئرنگ کے لیے سنک ضروری ہے۔ ڈیٹا اور بیک اپ میں چالو کریں۔';

  @override
  String get shareUnknownCode =>
      'یہ کوڈ ہمیں معلوم نہیں۔ دوبارہ دیکھیں، یا نیا منگوائیں۔';

  @override
  String get shareUsedCode =>
      'یہ دعوت استعمال ہو چکی یا ختم ہو گئی ہے۔ نئی منگوائیں۔';

  @override
  String get shareOwnCode => 'یہ آپ کی اپنی دعوت ہے۔ کسی اور کو بھیجیں۔';

  @override
  String shareTooMany(int count) {
    return 'آپ کے $count منصوبے پہلے سے ہیں۔ پہلے ایک ختم کریں۔';
  }

  @override
  String get shareRefused => 'یہ نہیں ہو سکا۔ بعد میں دوبارہ کوشش کریں۔';

  @override
  String madeAPlanForYou(String name) {
    return '$name نے آپ کے لیے منصوبہ بنایا';
  }

  @override
  String wantsToShareWithYou(String name) {
    return '$name آپ کے ساتھ شیئر کرنا چاہتے ہیں';
  }

  @override
  String nameWillSee(String name) {
    return '$name کو نظر آئے گا';
  }

  @override
  String nameWillNotSee(String name) {
    return '$name کو نظر نہیں آئے گا';
  }

  @override
  String bothSeeEachOther(String name) {
    return '$name بھی یہی معمولات کریں گے، اور آپ ایک دوسرے کو دیکھیں گے۔';
  }

  @override
  String addedNameCanSee(String name) {
    return 'آپ کے دن میں شامل۔ اب $name کو یہ معمولات نظر آئیں گے۔';
  }

  @override
  String joinedName(String name) {
    return 'ہو گیا۔ $name اب لوگوں میں ہیں۔';
  }

  @override
  String get theirUpdateIfSent => 'ان کی روزانہ اپ ڈیٹ، اگر وہ بھیجیں';

  @override
  String get accept => 'قبول کریں';

  @override
  String nameDecides(String name) {
    return 'فیصلہ $name کا';
  }

  @override
  String suggestionSent(String name) {
    return 'بھیج دیا۔ $name کی منظوری پر شروع ہو گا۔';
  }

  @override
  String nameSuggested(String name) {
    return '$name کی تجویز';
  }

  @override
  String onlyYouAndName(String name) {
    return 'صرف آپ اور $name';
  }

  @override
  String get suggestionIsGone => 'یہ تجویز اب موجود نہیں۔';

  @override
  String quoted(String words) {
    return '“$words”';
  }

  @override
  String get changeWhatTheySee => 'وہ کیا دیکھیں، بدلیں';

  @override
  String get heldUntilYouShareAgain =>
      'کچھ نیا نہیں بھیجا جاتا۔ اس دوران کا اندراج دوبارہ شیئر کرنے پر جائے گا۔';

  @override
  String get shareAgain => 'دوبارہ شیئر کریں';

  @override
  String get sharingIsOnAgain => 'شیئرنگ دوبارہ چالو ہے';

  @override
  String get theyLoseAccess => 'آن لائن ہوتے ہی رسائی ختم';

  @override
  String get nobodySeesMyDay => 'آپ کا دن کوئی نہیں دیکھ سکتا۔';

  @override
  String get blockedPeople => 'بلاک کیے گئے لوگ';

  @override
  String get unblock => 'بلاک ختم کریں';

  @override
  String get unblocked => 'بلاک ختم۔ شیئرنگ خود دوبارہ شروع نہیں ہوتی۔';

  @override
  String get whoIsItAbout => 'یہ کس کے بارے میں ہے؟';

  @override
  String get nobodyToReport => 'ابھی آپ کسی کے ساتھ شیئر نہیں کر رہے۔';

  @override
  String get whatShouldTheySee => 'انہیں کیا نظر آئے؟';

  @override
  String get dailyUpdateWhenYouSend => 'آپ کی روزانہ اپ ڈیٹ، جب آپ بھیجیں';

  @override
  String get alsoTheseRoutines => 'یہ معمولات بھی';

  @override
  String get sharedFromTodayOn =>
      'معمول آج سے نظر آئے گا۔ پہلے کے دن آپ ہی کے پاس رہیں گے۔';

  @override
  String sharedWith(String name) {
    return '$name کے ساتھ شیئر';
  }

  @override
  String countPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count لوگ',
    );
    return '$_temp0';
  }

  @override
  String get nobody => 'کوئی نہیں';

  @override
  String changedByName(String name) {
    return '$name نے بدلا';
  }

  @override
  String get changeItBack => 'واپس بدلیں';

  @override
  String get keepTheChange => 'تبدیلی رکھیں';

  @override
  String get changedBack => 'واپس بدل دیا گیا';

  @override
  String onlyWhatNamesSee(String name) {
    return '$name کو بالکل یہی نظر آئے گا';
  }

  @override
  String sendToName(String name) {
    return '$name کو بھیجیں';
  }

  @override
  String get updateSent => 'بھیج دیا۔ ان کا فون جڑتے ہی پہنچ جائے گا۔';

  @override
  String sentToName(String name) {
    return '$name کو بھیج دیا';
  }

  @override
  String seenByName(String name) {
    return '$name نے دیکھ لیا';
  }

  @override
  String dayOfName(String name) {
    return '$name کا دن';
  }

  @override
  String theySeeYourStamp(String name) {
    return 'فون جڑتے ہی $name کو آپ کی مہر نظر آئے گی۔';
  }

  @override
  String get youCanCorrectFor24Hours =>
      'آپ 24 گھنٹے تک اپ ڈیٹ درست یا واپس کر سکتے ہیں۔';

  @override
  String get the24HoursAreOver =>
      'اپ ڈیٹ 24 گھنٹے تک درست ہو سکتی ہے۔ آپ اسے اب بھی واپس لے سکتے ہیں۔';

  @override
  String get goesWhenOnline => 'فون آن لائن ہوتے ہی جائے گی';

  @override
  String sentByItselfAt(String time) {
    return 'خود بھیجی گئی، $time';
  }

  @override
  String replyLine(String name, String words) {
    return '$name: $words';
  }

  @override
  String atTimeFromThisPhone(String time) {
    return '$time پر، اس فون سے';
  }

  @override
  String get nobodyGetsUpdatesYet => 'ابھی کسی کو آپ کی اپ ڈیٹ نہیں مل سکتی۔';

  @override
  String get nothingToSendYet => 'ابھی بھیجنے کو کچھ نہیں۔';

  @override
  String get chooseWhoGetsIt => 'چنیں کہ کسے ملے۔';

  @override
  String get updateGoesLater => 'اپ ڈیٹ یاد دہانی کے 30 منٹ بعد جاتی ہے۔';

  @override
  String get updateIsGone => 'یہ اپ ڈیٹ واپس لے لی گئی ہے۔';

  @override
  String sentTheirDay(String name) {
    return '$name کا دن آ گیا';
  }

  @override
  String get withANote => 'ایک نوٹ کے ساتھ';

  @override
  String nameReplied(String name) {
    return 'آپ کی اپ ڈیٹ پر $name کا جواب';
  }

  @override
  String suggestedARoutine(String name) {
    return '$name کی طرف سے ایک معمول کی تجویز';
  }

  @override
  String nameChangedRoutine(String name, String routine) {
    return '$name نے “$routine” بدلا';
  }

  @override
  String get seeOrChangeBack => 'دیکھیں، یا واپس بدلیں';

  @override
  String nameAccepted(String name) {
    return '$name نے قبول کر لیا';
  }

  @override
  String get youAreConnected => 'اب آپ جڑ گئے ہیں';

  @override
  String kindWordFrom(String name) {
    return '$name کی طرف سے اچھا سا پیغام';
  }

  @override
  String get seeTheUpdateYouSent => 'اپنی بھیجی ہوئی اپ ڈیٹ دیکھیں';

  @override
  String updateGoesAt(String name, String time) {
    return 'آپ کی اپ ڈیٹ $time پر $name کو جائے گی';
  }

  @override
  String ofDoneAddAStamp(int done, int total) {
    return '$total میں سے $done مکمل۔ مہر لگانے کے لیے دبائیں۔';
  }

  @override
  String summaryAsOf(String time) {
    return '$time تک';
  }

  @override
  String nameToday(String name) {
    return '$name، آج';
  }

  @override
  String get together => 'ساتھ';

  @override
  String get prayerStamp => 'دعا';

  @override
  String nToConfirm(String count) {
    return 'تصدیق باقی: $count';
  }

  @override
  String nWaiting(String count) {
    return 'انتظار میں: $count';
  }

  @override
  String get nothingToConfirm => 'ابھی تصدیق کے لیے کچھ نہیں';

  @override
  String markedByAt(String name, String time) {
    return '$name نے $time پر نشان لگایا';
  }

  @override
  String nameAndDay(String name, String day) {
    return '$name، $day';
  }

  @override
  String greatJob(String name) {
    return 'شاباش، $name!';
  }

  @override
  String get keepHolding => 'بٹن دبائے رکھیں';

  @override
  String get showYouAreAGrownUp =>
      'بچے کا موڈ چھوڑنے کے لیے اس فون کا لاک کھولیں';

  @override
  String get leavingChildMode =>
      'بچے کا موڈ چھوڑنے کے لیے نیچے والا بٹن دبائے رکھیں۔ پھر فون اپنا لاک مانگے گا، اگر لگا ہو۔';

  @override
  String get childIsGone => 'یہ پروفائل اب اس فون پر نہیں ہے۔';

  @override
  String addRoutineForName(String name) {
    return '$name کے لیے معمول شامل کریں';
  }

  @override
  String get removesChildHere =>
      'قدم اور ان کی تاریخ مٹ جائے گی۔ یہ واپس نہیں ہو سکتا۔';

  @override
  String get removesChildShared =>
      'پروفائل آپ کے فون سے ہٹ جائے گی۔ دوسرے سرپرست کے پاس رہے گی۔';

  @override
  String get otherParentWhy =>
      'نام، قدم اور جو کیا گیا وہ آن لائن جائے گا تاکہ دونوں فون دکھا سکیں۔';

  @override
  String parentOfName(String name, String child) {
    return '$name چاہتے ہیں کہ آپ $child کی مدد کریں';
  }

  @override
  String nameNeedsConfirm(String name) {
    return '$name نے کچھ قدم مکمل کیے';
  }

  @override
  String get unlockDaytwine => 'ڈے ٹوائن کھولیں';

  @override
  String get unlock => 'لاک کھولیں';

  @override
  String get daytwineIsLocked => 'ڈے ٹوائن لاک ہے';

  @override
  String get setAScreenLockFirst => 'پہلے اس فون پر اسکرین لاک لگائیں';

  @override
  String get widgetWhat => 'آپ کا دن اور اگلے تین معمول';

  @override
  String get widgetByHand =>
      'ہوم اسکرین پر خالی جگہ دبا کر رکھیں، پھر وجیٹس اور ڈے ٹوائن چنیں۔';
}
