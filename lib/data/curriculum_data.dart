import '../models/lesson_models.dart';

class CurriculumData {
  static final Map<String, WordInfo> dictionary = {
    'gonna': const WordInfo(
      word: 'gonna', ipa: '/ˈɡʌnə/', persianMeaning: 'قصد دارم / می‌خواهم (محاوره‌ای)',
      nuanceNote: 'شکل گفتاری going to در مکالمه؛ در ایمیل رسمی ننویسید.',
      exampleEn: 'What are you gonna get?', exampleFa: 'چی قراره بگیری؟',
    ),
    'grab': const WordInfo(
      word: 'grab', ipa: '/ɡræb/', persianMeaning: 'سریع گرفتن / خوردن',
      nuanceNote: 'بسیار طبیعی‌تر از buy در سفارش کافه و غذا.',
      exampleEn: "Let's grab a coffee.", exampleFa: 'بیا یه قهوه بگیریم.',
    ),
    'iced': const WordInfo(
      word: 'iced', ipa: '/aɪst/', persianMeaning: 'یخ‌دار',
      nuanceNote: 'برای نوشیدنی‌های سرد به جای cold می‌گوییم iced.',
      exampleEn: 'An iced latte, please.', exampleFa: 'لطفاً یک لاته یخ‌دار.',
    ),
    'campus': const WordInfo(
      word: 'campus', ipa: '/ˈkæmpəs/', persianMeaning: 'محوطه دانشگاه',
      nuanceNote: 'شامل ساختمان‌ها و فضای دانشگاه است.',
      exampleEn: 'Are you on campus today?', exampleFa: 'امروز توی دانشگاهی؟',
    ),
    'deadline': const WordInfo(
      word: 'deadline', ipa: '/ˈdedlaɪn/', persianMeaning: 'مهلت نهایی',
      nuanceNote: 'همایند رایج: meet a deadline / miss a deadline.',
      exampleEn: 'The deadline is Friday.', exampleFa: 'مهلت نهایی جمعه است.',
    ),
    'really': const WordInfo(
      word: 'really', ipa: '/ˈrɪəli/', persianMeaning: 'واقعاً / خیلی',
      nuanceNote: 'قبل از فعل‌های like/love به جای very از really استفاده کن.',
      exampleEn: 'I really like this class.', exampleFa: 'این کلاس رو خیلی دوست دارم.',
    ),
    'major': const WordInfo(
      word: 'major', ipa: '/ˈmeɪdʒər/', persianMeaning: 'رشته تحصیلی',
      nuanceNote: 'در محیط دانشگاهی به جای field می‌پرسند What is your major?',
      exampleEn: 'My major is engineering.', exampleFa: 'رشته من مهندسی است.',
    ),
    'straight': const WordInfo(
      word: 'straight', ipa: '/streɪt/', persianMeaning: 'مستقیم',
      nuanceNote: 'go straight ahead یعنی مستقیم برو جلو.',
      exampleEn: 'Go straight for two blocks.', exampleFa: 'دو کوچه مستقیم برو.',
    ),
    'decision': const WordInfo(
      word: 'decision', ipa: '/dɪˈsɪʒən/', persianMeaning: 'تصمیم',
      nuanceNote: 'همیشه با make می‌آید: make a decision (نه do).',
      exampleEn: 'We need to make a decision.', exampleFa: 'باید تصمیم بگیریم.',
    ),
    'afford': const WordInfo(
      word: 'afford', ipa: '/əˈfɔːrd/', persianMeaning: 'از عهده هزینه برآمدن',
      nuanceNote: 'معمولاً با can می‌آید.',
      exampleEn: "I can't afford it right now.", exampleFa: 'الان توان خریدش رو ندارم.',
    ),
    'actually': const WordInfo(
      word: 'actually', ipa: '/ˈæktʃuəli/', persianMeaning: 'در واقع / راستش',
      nuanceNote: 'برای اصلاح مودبانه حرف یا دادن توضیح واقعی.',
      exampleEn: 'Actually, I prefer tea.', exampleFa: 'راستش من چای رو ترجیح میدم.',
    ),
    'commute': const WordInfo(
      word: 'commute', ipa: '/kəˈmjuːt/', persianMeaning: 'رفت‌وآمد روزانه',
      nuanceNote: 'مسیر همیشگی خانه تا دانشگاه یا محل کار.',
      exampleEn: 'My morning commute takes 40 minutes.', exampleFa: 'مسیر صبحم ۴۰ دقیقه طول می‌کشه.',
    ),
    'schedule': const WordInfo(
      word: 'schedule', ipa: '/ˈskedʒuːl/', persianMeaning: 'برنامه زمانی',
      nuanceNote: 'در بریتانیایی /ˈʃedjuːl/ تلفظ می‌شود.',
      exampleEn: 'I have a tight schedule today.', exampleFa: 'امروز برنامه‌ام خیلی پره.',
    ),
    'assignment': const WordInfo(
      word: 'assignment', ipa: '/əˈsaɪnmənt/', persianMeaning: 'تکلیف درسی',
      nuanceNote: 'در دانشگاه به تکالیف و پروژه‌ها می‌گویند.',
      exampleEn: 'Did you finish the assignment?', exampleFa: 'تکلیف رو تموم کردی؟',
    ),
    'library': const WordInfo(
      word: 'library', ipa: '/ˈlaɪbrəri/', persianMeaning: 'کتابخانه',
      nuanceNote: 'دقت کن r اول هم تلفظ می‌شود.',
      exampleEn: "Let's study at the library.", exampleFa: 'بیا توی کتابخونه درس بخونیم.',
    ),
    'receipt': const WordInfo(
      word: 'receipt', ipa: '/rɪˈsiːt/', persianMeaning: 'رسید خرید',
      nuanceNote: 'حرف p در این کلمه خوانده نمی‌شود!',
      exampleEn: 'Can I have the receipt?', exampleFa: 'میشه رسید رو بدید؟',
    ),
  };

