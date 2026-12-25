// The pages in the language of the browser. English stands in the pages.
const urdu = {
  'home.title': 'اپنا دن سنبھالیں، اور کسی اپنے کا بھی',
  'home.what':
    'روز کے معمول، نماز، پانی اور مطالعہ ایک جگہ۔ انٹرنیٹ کے بغیر چلتا ہے اور اکاؤنٹ ضروری نہیں۔',
  'home.share':
    'چاہیں تو اپنا معمول کسی ایسے شخص کو دکھائیں جس پر آپ کو بھروسا ہو، یا کسی کے لیے معمول بنائیں جسے وہ خود قبول کرے۔',
  get: 'گوگل پلے سے حاصل کریں',
  'invite.title': 'آپ کو ڈے ٹوائن میں ایک دعوت ملی ہے',
  'invite.what':
    'ایپ میں آپ پہلے سب کچھ دیکھیں گے، پھر خود فیصلہ کریں گے۔ ابھی کچھ شیئر نہیں ہوتا۔',
  'invite.open': 'ڈے ٹوائن میں کھولیں',
  'invite.type': 'یا ایپ میں "لوگ" کھولیں، پھر "میرے پاس کوڈ ہے"، اور یہ کوڈ لکھیں:',
  'invite.days': 'کوڈ ایک بار اور سات دن تک چلتا ہے۔',
  'invite.wrong': 'یہ لنک مکمل نہیں۔ بھیجنے والے سے دوبارہ مانگیں۔',
  'delete.title': 'اپنا ڈے ٹوائن اکاؤنٹ حذف کریں',
  'delete.app': 'ایپ میں: سیٹنگز، پروفائل، اکاؤنٹ حذف کریں۔ نقل چاہیے تو پہلے محفوظ کر لیں۔',
  'delete.web': 'ایپ کے بغیر: یہاں سائن اِن کریں۔',
  'delete.gone.title': 'کیا حذف ہوگا',
  'delete.gone':
    'آپ کا اکاؤنٹ، پروفائل، ذاتی معمول اور ریکارڈ، وہ منصوبے جن پر آپ عمل کرتے ہیں، اور آپ کی بھیجی ہوئی خبریں۔',
  'delete.kept.title': 'کیا باقی رہے گا',
  'delete.kept':
    'جن لوگوں کی آپ نے مدد کی، ان کا ریکارڈ، کیونکہ وہ ان کا ہے۔ وہاں سے آپ کا نام ہٹا دیا جاتا ہے۔',
  'delete.phone.title': 'آپ کے فون پر',
  'delete.phone':
    'ایپ ہٹا دیں، یا سیٹنگز، ڈیٹا اور بیک اپ میں "یہ فون صاف کریں" چنیں۔ پہلے یہ کریں، تاکہ فون کچھ دوبارہ نہ بھیجے۔',
  'delete.email': 'ای میل',
  'delete.password': 'پاس ورڈ',
  'delete.in': 'سائن اِن کریں',
  'delete.google': 'گوگل سے سائن اِن کریں',
  'delete.forgot': 'پاس ورڈ بھول گئے؟ ای میل پر لنک منگوائیں',
  'delete.sure': 'یہ واپس نہیں ہو سکتا۔ کیا یہ اکاؤنٹ حذف کر دیں؟',
  'delete.yes': 'اکاؤنٹ حذف کریں',
  'delete.no': 'رہنے دیں',
  'delete.busy': 'حذف ہو رہا ہے۔ یہ صفحہ کھلا رکھیں۔',
  'delete.done': 'آپ کا اکاؤنٹ حذف ہو گیا۔',
  'delete.sent': 'اگر اس ای میل کا اکاؤنٹ ہے تو لنک بھیج دیا گیا۔',
  'delete.wrong': 'ای میل یا پاس ورڈ درست نہیں۔',
  'delete.fail': 'مکمل نہیں ہو سکا۔ انٹرنیٹ دیکھیں اور دوبارہ کوشش کریں۔',
  privacy: 'پرائیویسی پالیسی',
  terms: 'استعمال کی شرائط',
  health: 'صحت کا نوٹ',
  deletion: 'اکاؤنٹ حذف کریں',
  missing: 'یہ صفحہ نہیں ملا',
};
const isUrdu = !document.documentElement.hasAttribute('data-english')
  && (navigator.languages?.[0] ?? '').toLowerCase().startsWith('ur');

export function say(key, english) {
  return (isUrdu && urdu[key]) || english;
}

if (isUrdu) {
  document.documentElement.lang = 'ur';
  document.documentElement.dir = 'rtl';
  for (const part of document.querySelectorAll('[data-say]')) {
    part.textContent = urdu[part.dataset.say] ?? part.textContent;
  }
}
