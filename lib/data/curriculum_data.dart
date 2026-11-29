import '../models/lesson_models.dart';

class MinimalPairItem {
  final String categoryFa;
  final String a;
  final String b;
  final String ipaA;
  final String ipaB;
  final String tipFa;

  const MinimalPairItem({
    required this.categoryFa,
    required this.a,
    required this.b,
    required this.ipaA,
    required this.ipaB,
    required this.tipFa,
  });
}

class PhonicRule {
  final String pattern;
  final String soundFa;
  final String examplesEn;
  final String noteFa;

  const PhonicRule({
    required this.pattern,
    required this.soundFa,
    required this.examplesEn,
    required this.noteFa,
  });
}

class CurriculumData {
  static const List<PhonicRule> phonics = [
    PhonicRule(pattern: 'sh', soundFa: 'صدای «ش»', examplesEn: 'shop, she, finish', noteFa: 'در هر جای کلمه صدای ش می‌دهد.'),
    PhonicRule(pattern: 'ch', soundFa: 'صدای «چ»', examplesEn: 'chair, check, lunch', noteFa: 'معمولاً چ خوانده می‌شود (در کلمات یونانی مثل school صدای ک).'),
    PhonicRule(pattern: 'th (بی‌صدا)', soundFa: 'ث با نوک زبان', examplesEn: 'think, thank, three', noteFa: 'نوک زبان بین دندان‌ها با خروج هوا؛ مثل s نگو.'),
    PhonicRule(pattern: 'th (صدادار)', soundFa: 'ذ با نوک زبان', examplesEn: 'this, that, they, the', noteFa: 'همان حالت با لرزش تارهای صوتی.'),
    PhonicRule(pattern: 'ph', soundFa: 'صدای «ف»', examplesEn: 'phone, photo, alphabet', noteFa: 'همیشه صدای ف می‌دهد.'),
    PhonicRule(pattern: 'tion', soundFa: 'صدای «شِن»', examplesEn: 'station, decision, information', noteFa: 'در انتهای اسم‌ها بسیار پرکاربرد است.'),
    PhonicRule(pattern: 'gh / kn / wr (حروف خاموش)', soundFa: 'بی‌صدا', examplesEn: 'know, write, receipt, night', noteFa: 'k قبل از n و w قبل از r و p در receipt خوانده نمی‌شوند.'),
  ];

