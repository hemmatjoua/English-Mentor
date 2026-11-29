import '../models/lesson_models.dart';

class ItTerm {
  final String term;
  final String category;
  final String meaningFa;
  final String exampleEn;
  const ItTerm(this.term, this.category, this.meaningFa, this.exampleEn);
}

class ItData {
  static const List<String> categories = [
    'مبانی کدنویسی',
    'وب و API',
    'دیتابیس و SQL',
    'شبکه و کلود',
    'گیت و کار تیمی',
    'هوش مصنوعی و داده',
  ];

  static const List<ItTerm> terms = [
    // مبانی کدنویسی
    ItTerm('variable', 'مبانی کدنویسی', 'متغیر', 'Declare a variable before using it.'),
    ItTerm('function', 'مبانی کدنویسی', 'تابع', 'This function returns the user ID.'),
    ItTerm('parameter', 'مبانی کدنویسی', 'پارامتر ورودی', 'Pass the token as a parameter.'),
    ItTerm('loop', 'مبانی کدنویسی', 'حلقه تکرار', 'The loop runs until the list is empty.'),
    ItTerm('condition', 'مبانی کدنویسی', 'شرط', 'Check the condition before saving.'),
    ItTerm('array / list', 'مبانی کدنویسی', 'آرایه / لیست', 'Sort the array in ascending order.'),
    ItTerm('bug', 'مبانی کدنویسی', 'خطای نرم‌افزاری', 'We found a critical bug in login.'),
    ItTerm('debug', 'مبانی کدنویسی', 'اشکال‌زدایی', 'I need to debug this module today.'),
    ItTerm('compile', 'مبانی کدنویسی', 'کامپایل کردن', 'The project failed to compile.'),
    ItTerm('runtime', 'مبانی کدنویسی', 'زمان اجرا', 'A runtime error crashed the app.'),
    ItTerm('syntax', 'مبانی کدنویسی', 'نحو / ساختار کد', 'There is a syntax error on line 12.'),
    ItTerm('refactor', 'مبانی کدنویسی', 'بازنویسی تمیز کد', 'Let us refactor this messy class.'),
    ItTerm('exception', 'مبانی کدنویسی', 'استثنا / خطای کنترل‌شده', 'Catch the exception and log it.'),
    ItTerm('dependency', 'مبانی کدنویسی', 'وابستگی پکیج', 'Update the outdated dependency.'),
    ItTerm('algorithm', 'مبانی کدنویسی', 'الگوریتم', 'This algorithm runs in O(n) time.'),
    ItTerm('memory leak', 'مبانی کدنویسی', 'نشت حافظه', 'Dispose timers to prevent a memory leak.'),
    // وب و API
    ItTerm('endpoint', 'وب و API', 'نقطه پایانی API', 'Call the /users endpoint with GET.'),
    ItTerm('request', 'وب و API', 'درخواست', 'The HTTP request timed out.'),
    ItTerm('response', 'وب و API', 'پاسخ سرور', 'Parse the JSON response body.'),
    ItTerm('status code', 'وب و API', 'کد وضعیت HTTP', 'A 404 status code means not found.'),
    ItTerm('authentication', 'وب و API', 'احراز هویت', 'Token authentication failed.'),
    ItTerm('authorization', 'وب و API', 'سطح دسترسی', 'You lack authorization for this action.'),
    ItTerm('payload', 'وب و API', 'محموله داده ارسالی', 'Send the user ID in the payload.'),
    ItTerm('latency', 'وب و API', 'تأخیر شبکه', 'Streaming reduces voice latency.'),
    ItTerm('cache', 'وب و API', 'حافظه نهان / کش', 'Clear the cache and reload.'),
    ItTerm('cors', 'وب و API', 'دسترسی بین‌دامنه‌ای', 'Enable CORS headers on the proxy.'),
    // دیتابیس و SQL
    ItTerm('query', 'دیتابیس و SQL', 'پرس‌وجو', 'Optimize the slow SQL query.'),
    ItTerm('schema', 'دیتابیس و SQL', 'ساختار جدول‌ها', 'Update the database schema carefully.'),
    ItTerm('primary key', 'دیتابیس و SQL', 'کلید اصلی', 'Each row needs a unique primary key.'),
    ItTerm('index', 'دیتابیس و SQL', 'ایندکس برای سرعت جست‌وجو', 'Add an index on the email column.'),
    ItTerm('migration', 'دیتابیس و SQL', 'مهاجرت ساختار دیتابیس', 'Run the migration before deploy.'),
    ItTerm('transaction', 'دیتابیس و SQL', 'تراکنش اتمیک', 'Wrap both updates in a transaction.'),
    // شبکه و کلود
    ItTerm('server', 'شبکه و کلود', 'سرور', 'The server is down for maintenance.'),
    ItTerm('deploy', 'شبکه و کلود', 'استقرار نسخه روی سرور', 'We will deploy the hotfix tonight.'),
    ItTerm('proxy', 'شبکه و کلود', 'پراکسی / سرور واسط', 'Route traffic through a Cloudflare proxy.'),
    ItTerm('firewall', 'شبکه و کلود', 'دیواره آتش', 'The firewall blocked port 8080.'),
    ItTerm('bandwidth', 'شبکه و کلود', 'پهنای باند', 'Compress audio to save bandwidth.'),
    ItTerm('container', 'شبکه و کلود', 'کانتینر (مثل Docker)', 'Run the service inside a container.'),
    ItTerm('scalability', 'شبکه و کلود', 'مقیاس‌پذیری', 'Design the backend for scalability.'),
    // گیت و کار تیمی
    ItTerm('repository', 'گیت و کار تیمی', 'مخزن کد', 'Push your changes to the repository.'),
    ItTerm('commit', 'گیت و کار تیمی', 'ثبت تغییرات', 'Write a clear commit message.'),
    ItTerm('branch', 'گیت و کار تیمی', 'شاخه کد', 'Create a new branch for this feature.'),
    ItTerm('merge', 'گیت و کار تیمی', 'ادغام شاخه‌ها', 'Resolve conflicts before you merge.'),
    ItTerm('pull request', 'گیت و کار تیمی', 'درخواست بررسی و ادغام کد', 'Open a pull request for review.'),
    ItTerm('code review', 'گیت و کار تیمی', 'بازبینی کد هم‌تیمی', 'I left two comments in code review.'),
    ItTerm('sprint', 'گیت و کار تیمی', 'بازه کاری دوهفته‌ای', 'Finish this ticket before the sprint ends.'),
    ItTerm('backlog', 'گیت و کار تیمی', 'فهرست کارهای در صف', 'Move low-priority tasks to the backlog.'),
    // هوش مصنوعی و داده
    ItTerm('model', 'هوش مصنوعی و داده', 'مدل یادگیری ماشین', 'Quantize the model for mobile.'),
    ItTerm('inference', 'هوش مصنوعی و داده', 'اجرای مدل روی ورودی جدید', 'Run on-device inference offline.'),
    ItTerm('dataset', 'هوش مصنوعی و داده', 'مجموعه داده', 'Clean the training dataset first.'),
    ItTerm('token', 'هوش مصنوعی و داده', 'واحد متنی مدل زبانی', 'Limit the response to 200 tokens.'),
    ItTerm('prompt', 'هوش مصنوعی و داده', 'دستور متنی به هوش مصنوعی', 'Refine the system prompt for accuracy.'),
    ItTerm('fine-tuning', 'هوش مصنوعی و داده', 'تنظیم دقیق مدل', 'Fine-tuning improves domain accuracy.'),
  ];