  static final List<LessonItem> lessons = _buildLessons();

  static List<LessonItem> _buildLessons() {
    final specs = [
      (
        id: 'lesson_01', order: 1, title: 'درس ۱: سفارش قهوه و گفتار متصل', level: 'A1', topic: 'کافه دانشگاه',
        lines: [
          const DialogueLine(speaker: 'Barista', en: 'Hey! Good morning. What are you gonna get today?', fa: 'سلام! صبح بخیر. امروز چی سفارش میدی؟', connectedSpeechTip: 'going to در گفتار سریع به gonna تبدیل می‌شود.'),
          const DialogueLine(speaker: 'Student', en: 'Morning! Can I grab an iced latte, please?', fa: 'صبح بخیر! می‌تونم یک لاته یخ‌دار بگیرم؟', connectedSpeechTip: 'Can I به صورت پیوسته /kənaɪ/ شنیده می‌شود.'),
          const DialogueLine(speaker: 'Barista', en: 'Sure. Small, medium, or large?', fa: 'حتماً. کوچک، متوسط یا بزرگ؟'),
          const DialogueLine(speaker: 'Student', en: 'Medium, please. And no sugar.', fa: 'متوسط لطفاً. و بدون شکر.'),
          const DialogueLine(speaker: 'Barista', en: 'Got it. Anything else for you?', fa: 'گرفتم. چیز دیگه‌ای هم می‌خوای؟'),
          const DialogueLine(speaker: 'Student', en: "Actually, can I have a receipt too?", fa: 'راستش، میشه یه رسید هم بدید؟'),
        ],
        storyEn: [
          'Every Sunday morning, Ali stops by the campus coffee shop.',
          'He usually has a tight schedule before his eight o clock class.',
          'Today he wants to grab an iced latte without sugar.',
          'The barista speaks fast, but Ali understands every word.',
          'He pays by card and asks for a receipt.',
        ],
        storySentencesFa: [
          'هر یکشنبه صبح، علی سر راهش به کافه دانشگاه می‌رود.',
          'او معمولاً قبل از کلاس ساعت هشت برنامه فشرده‌ای دارد.',
          'امروز می‌خواهد یک لاته یخ‌دار بدون شکر بگیرد.',
          'باریستا تند صحبت می‌کند، اما علی همه کلمات را متوجه می‌شود.',
          'با کارت پرداخت می‌کند و درخواست رسید می‌کند.',
        ],
        reg: const RegisterVariant(
          formalEn: 'Could I please order an iced latte?',
          neutralEn: 'Can I have an iced latte, please?',
          casualEn: 'Can I grab an iced latte?',
          meaningFa: 'درخواست قهوه در سه لحن رسمی، روزمره و خودمونی',
        ),
        puzzleFa: 'جمله را بساز: «می‌تونم یک لاته یخ‌دار بگیرم لطفاً؟»',
        puzzleWords: ['Can', 'I', 'grab', 'an', 'iced', 'latte,', 'please?'],
        puzzleAns: 'Can I grab an iced latte, please?',
        dictation: ['Can I grab an iced latte, please?', 'What are you gonna get today?', 'Can I have a receipt?'],
        seeds: [
          const SrsSeed(id: 'l1_1', frontEn: 'Can I grab an iced latte?', backFa: 'می‌تونم یک لاته یخ‌دار بگیرم؟', exampleEn: 'Can I grab an iced latte, please?', clozeEn: 'Can I ___ an iced latte?', clozeAnswer: 'grab', collocationNote: 'لحن محاوره‌ای طبیعی'),
          const SrsSeed(id: 'l1_2', frontEn: 'What are you gonna get?', backFa: 'چی قراره سفارش بدی؟', exampleEn: 'Hey, what are you gonna get?', clozeEn: 'What are you ___ get?', clozeAnswer: 'gonna', collocationNote: 'گفتار متصل going to -> gonna'),
        ],
      ),
      (
        id: 'lesson_02', order: 2, title: 'درس ۲: کلاس‌ها، تکلیف و مهلت پروژه', level: 'A1+', topic: 'زندگی دانشجویی',
        lines: [
          const DialogueLine(speaker: 'Sara', en: 'Hey! Are you on campus today?', fa: 'سلام! امروز توی دانشگاهی؟'),
          const DialogueLine(speaker: 'Ali', en: 'Yeah, I am studying at the library right now.', fa: 'آره، همین الان دارم توی کتابخونه درس می‌خونم.'),
          const DialogueLine(speaker: 'Sara', en: 'How is the new morning class?', fa: 'کلاس صبح جدید چطوره؟'),
          const DialogueLine(speaker: 'Ali', en: 'I really like it! The professor explains things clearly.', fa: 'خیلی دوستش دارم! استاد مطالب رو واضح توضیح میده.', connectedSpeechTip: 'هرگز نگو very like؛ همیشه بگو really like.'),
          const DialogueLine(speaker: 'Sara', en: 'Nice. Wait, when is the assignment deadline?', fa: 'خوبه. صبر کن، مهلت تحویل تکلیف کی هست؟'),
          const DialogueLine(speaker: 'Ali', en: 'The deadline is this Friday at midnight.', fa: 'مهلتش همین جمعه ساعت دوازده شبه.'),
        ],
        storyEn: [
          'Sara has two assignments due this week.',
          'She meets Ali at the university library to review the notes.',
          'Both of them really like the new software engineering course.',
          'They make a decision to finish the project before Thursday.',
          'Meeting the deadline helps them stay relaxed on the weekend.',
        ],
        storySentencesFa: [
          'سارا این هفته دو تا تکلیف برای تحویل دارد.',
          'او در کتابخانه دانشگاه با علی قرار می‌گذارد تا جزوه‌ها را مرور کنند.',
          'هر دو کلاس جدید مهندسی نرم‌افزار را خیلی دوست دارند.',
          'آن‌ها تصمیم می‌گیرند پروژه را قبل از پنج‌شنبه تمام کنند.',
          'رسیدن به مهلت نهایی کمک می‌کند آخر هفته آرامش داشته باشند.',
        ],
        reg: const RegisterVariant(
          formalEn: 'Could you confirm the submission deadline?',
          neutralEn: 'When is the project deadline?',
          casualEn: 'Hey, when is this due?',
          meaningFa: 'پرسیدن مهلت تحویل تکلیف از استاد در برابر هم‌کلاسی',
        ),
        puzzleFa: 'جمله را بساز: «من این کلاس صبح رو خیلی دوست دارم.»',
        puzzleWords: ['I', 'really', 'like', 'this', 'morning', 'class.'],
        puzzleAns: 'I really like this morning class.',
        dictation: ['I really like this class.', 'When is the project deadline?', 'We need to make a decision.'],
        seeds: [
          const SrsSeed(id: 'l2_1', frontEn: 'I really like it', backFa: 'خیلی دوستش دارم', exampleEn: 'I really like this morning class.', clozeEn: 'I ___ like this class.', clozeAnswer: 'really', collocationNote: 'جایگزین درست I very like'),
          const SrsSeed(id: 'l2_2', frontEn: 'make a decision', backFa: 'تصمیم گرفتن', exampleEn: 'We need to make a decision.', clozeEn: 'We need to ___ a decision.', clozeAnswer: 'make', collocationNote: 'همایند درست: make (نه do)'),
        ],
      ),
    ];

    final extraTopics = [
      ('lesson_03', 3, 'درس ۳: معرفی خود و رشته تحصیلی', 'A1+', 'آشنایی در دانشگاه', 'What is your major?', 'رشته تحصیلی‌ات چیه؟', 'My major is computer engineering.'),
      ('lesson_04', 4, 'درس ۴: آدرس‌پرسیدن و مسیر مترو', 'A2', 'رفت‌وآمد شهری', 'How do I get to the station?', 'چطور برم ایستگاه؟', 'Go straight ahead and turn left.'),
      ('lesson_05', 5, 'درس ۵: خرید روزمره و پرسیدن قیمت', 'A2', 'فروشگاه و بودجه', "I can't afford it right now.", 'الان توان خریدش رو ندارم.', 'How much does this cost?'),
      ('lesson_06', 6, 'درس ۶: برنامه‌ریزی هفته و زمان‌بندی', 'A2', 'مدیریت زمان', 'I have a tight schedule.', 'برنامه‌ام خیلی شلوغه.', 'Are you free on Tuesday afternoon?'),
      ('lesson_07', 7, 'درس ۷: صحبت درباره رفت‌وآمد روزانه', 'A2+', 'مسیر دانشگاه', 'My commute takes 40 minutes.', 'رفت‌وآمدم ۴۰ دقیقه طول می‌کشه.', 'I usually take the bus.'),
      ('lesson_08', 8, 'درس ۸: وقت‌گرفتن و لغو مودبانه قرار', 'A2+', 'مکالمه تلفنی', 'Can we reschedule for Thursday?', 'میشه قرار رو بندازیم پنج‌شنبه؟', 'Sorry, something came up.'),
      ('lesson_09', 9, 'درس ۹: بیان نظر، موافقت و مخالفت', 'B1', 'بحث کلاسی', 'I agree with your point.', 'با نکته‌ات موافقم.', 'Actually, I see it differently.'),
      ('lesson_10', 10, 'درس ۱۰: حل مشکل در خوابگاه یا خانه', 'B1', 'خدمات و پشتیبانی', 'The Wi-Fi keeps disconnecting.', 'وای‌فای مدام قطع میشه.', 'Could someone check it today?'),
      ('lesson_11', 11, 'درس ۱۱: توضیح تجربه گذشته و کارآموزی', 'B1+', 'مسیر شغلی', 'I worked on a small team.', 'توی یک تیم کوچک کار کردم.', 'I learned how to solve bugs.'),
      ('lesson_12', 12, 'درس ۱۲: شبیه‌ساز مصاحبه دانشجویی و کار', 'B1+', 'آمادگی مصاحبه', 'I am a fast learner.', 'من سریع یاد می‌گیرم.', 'My goal is to grow in this role.'),
    ];

    final list = <LessonItem>[];
    for (final s in specs) {
      list.add(LessonItem(
        id: s.id,
        order: s.order,
        titleFa: s.title,
        level: s.level,
        topicFa: s.topic,
        lines: s.lines,
        storySentencesEn: s.storyEn,
        storySentencesFa: s.storySentencesFa,
        registerVariant: s.reg,
        puzzlePromptFa: s.puzzleFa,
        puzzleWords: s.puzzleWords,
        puzzleAnswerEn: s.puzzleAns,
        dictationSentences: s.dictation,
        gateExam: [
          GateQuestion(promptFa: 'کدام عبارت طبیعی‌تر است؟', audioEn: s.puzzleAns, optionsEn: [s.puzzleAns, 'I am very want this.', 'Give me that now.'], correctIndex: 0),
          GateQuestion(promptFa: 'در این درس چه ساختار مهمی را یاد گرفتیم؟', audioEn: s.dictation.last, optionsEn: ['ترجمه کلمه‌به‌کلمه', s.dictation.last, 'حذف فاعل جمله'], correctIndex: 1),
        ],
        srsSeeds: s.seeds,
      ));
    }

    for (final e in extraTopics) {
      final keyEn = e.$6;
      final keyFa = e.$7;
      final secondEn = e.$8;
      list.add(LessonItem(
        id: e.$1,
        order: e.$2,
        titleFa: e.$3,
        level: e.$4,
        topicFa: e.$5,
        lines: [
          DialogueLine(speaker: 'Partner', en: 'Hey! How is everything going with ${e.$5}?', fa: 'سلام! اوضاع با ${e.$5} چطور پیش میره؟'),
          DialogueLine(speaker: 'You', en: keyEn, fa: keyFa, connectedSpeechTip: 'روی ریتم طبیعی و استرس کلمات کلیدی تمرکز کن.'),
          DialogueLine(speaker: 'Partner', en: 'That makes sense. Tell me a bit more.', fa: 'منطقیه. یکم بیشتر توضیح بده.'),
          DialogueLine(speaker: 'You', en: secondEn, fa: 'عبارت تکمیلی در موقعیت واقعی'),
          const DialogueLine(speaker: 'Partner', en: 'Got it, thanks for sharing!', fa: 'گرفتم، ممنون که گفتی!'),
          const DialogueLine(speaker: 'You', en: 'Anytime! Let me know if you need anything.', fa: 'هر زمان! اگه چیزی لازم بود بهم بگو.'),
        ],
        storySentencesEn: [
          'In this module, we practice ${e.$5} in realistic student life.',
          keyEn,
          secondEn,
          'By repeating these chunks out loud, mental translation slowly disappears.',
        ],
        storySentencesFa: [
          'در این بخش موضوع ${e.$5} را در زندگی واقعی دانشجویی تمرین می‌کنیم.',
          keyFa,
          'جمله کلیدی دوم در بستر واقعی موقعیت.',
          'با تکرار با صدای بلند، ترجمه ذهنی به‌تدریج از بین می‌رود.',
        ],
        registerVariant: RegisterVariant(
          formalEn: 'Could you please clarify this point? ($keyEn)',
          neutralEn: keyEn,
          casualEn: secondEn,
          meaningFa: 'تفاوت لحن رسمی، روزمره و خودمونی برای ${e.$5}',
        ),
        puzzlePromptFa: 'جمله کلیدی درس را مرتب کن: «$keyFa»',
        puzzleWords: keyEn.split(' '),
        puzzleAnswerEn: keyEn,
        dictationSentences: [keyEn, secondEn],
        gateExam: [
          GateQuestion(promptFa: 'کدام جمله معادل «$keyFa» است؟', audioEn: keyEn, optionsEn: [keyEn, 'I am not knowing.', 'Very good this is.'], correctIndex: 0),
          GateQuestion(promptFa: 'ادامه طبیعی مکالمه در این موقعیت کدام است؟', audioEn: secondEn, optionsEn: ['No speak English.', secondEn, 'I do a mistake.'], correctIndex: 1),
        ],
        srsSeeds: [
          SrsSeed(
            id: '${e.$1}_1',
            frontEn: keyEn,
            backFa: keyFa,
            exampleEn: keyEn,
            clozeEn: keyEn.replaceFirst(keyEn.split(' ').last, '___'),
            clozeAnswer: keyEn.split(' ').last.replaceAll(RegExp(r'[^a-zA-Z]'), ''),
            collocationNote: 'عبارت کلیدی ${e.$3}',
          ),
        ],
      ));
    }
    return list;
  }