  static const List<MinimalPairItem> minimalPairs = [
    MinimalPairItem(categoryFa: '۱. ث در برابر س (/θ/ vs /s/)', a: 'think', b: 'sink', ipaA: '/θɪŋk/', ipaB: '/sɪŋk/', tipFa: 'نوک زبان بین دندان‌ها برای think.'),
    MinimalPairItem(categoryFa: '۱. ث در برابر س (/θ/ vs /s/)', a: 'thank', b: 'sank', ipaA: '/θæŋk/', ipaB: '/sæŋk/', tipFa: 'هوای ملایم از بین دندان بالا و زبان.'),
    MinimalPairItem(categoryFa: '۱. ث در برابر س (/θ/ vs /s/)', a: 'math', b: 'mass', ipaA: '/mæθ/', ipaB: '/mæs/', tipFa: 'در پایان کلمه هم th با نوک زبان تمام می‌شود.'),
    MinimalPairItem(categoryFa: '۱. ث در برابر س (/θ/ vs /s/)', a: 'mouth', b: 'mouse', ipaA: '/maʊθ/', ipaB: '/maʊs/', tipFa: 'دهان با ث، موش با س.'),
    MinimalPairItem(categoryFa: '۲. و صدادار در برابر لب‌گرد (/v/ vs /w/)', a: 'very', b: 'wary', ipaA: '/ˈveri/', ipaB: '/ˈweri/', tipFa: 'برای v دندان بالا روی لب پایین، برای w لب گرد.'),
    MinimalPairItem(categoryFa: '۲. و صدادار در برابر لب‌گرد (/v/ vs /w/)', a: 'vest', b: 'west', ipaA: '/vest/', ipaB: '/west/', tipFa: 'لب‌ها در west به هم یا دندان نمی‌خورند.'),
    MinimalPairItem(categoryFa: '۲. و صدادار در برابر لب‌گرد (/v/ vs /w/)', a: 'vine', b: 'wine', ipaA: '/vaɪn/', ipaB: '/waɪn/', tipFa: 'تمایز بسیار مهم در مکالمه روزمره.'),
    MinimalPairItem(categoryFa: '۲. و صدادار در برابر لب‌گرد (/v/ vs /w/)', a: 'vet', b: 'wet', ipaA: '/vet/', ipaB: '/wet/', tipFa: 'دامپزشک در برابر خیس.'),
    MinimalPairItem(categoryFa: '۳. کسره کوتاه در برابر ای کشیده (/ɪ/ vs /iː/)', a: 'ship', b: 'sheep', ipaA: '/ʃɪp/', ipaB: '/ʃiːp/', tipFa: 'ship خیلی کوتاه، sheep کشیده.'),
    MinimalPairItem(categoryFa: '۳. کسره کوتاه در برابر ای کشیده (/ɪ/ vs /iː/)', a: 'live', b: 'leave', ipaA: '/lɪv/', ipaB: '/liːv/', tipFa: 'زندگی کردن (کوتاه) در برابر ترک کردن (کشیده).'),
    MinimalPairItem(categoryFa: '۳. کسره کوتاه در برابر ای کشیده (/ɪ/ vs /iː/)', a: 'sit', b: 'seat', ipaA: '/sɪt/', ipaB: '/siːt/', tipFa: 'نشستن در برابر صندلی.'),
    MinimalPairItem(categoryFa: '۳. کسره کوتاه در برابر ای کشیده (/ɪ/ vs /iː/)', a: 'fill', b: 'feel', ipaA: '/fɪl/', ipaB: '/fiːl/', tipFa: 'پر کردن در برابر حس کردن.'),
    MinimalPairItem(categoryFa: '۴. ذ در برابر ز (/ð/ vs /z/)', a: 'breathe', b: 'breeze', ipaA: '/briːð/', ipaB: '/briːz/', tipFa: 'برای breathe زبان بین دندان با لرزش.'),
    MinimalPairItem(categoryFa: '۴. ذ در برابر ز (/ð/ vs /z/)', a: 'they', b: 'zay', ipaA: '/ðeɪ/', ipaB: '/zeɪ/', tipFa: 'they با ز معمولی گفته نمی‌شود.'),
    MinimalPairItem(categoryFa: '۴. ذ در برابر ز (/ð/ vs /z/)', a: 'then', b: 'zen', ipaA: '/ðen/', ipaB: '/zen/', tipFa: 'لرزش زبان بین دندان‌ها.'),
    MinimalPairItem(categoryFa: '۴. ذ در برابر ز (/ð/ vs /z/)', a: 'bathe', b: 'bays', ipaA: '/beɪð/', ipaB: '/beɪz/', tipFa: 'حمام کردن در برابر خلیج‌ها.'),
    MinimalPairItem(categoryFa: '۵. فتحه باز در برابر کسره (/æ/ vs /e/)', a: 'man', b: 'men', ipaA: '/mæn/', ipaB: '/men/', tipFa: 'برای man دهان بیشتر باز می‌شود.'),
    MinimalPairItem(categoryFa: '۵. فتحه باز در برابر کسره (/æ/ vs /e/)', a: 'bad', b: 'bed', ipaA: '/bæd/', ipaB: '/bed/', tipFa: 'بد در برابر تختخواب.'),
    MinimalPairItem(categoryFa: '۵. فتحه باز در برابر کسره (/æ/ vs /e/)', a: 'pan', b: 'pen', ipaA: '/pæn/', ipaB: '/pen/', tipFa: 'تابه در برابر خودکار.'),
    MinimalPairItem(categoryFa: '۵. فتحه باز در برابر کسره (/æ/ vs /e/)', a: 'sat', b: 'set', ipaA: '/sæt/', ipaB: '/set/', tipFa: 'نشست در برابر تنظیم کردن.'),
    MinimalPairItem(categoryFa: '۶. خوشه صامت اول کلمه (بدون اِ اضافی)', a: 'sport', b: 'esport', ipaA: '/spɔːrt/', ipaB: '/ˈiːspɔːrt/', tipFa: 'قبل از s در کلماتی مثل student و sport صدای اِ اضافه نکن.'),
    MinimalPairItem(categoryFa: '۶. خوشه صامت اول کلمه (بدون اِ اضافی)', a: 'school', b: 'eschool', ipaA: '/skuːl/', ipaB: '/iːskuːl/', tipFa: 'مستقیم از س به ک برو: s-kool.'),
    MinimalPairItem(categoryFa: '۶. خوشه صامت اول کلمه (بدون اِ اضافی)', a: 'speak', b: 'espeak', ipaA: '/spiːk/', ipaB: '/iːspiːk/', tipFa: 'بدون مکث یا اِ قبل از s.'),
    MinimalPairItem(categoryFa: '۶. خوشه صامت اول کلمه (بدون اِ اضافی)', a: 'start', b: 'estart', ipaA: '/stɑːrt/', ipaB: '/iːstɑːrt/', tipFa: 'شروع صاف با صدای s.'),
  ];

  static final Map<String, WordInfo> dictionary = _buildDictionary();