  static final List<RoleplayScenario> itScenarios = [
    const RoleplayScenario(
      id: 'it_standup', titleFa: 'جلسه صبحگاهی (Daily Standup)', settingFa: 'گزارش کار دیروز، برنامه امروز و یک باگ', level: 'B1',
      steps: [
        RoleplayStep(botEn: 'Good morning! What did you work on yesterday and any blockers?', botFa: 'صبح بخیر! دیروز روی چی کار کردی و مانعی داری؟', hint1Fa: 'بگو روی باگ لاگین کار کردم و الان گیر کردم.', hint2Keywords: 'worked / login bug / blocked', hint3FullEn: 'Yesterday I debugged the login endpoint, and now I am blocked by a timeout.', acceptedKeywords: ['bug', 'debug', 'login', 'endpoint', 'blocked']),
        RoleplayStep(botEn: 'Got it. What is your plan for today?', botFa: 'گرفتم. برنامه‌ات برای امروز چیه؟', hint1Fa: 'بگو می‌خوام کد رو ریفکتور کنم و تست بنویسم.', hint2Keywords: 'refactor / push / branch', hint3FullEn: 'Today I will refactor the service and push a pull request.', acceptedKeywords: ['refactor', 'push', 'branch', 'fix', 'test']),
      ],
    ),
    const RoleplayScenario(
      id: 'it_interview', titleFa: 'مصاحبه فنی برنامه‌نویس جونیور', settingFa: 'توضیح تجربه پروژه و حل مشکل', level: 'B1+',
      steps: [
        RoleplayStep(botEn: 'Tell me about a tough bug you solved recently.', botFa: 'درباره یک باگ سخت که اخیراً حل کردی بگو.', hint1Fa: 'بگو یک نشت حافظه یا خطای دیتابیس پیدا کردم.', hint2Keywords: 'memory leak / query / index', hint3FullEn: 'I fixed a slow database query by adding an index on the table.', acceptedKeywords: ['bug', 'query', 'index', 'memory', 'fixed']),
      ],
    ),
  ];
}