  static final List<RoleplayScenario> scenarios = [
    const RoleplayScenario(
      id: 'cafe',
      titleFa: 'سفارش در کافه دانشگاه',
      settingFa: 'شما می‌خواهید یک قهوه یخ‌دار بدون شکر سفارش دهید.',
      level: 'A1',
      steps: [
        RoleplayStep(
          botEn: 'Hi there! Welcome to Campus Coffee. What can I get for you?',
          botFa: 'سلام! به کافه دانشگاه خوش اومدی. چی برات بیارم؟',
          hint1Fa: 'بگو یک لاته یخ‌دار می‌خواهم.',
          hint2Keywords: 'grab / iced latte / please',
          hint3FullEn: 'Can I grab an iced latte, please?',
          acceptedKeywords: ['latte', 'coffee', 'iced', 'grab', 'have'],
        ),
        RoleplayStep(
          botEn: 'Got it, one iced latte. Would you like sugar with that?',
          botFa: 'گرفتم، یک لاته یخ‌دار. توش شکر می‌خوای؟',
          hint1Fa: 'بگو نه ممنون، بدون شکر.',
          hint2Keywords: 'no thanks / without sugar',
          hint3FullEn: 'No thanks, without sugar please.',
          acceptedKeywords: ['no', 'without', 'sugar', 'thanks'],
        ),
        RoleplayStep(
          botEn: 'Alright, that will be four dollars. Do you need a receipt?',
          botFa: 'باشه، میشه چهار دلار. رسید می‌خوای؟',
          hint1Fa: 'بگو بله لطفاً یا نه ممنون.',
          hint2Keywords: 'yes please / no thanks',
          hint3FullEn: 'Yes, please. Thanks!',
          acceptedKeywords: ['yes', 'no', 'receipt', 'please', 'thanks'],
        ),
      ],
    ),
    const RoleplayScenario(
      id: 'office_hours',
      titleFa: 'پرسیدن درباره تکلیف از استاد',
      settingFa: 'می‌خواهید بپرسید مهلت تحویل پروژه کی است.',
      level: 'A2',
      steps: [
        RoleplayStep(
          botEn: 'Come in! How can I help you with the course?',
          botFa: 'بفرما تو! در مورد درس چطور می‌تونم کمکت کنم؟',
          hint1Fa: 'بپرس مهلت نهایی پروژه کی هست؟',
          hint2Keywords: 'when / project / deadline',
          hint3FullEn: 'Excuse me, when is the project deadline?',
          acceptedKeywords: ['when', 'deadline', 'project', 'assignment'],
        ),
        RoleplayStep(
          botEn: 'It is due this Friday. Do you have any questions about the topic?',
          botFa: 'مهلتش همین جمعه است. سؤالی درباره موضوع داری؟',
          hint1Fa: 'بگو نه، خیلی کلاس رو دوست دارم و واضح بود.',
          hint2Keywords: 'no / really like / clear',
          hint3FullEn: 'No, I really like the class and it is clear.',
          acceptedKeywords: ['no', 'like', 'clear', 'good', 'thanks'],
        ),
      ],
    ),
  ];

  static const List<Map<String, String>> irregularVerbs = [
    {'base': 'go', 'past': 'went', 'pp': 'gone', 'fa': 'رفتن'},
    {'base': 'make', 'past': 'made', 'pp': 'made', 'fa': 'ساختن / انجام دادن (تصمیم/اشتباه)'},
    {'base': 'take', 'past': 'took', 'pp': 'taken', 'fa': 'گرفتن / بردن'},
    {'base': 'get', 'past': 'got', 'pp': 'gotten', 'fa': 'به دست آوردن / رسیدن'},
    {'base': 'see', 'past': 'saw', 'pp': 'seen', 'fa': 'دیدن'},
    {'base': 'speak', 'past': 'spoke', 'pp': 'spoken', 'fa': 'صحبت کردن'},
  ];
}