  static Map<String, WordInfo> _buildDictionary() {
    final core = <WordInfo>[
      const WordInfo(word: 'gonna', ipaUs: '/ˈɡʌnə/', ipaUk: '/ˈɡʌnə/', persianMeaning: 'قصد دارم (محاوره‌ای)', nuanceNote: 'شکل سریع going to در گفتار.', exampleEn: 'What are you gonna get?', exampleFa: 'چی قراره بگیری؟', category: 'محاوره‌ای'),
      const WordInfo(word: 'grab', ipaUs: '/ɡræb/', ipaUk: '/ɡræb/', persianMeaning: 'سریع گرفتن / خوردن', nuanceNote: 'طبیعی‌تر از buy در کافه.', exampleEn: "Let's grab a coffee.", exampleFa: 'بیا یه قهوه بگیریم.', category: 'غذا و کافه'),
      const WordInfo(word: 'iced', ipaUs: '/aɪst/', ipaUk: '/aɪst/', persianMeaning: 'یخ‌دار', nuanceNote: 'برای نوشیدنی سرد به جای cold.', exampleEn: 'An iced latte, please.', exampleFa: 'یک لاته یخ‌دار لطفاً.', category: 'غذا و کافه'),
      const WordInfo(word: 'schedule', ipaUs: '/ˈskedʒuːl/', ipaUk: '/ˈʃedjuːl/', persianMeaning: 'برنامه زمانی', nuanceNote: 'تلفظ آمریکایی اسکجول و بریتانیایی شجول است.', exampleEn: 'I have a tight schedule.', exampleFa: 'برنامه‌ام خیلی پره.', category: 'دانشگاه'),
      const WordInfo(word: 'apartment', ipaUs: '/əˈpɑːrtmənt/', ipaUk: '/əˈpɑːtmənt/', persianMeaning: 'آپارتمان (در بریتانیایی: flat)', nuanceNote: 'در UK بیشتر از flat استفاده می‌شود.', exampleEn: 'My apartment is near campus.', exampleFa: 'آپارتمانم نزدیک دانشگاهه.', category: 'زندگی'),
      const WordInfo(word: 'elevator', ipaUs: '/ˈelɪveɪtər/', ipaUk: '/ˈelɪveɪtə/', persianMeaning: 'آسانسور (در بریتانیایی: lift)', nuanceNote: 'تفاوت واژگانی معروف US و UK.', exampleEn: 'Take the elevator to floor 3.', exampleFa: 'با آسانسور برو طبقه ۳.', category: 'مکان‌ها'),
      const WordInfo(word: 'subway', ipaUs: '/ˈsʌbweɪ/', ipaUk: '/ˈsʌbweɪ/', persianMeaning: 'مترو (در بریتانیایی: underground)', nuanceNote: 'در لندن به آن Tube یا Underground می‌گویند.', exampleEn: 'I take the subway to class.', exampleFa: 'با مترو میرم کلاس.', category: 'حمل‌ونقل'),
      const WordInfo(word: 'really', ipaUs: '/ˈrɪəli/', ipaUk: '/ˈrɪəli/', persianMeaning: 'واقعاً / خیلی', nuanceNote: 'قبل از like به جای very می‌آید.', exampleEn: 'I really like it.', exampleFa: 'خیلی دوستش دارم.', category: 'احساسات'),
      const WordInfo(word: 'decision', ipaUs: '/dɪˈsɪʒən/', ipaUk: '/dɪˈsɪʒən/', persianMeaning: 'تصمیم', nuanceNote: 'همیشه با make می‌آید نه do.', exampleEn: 'Make a decision today.', exampleFa: 'امروز تصمیم بگیر.', category: 'کار و تحصیل'),
      const WordInfo(word: 'deadline', ipaUs: '/ˈdedlaɪn/', ipaUk: '/ˈdedlaɪn/', persianMeaning: 'مهلت نهایی', nuanceNote: 'meet a deadline = به موقع رساندن.', exampleEn: 'The deadline is Friday.', exampleFa: 'مهلت جمعه است.', category: 'دانشگاه'),
      const WordInfo(word: 'receipt', ipaUs: '/rɪˈsiːt/', ipaUk: '/rɪˈsiːt/', persianMeaning: 'رسید خرید', nuanceNote: 'حرف p تلفظ نمی‌شود.', exampleEn: 'Can I have the receipt?', exampleFa: 'رسید رو میدید؟', category: 'خرید'),
      const WordInfo(word: 'afford', ipaUs: '/əˈfɔːrd/', ipaUk: '/əˈfɔːd/', persianMeaning: 'توان مالی داشتن', nuanceNote: 'معمولاً با can می‌آید.', exampleEn: "I can't afford it.", exampleFa: 'توان خریدش رو ندارم.', category: 'خرید'),
    ];

    final rawVocab = [
      ('hello', 'سلام', 'شروع مکالمه'), ('thanks', 'ممنون', 'ادب'), ('please', 'لطفاً', 'ادب'),
      ('sorry', 'ببخشید / متاسفم', 'ادب'), ('excuse', 'ببخشید (جلب توجه)', 'ادب'), ('morning', 'صبح', 'زمان'),
      ('afternoon', 'بعدازظهر', 'زمان'), ('evening', 'عصر', 'زمان'), ('night', 'شب', 'زمان'),
      ('today', 'امروز', 'زمان'), ('tomorrow', 'فردا', 'زمان'), ('yesterday', 'دیروز', 'زمان'),
      ('week', 'هفته', 'زمان'), ('month', 'ماه', 'زمان'), ('year', 'سال', 'زمان'),
      ('hour', 'ساعت', 'زمان'), ('minute', 'دقیقه', 'زمان'), ('early', 'زود', 'زمان'),
      ('late', 'دیر', 'زمان'), ('always', 'همیشه', 'قید'), ('usually', 'معمولاً', 'قید'),
      ('sometimes', 'گاهی', 'قید'), ('never', 'هرگز', 'قید'), ('already', 'قبلاً / از پیش', 'قید'),
      ('still', 'هنوز', 'قید'), ('again', 'دوباره', 'قید'), ('soon', 'به‌زودی', 'قید'),
      ('campus', 'محوطه دانشگاه', 'دانشگاه'), ('library', 'کتابخانه', 'دانشگاه'), ('professor', 'استاد', 'دانشگاه'),
      ('lecture', 'سخنرانی / کلاس درسی', 'دانشگاه'), ('assignment', 'تکلیف', 'دانشگاه'), ('exam', 'امتحان', 'دانشگاه'),
      ('grade', 'نمره / پایه', 'دانشگاه'), ('major', 'رشته تحصیلی', 'دانشگاه'), ('semester', 'ترم تحصیلی', 'دانشگاه'),
      ('notebook', 'دفترچه', 'دانشگاه'), ('laptop', 'لپ‌تاپ', 'تکنولوژی'), ('password', 'رمز عبور', 'تکنولوژی'),
      ('wifi', 'وای‌فای', 'تکنولوژی'), ('download', 'دانلود کردن', 'تکنولوژی'), ('upload', 'آپلود کردن', 'تکنولوژی'),
      ('message', 'پیام', 'تکنولوژی'), ('screen', 'صفحه نمایش', 'تکنولوژی'), ('battery', 'باتری', 'تکنولوژی'),
      ('coffee', 'قهوه', 'غذا و کافه'), ('tea', 'چای', 'غذا و کافه'), ('water', 'آب', 'غذا و کافه'),
      ('breakfast', 'صبحانه', 'غذا و کافه'), ('lunch', 'ناهار', 'غذا و کافه'), ('dinner', 'شام', 'غذا و کافه'),
      ('sugar', 'شکر', 'غذا و کافه'), ('milk', 'شیر', 'غذا و کافه'), ('bread', 'نان', 'غذا و کافه'),
      ('hungry', 'گرسنه', 'غذا و کافه'), ('thirsty', 'تشنه', 'غذا و کافه'), ('delicious', 'خوشمزه', 'غذا و کافه'),
      ('bill', 'صورت‌حساب', 'خرید'), ('price', 'قیمت', 'خرید'), ('cheap', 'ارزان', 'خرید'),
      ('expensive', 'گران', 'خرید'), ('discount', 'تخفیف', 'خرید'), ('cash', 'پول نقد', 'خرید'),
      ('card', 'کارت بانکی', 'خرید'), ('store', 'فروشگاه', 'خرید'), ('size', 'اندازه', 'خرید'),
      ('station', 'ایستگاه', 'حمل‌ونقل'), ('bus', 'اتوبوس', 'حمل‌ونقل'), ('train', 'قطار', 'حمل‌ونقل'),
      ('ticket', 'بلیط', 'حمل‌ونقل'), ('airport', 'فرودگاه', 'حمل‌ونقل'), ('flight', 'پرواز', 'حمل‌ونقل'),
      ('commute', 'رفت‌وآمد روزانه', 'حمل‌ونقل'), ('traffic', 'ترافیک', 'حمل‌ونقل'), ('straight', 'مستقیم', 'مسیر'),
      ('left', 'چپ', 'مسیر'), ('right', 'راست / درست', 'مسیر'), ('near', 'نزدیک', 'مسیر'),
      ('far', 'دور', 'مسیر'), ('corner', 'گوشه / سر کوچه', 'مسیر'), ('block', 'بلوک / کوچه', 'مسیر'),
      ('friend', 'دوست', 'روابط'), ('family', 'خانواده', 'روابط'), ('partner', 'همکار / پارتنر', 'روابط'),
      ('neighbor', 'همسایه', 'روابط'), ('help', 'کمک کردن', 'افعال'), ('need', 'نیاز داشتن', 'افعال'),
      ('want', 'خواستن', 'افعال'), ('like', 'دوست داشتن', 'افعال'), ('love', 'عاشق بودن', 'افعال'),
      ('prefer', 'ترجیح دادن', 'افعال'), ('understand', 'فهمیدن', 'افعال'), ('explain', 'توضیح دادن', 'افعال'),
      ('remember', 'به یاد آوردن', 'افعال'), ('forget', 'فراموش کردن', 'افعال'), ('learn', 'یاد گرفتن', 'افعال'),
      ('practice', 'تمرین کردن', 'افعال'), ('improve', 'بهبود دادن', 'افعال'), ('repeat', 'تکرار کردن', 'افعال'),
      ('listen', 'گوش دادن', 'افعال'), ('speak', 'صحبت کردن', 'افعال'), ('read', 'خواندن', 'افعال'),
      ('write', 'نوشتن', 'افعال'), ('think', 'فکر کردن', 'افعال'), ('believe', 'باور داشتن', 'افعال'),
      ('agree', 'موافق بودن', 'افعال'), ('decide', 'تصمیم گرفتن', 'افعال'), ('choose', 'انتخاب کردن', 'افعال'),
      ('try', 'تلاش کردن', 'افعال'), ('finish', 'تمام کردن', 'افعال'), ('start', 'شروع کردن', 'افعال'),
      ('continue', 'ادامه دادن', 'افعال'), ('wait', 'صبر کردن', 'افعال'), ('stay', 'ماندن', 'افعال'),
      ('leave', 'ترک کردن', 'افعال'), ('arrive', 'رسیدن', 'افعال'), ('return', 'برگشتن', 'افعال'),
      ('borrow', 'قرض گرفتن', 'افعال'), ('lend', 'قرض دادن', 'افعال'), ('pay', 'پرداخت کردن', 'افعال'),
      ('spend', 'خرج کردن / وقت گذراندن', 'افعال'), ('save', 'پس‌انداز / ذخیره کردن', 'افعال'), ('check', 'بررسی کردن', 'افعال'),
      ('fix', 'تعمیر / حل کردن', 'افعال'), ('problem', 'مشکل', 'کار و تحصیل'), ('solution', 'راه‌حل', 'کار و تحصیل'),
      ('idea', 'ایده', 'کار و تحصیل'), ('goal', 'هدف', 'کار و تحصیل'), ('plan', 'برنامه', 'کار و تحصیل'),
      ('experience', 'تجربه', 'کار و تحصیل'), ('skill', 'مهارت', 'کار و تحصیل'), ('interview', 'مصاحبه', 'کار و تحصیل'),
      ('resume', 'رزومه', 'کار و تحصیل'), ('salary', 'حقوق', 'کار و تحصیل'), ('meeting', 'جلسه', 'کار و تحصیل'),
      ('tired', 'خسته', 'حس و حال'), ('excited', 'هیجان‌زده', 'حس و حال'), ('nervous', 'مضطرب', 'حس و حال'),
      ('confident', 'با اعتمادبه‌نفس', 'حس و حال'), ('relaxed', 'آرام', 'حس و حال'), ('busy', 'مشغول / پرکار', 'حس و حال'),
      ('free', 'آزاد / رایگان', 'حس و حال'), ('important', 'مهم', 'صفات'), ('necessary', 'لازم', 'صفات'),
      ('possible', 'ممکن', 'صفات'), ('different', 'متفاوت', 'صفات'), ('similar', 'شبیه', 'صفات'),
      ('simple', 'ساده', 'صفات'), ('difficult', 'سخت', 'صفات'), ('clear', 'واضح', 'صفات'),
      ('natural', 'طبیعی', 'صفات'), ('actually', 'راستش / در واقع', 'مکالمه'), ('maybe', 'شاید', 'مکالمه'),
      ('probably', 'احتمالاً', 'مکالمه'), ('definitely', 'قطعاً', 'مکالمه'), ('especially', 'به‌خصوص', 'مکالمه'),
      ('however', 'با این حال', 'ربط'), ('because', 'چون / به دلیل', 'ربط'), ('although', 'اگرچه', 'ربط'),
      ('therefore', 'بنابراین', 'ربط'), ('instead', 'به جایش', 'ربط'), ('between', 'بین', 'حروف اضافه'),
      ('during', 'در طول', 'حروف اضافه'), ('without', 'بدون', 'حروف اضافه'), ('before', 'قبل از', 'حروف اضافه'),
      ('after', 'بعد از', 'حروف اضافه'),
    ];

    final map = <String, WordInfo>{for (final w in core) w.word: w};
    for (final item in rawVocab) {
      map.putIfAbsent(
        item.$1,
        () => WordInfo(
          word: item.$1,
          ipaUs: '/${item.$1}/',
          ipaUk: '/${item.$1}/',
          persianMeaning: item.$2,
          nuanceNote: 'واژه پربسامد دسته ${item.$3}',
          exampleEn: 'I use "${item.$1}" in daily English.',
          exampleFa: 'من از کلمه ${item.$1} در انگلیسی روزمره استفاده می‌کنم.',
          category: item.$3,
        ),
      );
    }
    return map;
  }

  static final List<LessonItem> lessons = _build144Lessons();

  static List<LessonItem> _build144Lessons() {
    final themes = [
      ('کافه و نوشیدنی', 'A0', 'Can I grab an iced coffee?', 'Can I have an iced coffee, please?', 'می‌تونم یک قهوه یخ‌دار بگیرم؟', 'درخواست مودبانه با Can I', 'برای درخواست محترمانه در کافه و فروشگاه از Can I یا Could I استفاده می‌کنیم.', 'Can I have a small tea, please?'),
      ('معرفی خود و رشته', 'A0', 'What is your major?', 'What is your major?', 'رشته تحصیلی‌ات چیه؟', 'فعل to be (am/is/are)', 'برای معرفی اسم، شغل و رشته از am/is/are استفاده کن و فعل اضافه نگذار.', 'My major is engineering.'),
      ('کلاس و کتابخانه', 'A1', 'I really like this class.', 'I really like this class.', 'این کلاس رو خیلی دوست دارم.', 'قید شدت really به جای very', 'قبل از فعل‌هایی مثل like و love هرگز very نگذار؛ همیشه بگو really.', 'She really likes the morning lecture.'),
      ('ساعت و برنامه روزانه', 'A1', 'I have a tight schedule.', 'I have a tight schedule.', 'برنامه‌ام خیلی فشرده است.', 'زمان حال ساده (Simple Present)', 'برای کارهای روزمره از حال ساده استفاده می‌کنیم و بعد از he/she/it به فعل s می‌دهیم.', 'He studies at the library every Tuesday.'),
      ('آدرس و مترو', 'A1', 'Take the subway two stops.', 'Take the underground two stops.', 'دو ایستگاه با مترو برو.', 'جملات امری برای مسیر', 'برای آدرس دادن جمله را مستقیم با فعل ساده شروع کن: Go straight / Turn left.', 'Go straight for two blocks, then turn left.'),
      ('خرید و قیمت', 'A1', "I can't afford it right now.", "I can't afford it right now.", 'الان توان خریدش رو ندارم.', 'کاربرد can و cannot', 'بعد از can همیشه فعل ساده بدون to می‌آید.', 'Can I pay by card?'),
      ('قرار و زمان‌بندی', 'A1+', 'Are you gonna join us?', 'Are you going to join us?', 'قراره به ما ملحق بشی؟', 'برنامه آینده با going to', 'برای برنامه‌های از پیش تعیین‌شده از going to استفاده کن (در گفتار سریع US: gonna).', 'We are going to finish on Friday.'),
      ('تکلیف و مهلت', 'A1+', 'We need to make a decision.', 'We need to make a decision.', 'باید تصمیم بگیریم.', 'همایندهای make در برابر do', 'تصمیم گرفتن (make a decision) و اشتباه کردن (make a mistake) با make می‌آیند.', 'Did you make a mistake?'),
      ('خوابگاه و آپارتمان', 'A2', 'My apartment has an elevator.', 'My flat has a lift.', 'آپارتمانم آسانسور دارد.', 'تفاوت واژگان US و UK', 'در آمریکایی apartment/elevator و در بریتانیایی flat/lift به کار می‌رود.', 'The lift is out of order today.'),
      ('تلفن و پشتیبانی', 'A2', 'The Wi-Fi keeps disconnecting.', 'The Wi-Fi keeps disconnecting.', 'وای‌فای مدام قطع میشه.', 'فعل keep + ing', 'برای بیان اتفاقی که مدام تکرار می‌شود و آزاردهنده است از keep + verb-ing استفاده می‌کنیم.', 'It keeps crashing every hour.'),
      ('تجربه گذشته', 'A2', 'I worked on a small team.', 'I worked on a small team.', 'توی یک تیم کوچک کار کردم.', 'گذشته ساده (Simple Past)', 'برای کارهای تمام‌شده در گذشته از شکل گذشته فعل (worked / went / made) استفاده کن.', 'Yesterday I went to the campus.'),
      ('مصاحبه و هدف', 'A2+', 'I have gotten better at speaking.', 'I have got better at speaking.', 'در صحبت کردن بهتر شده‌ام.', 'حال کامل (Present Perfect)', 'برای پیشرفتی که از گذشته شروع شده و الان اثرش هست از have/has + p.p استفاده کن.', 'I have learned over 200 phrases.'),
      ('بیان عقیده و استدلال', 'B1', 'From my perspective, consistency matters most.', 'In my view, consistency matters most.', 'از دید من، استمرار از همه مهم‌تر است.', 'ساختارهای بیان نظر (B1)', 'برای بیان نظر حرفه‌ای به جای I think ساده از From my perspective یا In my view استفاده کن.', 'I strongly believe practice builds confidence.'),
      ('شرطی‌های واقعی و فرضی', 'B1+', 'If I had more time, I would practice daily.', 'If I had more time, I would practise daily.', 'اگر وقت بیشتری داشتم، هر روز تمرین می‌کردم.', 'جملات شرطی نوع دوم (Second Conditional)', 'برای موقعیت‌های فرضی حال از If + گذشته ساده ... would + فعل ساده استفاده کن.', 'If you practiced daily, you would speak faster.'),
      ('مجهول و ایمیل اداری', 'B2', 'The report was submitted before the deadline.', 'The report was submitted prior to the deadline.', 'گزارش قبل از مهلت نهایی ارسال شد.', 'ساختار مجهول (Passive Voice)', 'وقتی عمل مهم‌تر از انجام‌دهنده است از was/were + p.p استفاده کن.', 'Your application is being reviewed right now.'),
      ('بحث تحلیلی و مقایسه', 'B2+', 'Although the schedule is tight, results are clear.', 'Despite the tight schedule, results are clear.', 'اگرچه برنامه فشرده است، نتایج مشخص‌اند.', 'کلمات ربط متضاد (Although vs Despite)', 'بعد از Although جمله کامل می‌آید، اما بعد از Despite اسم یا عبارت اسمی می‌آوریم.', 'Despite the noise, he stayed focused.'),
      ('مذاکره و متقاعدسازی', 'C1', 'Would you be open to reconsidering the timeline?', 'Might you consider revisiting the timeline?', 'آیا مایلید در زمان‌بندی تجدیدنظر کنید؟', 'ساختارهای دیپلماتیک و محترمانه (C1)', 'در سطح C1 برای درخواست حساس به جای پرسش مستقیم از Would you be open to + ing استفاده می‌شود.', 'We could explore a more flexible arrangement.'),
      ('ارائه تخصصی و جمع‌بندی', 'C1', 'To put it concisely, the data supports our hypothesis.', 'In essence, the evidence backs our hypothesis.', 'به‌طور خلاصه، داده‌ها فرضیه ما را تایید می‌کنند.', 'واژگان آکادمیک و جمع‌بندی (C1)', 'در ارائه‌های تخصصی از عبارات To put it concisely و In essence برای نتیجه‌گیری دقیق استفاده کن.', 'This trend underscores the need for adaptation.'),
    ];

    final result = <LessonItem>[];
    for (int i = 0; i < 144; i++) {
      final t = themes[i % themes.length];
      final week = (i ~/ 4) + 1;
      final dayInWeek = (i % 4) + 1;
      final lessonNum = i + 1;

      result.add(LessonItem(
        id: 'lesson_${lessonNum.toString().padLeft(2, '0')}',
        order: lessonNum,
        titleFa: 'درس $lessonNum (هفته $week - روز $dayInWeek): ${t.$1}',
        level: t.$2,
        topicFa: t.$1,
        vocabPreview: [
          VocabPreviewItem(enUs: t.$3, enUk: t.$4, fa: t.$5, exampleEn: t.$3, tipFa: 'عبارت کلیدی این جلسه'),
          VocabPreviewItem(enUs: t.$8, enUk: t.$8, fa: 'جمله نمونه کاربردی دوم', exampleEn: t.$8, tipFa: t.$6),
          const VocabPreviewItem(enUs: 'Actually, I agree.', enUk: 'Actually, I agree.', fa: 'راستش، موافقم.', exampleEn: 'Actually, I agree with you.', tipFa: 'بدون am قبل از agree'),
          const VocabPreviewItem(enUs: 'tight schedule', enUk: 'tight schedule', fa: 'برنامه زمانی فشرده', exampleEn: 'I have a tight schedule.', tipFa: 'تلفظ US: اسکشول / UK: شجول'),
        ],
        grammarTitleFa: t.$6,
        grammarExplainFa: t.$7,
        grammarExampleEn: t.$8,
        lines: [
          DialogueLine(speaker: 'Alex', enUs: 'Hey! Good to see you. How is your week going?', enUk: 'Hi! Lovely to see you. How is your week going?', fa: 'سلام! خوشحالم می‌بینمت. هفته‌ات چطور پیش میره؟'),
          DialogueLine(speaker: 'You', enUs: 'Pretty busy! ${t.$3}', enUk: 'Quite busy! ${t.$4}', fa: 'خیلی شلوغه! ${t.$5}', connectedSpeechTip: 'روی پیوستگی کلمات کلیدی تمرکز کن.'),
          DialogueLine(speaker: 'Alex', enUs: 'Got it. ${t.$8}', enUk: 'Right. ${t.$8}', fa: 'گرفتم. نکته جالبیه.'),
          const DialogueLine(speaker: 'You', enUs: 'Actually, I really like practicing every week.', enUk: 'Actually, I really like practising every week.', fa: 'راستش، تمرین هفتگی رو خیلی دوست دارم.'),
          const DialogueLine(speaker: 'Alex', enUs: 'That makes sense. Keep going!', enUk: 'That makes sense. Keep going!', fa: 'کاملاً منطقیه. ادامه بده!'),
          const DialogueLine(speaker: 'You', enUs: 'Thanks! See you on Tuesday.', enUk: 'Cheers! See you on Tuesday.', fa: 'ممنون! سه‌شنبه می‌بینمت.'),
        ],
        storyEnUs: [
          'In week $week, Ali focuses on ${t.$1} during his commute.',
          t.$3,
          t.$8,
          'He writes down new phrases in his personal notebook.',
          'By practicing four core days a week, speaking feels natural.',
        ],
        storyEnUk: [
          'In week $week, Ali focuses on ${t.$1} during his commute.',
          t.$4,
          t.$8,
          'He notes down new phrases in his personal notebook.',
          'By practising four core days a week, speaking feels natural.',
        ],
        storyFa: [
          'در هفته $week، علی در مسیر رفت‌وآمد روی ${t.$1} تمرکز می‌کند.',
          t.$5,
          'جمله تمرینی اصلی این هفته در موقعیت واقعی.',
          'او عبارت‌های تازه را در دفترچه شخصی خودش یادداشت می‌کند.',
          'با تمرین ۴ روز اصلی در هفته، صحبت‌کردن طبیعی‌تر می‌شود.',
        ],
        registerVariant: RegisterVariant(
          formalEn: 'Could you please assist me with this? (${t.$4})',
          neutralEn: t.$4,
          casualEn: t.$3,
          meaningFa: 'تفاوت لحن رسمی، روزمره و محاوره‌ای برای ${t.$1}',
        ),
        puzzleSets: [
          t.$3.split(' '),
          t.$8.split(' '),
          ['Actually,', 'I', 'really', 'like', 'this', 'lesson.'],
        ],
        puzzleAnswers: [
          t.$3,
          t.$8,
          'Actually, I really like this lesson.',
        ],
        dictationSentences: [
          t.$3,
          t.$8,
          'I really like practicing every week.',
          'We need to make a decision today.',
          'Actually, I agree with your idea.',
          'See you on Tuesday morning.',
        ],
        gateExam: [
          GateQuestion(promptFa: '۱. صوت را بشنو؛ معادل فارسی عبارت «${t.$3}» چیست؟', audioEn: t.$3, options: [t.$5, 'ساعت چند است؟', 'من دیروز رفتم'], correctIndex: 0),
          GateQuestion(promptFa: '۲. جمله کلیدی گرامر «${t.$6}» کدام است؟', audioEn: t.$8, options: ['I am agree with this.', t.$8, 'She very like coffee.'], correctIndex: 1),
          GateQuestion(promptFa: '۳. اگر بخواهی در مکالمه ${t.$1} لحن رسمی‌تری داشته باشی کدام را می‌گویی؟', options: ['Give me that!', 'Could you please assist me with this? (${t.$4})', 'No way!'], correctIndex: 1),
          GateQuestion(promptFa: '۴. در داستان این درس، دلیل پیشرفت زبان‌آموز چه بوده است؟', options: ['ترجمه کلمه‌به‌کلمه', 'تمرین منظم ۴ روز اصلی در هفته و یادداشت عبارات', 'حذف مرورهای هفتگی'], correctIndex: 1),
          GateQuestion(promptFa: '۵. کدام نکته با موضوع «${t.$6}» هم‌خوانی دارد؟', options: [t.$7, 'استفاده از very قبل از like', 'حذف کامل فعل در جمله'], correctIndex: 0),
        ],
        srsSeeds: [
          SrsSeed(
            id: 'l${lessonNum}_1',
            frontEn: t.$3,
            backFa: t.$5,
            exampleEn: t.$3,
            clozeEn: t.$3.replaceFirst(t.$3.split(' ').last, '___'),
            clozeAnswer: t.$3.split(' ').last.replaceAll(RegExp(r'[^a-zA-Z]'), ''),
            collocationNote: t.$6,
          ),
          SrsSeed(
            id: 'l${lessonNum}_2',
            frontEn: t.$8,
            backFa: 'عبارت کاربردی درس $lessonNum',
            exampleEn: t.$8,
            clozeEn: t.$8.replaceFirst(t.$8.split(' ').last, '___'),
            clozeAnswer: t.$8.split(' ').last.replaceAll(RegExp(r'[^a-zA-Z]'), ''),
            collocationNote: t.$1,
          ),
        ],
      ));
    }
    return result;
  }

  static final List<RoleplayScenario> scenarios = [
    const RoleplayScenario(
      id: 'cafe', titleFa: 'سفارش در کافه دانشگاه', settingFa: 'سفارش نوشیدنی بدون شکر و گرفتن رسید', level: 'A1',
      steps: [
        RoleplayStep(botEn: 'Hey! Welcome to Campus Coffee. What can I get you?', botFa: 'سلام! چی برات بیارم؟', hint1Fa: 'بگو یک لاته یخ‌دار می‌خواهم.', hint2Keywords: 'grab / iced latte', hint3FullEn: 'Can I grab an iced latte, please?', acceptedKeywords: ['latte', 'coffee', 'tea', 'iced']),
        RoleplayStep(botEn: 'Sure! What size would you like, and any sugar?', botFa: 'حتماً! چه سایزی و با شکر؟', hint1Fa: 'بگو متوسط بدون شکر.', hint2Keywords: 'medium / without sugar', hint3FullEn: 'Medium, without sugar please.', acceptedKeywords: ['small', 'medium', 'large', 'no', 'without', 'sugar']),
        RoleplayStep(botEn: 'Got it. Would you like a receipt with that?', botFa: 'گرفتم. رسید هم می‌خوای؟', hint1Fa: 'بگو بله لطفاً.', hint2Keywords: 'yes / receipt', hint3FullEn: 'Yes, can I have a receipt?', acceptedKeywords: ['yes', 'no', 'receipt', 'please']),
      ],
    ),
    const RoleplayScenario(
      id: 'office_hours', titleFa: 'گفت‌وگو با استاد درباره پروژه', settingFa: 'پرسیدن مهلت تحویل و موضوع پروژه', level: 'A2',
      steps: [
        RoleplayStep(botEn: 'Come in! How is your assignment going?', botFa: 'بفرما تو! تکلیفت چطور پیش میره؟', hint1Fa: 'بگو خیلی کلاس رو دوست دارم ولی یه سؤال دارم.', hint2Keywords: 'really like / question', hint3FullEn: 'I really like the class, but I have a question.', acceptedKeywords: ['like', 'question', 'good', 'busy']),
        RoleplayStep(botEn: 'Sure, go ahead. What would you like to ask?', botFa: 'حتماً، بفرما. چه سؤالی داری؟', hint1Fa: 'بپرس مهلت نهایی کی هست.', hint2Keywords: 'when / deadline', hint3FullEn: 'When is the project deadline?', acceptedKeywords: ['when', 'deadline', 'friday', 'project']),
      ],
    ),
    const RoleplayScenario(
      id: 'commute', titleFa: 'آدرس‌پرسیدن و مترو در شهر', settingFa: 'پیدا کردن نزدیک‌ترین ایستگاه', level: 'A1+',
      steps: [
        RoleplayStep(botEn: 'Yes? Can I help you find a place?', botFa: 'بله؟ کمکی برای پیدا کردن جایی لازم دارید؟', hint1Fa: 'بپرس ایستگاه مترو کجاست.', hint2Keywords: 'where / subway / station', hint3FullEn: 'Excuse me, how do I get to the subway station?', acceptedKeywords: ['subway', 'station', 'underground', 'where', 'get']),
        RoleplayStep(botEn: 'Go straight for two blocks and turn left. Do you have a ticket?', botFa: 'دو کوچه مستقیم برو و بپیچ چپ. بلیط داری؟', hint1Fa: 'بگو نه، از کجا بخرم؟', hint2Keywords: 'no / buy / ticket', hint3FullEn: 'No, where can I buy a ticket?', acceptedKeywords: ['no', 'yes', 'ticket', 'buy', 'card']),
      ],
    ),
    const RoleplayScenario(
      id: 'dorm_wifi', titleFa: 'گزارش مشکل اینترنت در خوابگاه', settingFa: 'حل مشکل قطع‌شدن وای‌فای', level: 'A2',
      steps: [
        RoleplayStep(botEn: 'Hello, dorm support desk. What seems to be the problem?', botFa: 'سلام، پشتیبانی خوابگاه. مشکل چیه؟', hint1Fa: 'بگو وای‌فای مدام قطع میشه.', hint2Keywords: 'wifi / keeps disconnecting', hint3FullEn: 'The Wi-Fi keeps disconnecting in my room.', acceptedKeywords: ['wifi', 'internet', 'disconnecting', 'problem', 'slow']),
        RoleplayStep(botEn: 'I see. When did this start, and what is your room number?', botFa: 'متوجهم. از کی شروع شد و شماره اتاقت چنده؟', hint1Fa: 'بگو از دیروز، اتاق ۲۱۰.', hint2Keywords: 'yesterday / room', hint3FullEn: 'It started yesterday. My room is 210.', acceptedKeywords: ['yesterday', 'today', 'room', '210']),
      ],
    ),
    const RoleplayScenario(
      id: 'interview', titleFa: 'معرفی خود در مصاحبه کارآموزی', settingFa: 'صحبت درباره رشته و توانایی‌ها', level: 'B1',
      steps: [
        RoleplayStep(botEn: 'Thanks for coming in! Tell me a bit about your major and background.', botFa: 'ممنون که اومدی! کمی درباره رشته‌ات و پیشینه‌ات بگو.', hint1Fa: 'بگو رشته‌ام مهندسیه و توی یک تیم کوچک کار کردم.', hint2Keywords: 'major / worked / team', hint3FullEn: 'My major is computer engineering and I worked on a small team.', acceptedKeywords: ['major', 'worked', 'team', 'engineering', 'student']),
        RoleplayStep(botEn: 'Great! What is your biggest goal for the next few months?', botFa: 'عالیه! بزرگ‌ترین هدفت برای چند ماه آینده چیه؟', hint1Fa: 'بگو می‌خوام مهارت‌هام رو بهتر کنم.', hint2Keywords: 'improve / skills / learn', hint3FullEn: 'I want to improve my skills and learn fast.', acceptedKeywords: ['improve', 'learn', 'goal', 'skills', 'grow']),
      ],
    ),
  ];

  static const List<Map<String, String>> irregularVerbs = [
    {'base': 'go', 'past': 'went', 'pp': 'gone', 'fa': 'رفتن'},
    {'base': 'make', 'past': 'made', 'pp': 'made', 'fa': 'ساختن / تصمیم گرفتن'},
    {'base': 'take', 'past': 'took', 'pp': 'taken', 'fa': 'گرفتن / بردن'},
    {'base': 'get', 'past': 'got', 'pp': 'gotten / got', 'fa': 'به دست آوردن (US: gotten / UK: got)'},
    {'base': 'see', 'past': 'saw', 'pp': 'seen', 'fa': 'دیدن'},
    {'base': 'speak', 'past': 'spoke', 'pp': 'spoken', 'fa': 'صحبت کردن'},
    {'base': 'write', 'past': 'wrote', 'pp': 'written', 'fa': 'نوشتن'},
    {'base': 'know', 'past': 'knew', 'pp': 'known', 'fa': 'دانستن'},
  ];
}
