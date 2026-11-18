import 'package:material_ui/material_ui.dart' as m;

import 'models.dart' show uiLang;

/// English → Arabic dictionary. Anything missing falls back to English.
const _ar = <String, String>{
  // brand / welcome
  "IT'S TIME FOR": 'حان وقت',
  'Campus': 'الجامعة',
  'Café Experience': 'تجربة الكافيه',
  'Order from your campus cafeterias,\nskip the queue, pick up with a QR code.':
      'اطلب من كافيتريات جامعتك،\nتجاوز الطابور، واستلم طلبك برمز QR.',
  'Get Started': 'ابدأ الآن',
  // sign up
  'Create your\nstudent account': 'أنشئ\nحسابك الطلابي',
  'Cafeterias are shown only for your own university.': 'تظهر الكافيتريات الخاصة بجامعتك فقط.',
  'Full name': 'الاسم الكامل',
  'Phone number': 'رقم الهاتف',
  'University': 'الجامعة',
  'University email': 'البريد الجامعي',
  'Email (Gmail or any email)': 'البريد الإلكتروني (Gmail أو أي بريد)',
  'Send code': 'إرسال الرمز',
  'Continue': 'متابعة',
  'Choose your avatar': 'اختر صورتك الرمزية',
  'Your Google photo is used while you are signed in with Google.': 'تُستخدم صورة حسابك في Google أثناء تسجيل الدخول بها.',
  'Continue with Google': 'المتابعة باستخدام Google',
  'or sign up with email': 'أو سجّل بالبريد الإلكتروني',
  'Google sign-in is not set up yet': 'تسجيل الدخول بـ Google غير مفعّل بعد',
  'Google sign-in was cancelled or failed': 'تم إلغاء تسجيل الدخول بـ Google أو فشل',
  'Choose your university': 'اختر جامعتك',
  'Please enter your full name': 'من فضلك أدخل اسمك الكامل',
  'Enter a valid phone number': 'أدخل رقم هاتف صحيح',
  'Choose your university.': 'اختر جامعتك',
  'Enter a valid email': 'أدخل بريداً إلكترونياً صحيحاً',
  'Use your university email (@{0})': 'استخدم بريدك الجامعي (@{0})',
  'Could not send the code. Check your connection.': 'تعذّر إرسال الرمز. تحقق من الاتصال.',
  'Verify your\nemail': 'أكّد\nبريدك',
  'We sent a 6-digit code to {0}': 'أرسلنا رمزاً من 6 أرقام إلى {0}',
  'Test build · your code is {0}': 'نسخة تجريبية · رمزك هو {0}',
  'Fill': 'تعبئة',
  'Resend code': 'إعادة إرسال الرمز',
  'Verify': 'تأكيد',
  'Enter the 6-digit code': 'أدخل الرمز المكوّن من 6 أرقام',
  'Wrong or expired code': 'الرمز خاطئ أو منتهي',
  'A new code was sent': 'تم إرسال رمز جديد',
  // home
  'Hello,': 'مرحباً،',
  'Checking…': 'جارٍ التحقق…',
  'On campus': 'داخل الجامعة',
  'Off campus': 'خارج الجامعة',
  'Search drinks & food…': 'ابحث عن مشروبات وأكل…',
  'All': 'الكل',
  'Coffee': 'قهوة',
  'Cold': 'بارد',
  'Tea': 'شاي',
  'Bites': 'وجبات خفيفة',
  'Sweet': 'حلويات',
  'Cafeterias at your university': 'كافيتريات جامعتك',
  'Popular on campus': 'الأكثر طلباً في الجامعة',
  '{0} items': '{0} صنف',
  'Nothing found': 'لا توجد نتائج',
  'Open now': 'مفتوح الآن',
  'Closed': 'مغلق',
  'Open': 'مفتوح',
  'Home': 'الرئيسية',
  'Favorite': 'المفضلة',
  'Favorites': 'المفضلة',
  'Cart': 'السلة',
  'Profile': 'حسابي',
  'Tap the heart on any drink or snack to save it here.': 'اضغط على القلب على أي مشروب أو وجبة لحفظه هنا.',
  '{0} added to cart': 'تمت إضافة {0} إلى السلة',
  'Start a new cart?': 'بدء سلة جديدة؟',
  'Your cart has items from {0}. Orders go to one cafeteria at a time.':
      'سلتك تحتوي على أصناف من {0}. يُرسل الطلب إلى كافيتريا واحدة في كل مرة.',
  'another cafeteria': 'كافيتريا أخرى',
  'Keep': 'إبقاء',
  'Start new': 'بدء جديدة',
  // details
  'Details': 'التفاصيل',
  'Add a note (less sugar, extra shot…)': 'أضف ملاحظة (سكر أقل، شوت إضافي…)',
  'Add To Cart': 'أضف إلى السلة',
  'Foamed\nMilk': 'حليب\nمرغّى',
  'kcal': 'سعرة',
  'Regular': 'عادي',
  // cart / checkout
  'Your cart is empty': 'سلتك فارغة',
  'Pick something delicious from your campus cafés.': 'اختر شيئاً لذيذاً من كافيهات جامعتك.',
  'Pickup fee': 'رسوم الاستلام',
  'Free': 'مجاناً',
  'Total Amount': 'المبلغ الإجمالي',
  'Total': 'الإجمالي',
  'Checkout': 'إتمام الطلب',
  'Pickup location': 'مكان الاستلام',
  'Pickup time': 'وقت الاستلام',
  'ASAP · 15 min': 'في أقرب وقت · 15 د',
  'In 30 min': 'بعد 30 دقيقة',
  'In 1 hour': 'بعد ساعة',
  'Pick a time…': 'اختر وقتاً…',
  "We'll have it ready around {0}.": 'سيكون طلبك جاهزاً تقريباً في {0}.',
  'Payment method': 'طريقة الدفع',
  'Pay at pickup': 'الدفع عند الاستلام',
  'Credit card': 'بطاقة ائتمان',
  'Google Pay': 'جوجل باي',
  'Place Order': 'تأكيد الطلب',
  'Choose a pickup time at least 10 minutes from now': 'اختر وقت استلام بعد 10 دقائق على الأقل من الآن',
  '{0} is open {1}': '{0} يعمل من {1}',
  'Could not place the order. Try again.': 'تعذّر إرسال الطلب. حاول مرة أخرى.',
  'You need to be on campus': 'يجب أن تكون داخل الجامعة',
  'Orders can only be placed while you are inside {0}.': 'لا يمكن إرسال الطلبات إلا وأنت داخل {0}.',
  'Cancel': 'إلغاء',
  'Try again': 'حاول مجدداً',
  'Test mode: skip': 'وضع التجربة: تخطّي',
  'Location permission is required to verify you are on campus.': 'نحتاج إذن الموقع للتأكد من وجودك داخل الجامعة.',
  'Please turn on location services.': 'من فضلك فعّل خدمات الموقع.',
  'You are {0} km from {1}.': 'أنت على بُعد {0} كم من {1}.',
  'You are on campus.': 'أنت داخل الجامعة.',
  'Could not read your location.': 'تعذّر تحديد موقعك.',
  // orders
  'My Orders': 'طلباتي',
  'No orders yet. Your pickup QR codes will appear here.': 'لا توجد طلبات بعد. ستظهر رموز QR للاستلام هنا.',
  '{0} items · {1}': '{0} أصناف · {1}',
  'Pickup {0} {1}': 'الاستلام {0} {1}',
  'Pickup {0} at {1}': 'الاستلام {0} الساعة {1}',
  'Today': 'اليوم',
  'Order placed': 'تم إرسال الطلب',
  'Order details': 'تفاصيل الطلب',
  'Preparing': 'قيد التحضير',
  'Ready for pickup': 'جاهز للاستلام',
  'Picked up': 'تم الاستلام',
  'Show this QR at the counter to collect your order': 'أظهر رمز QR هذا عند الكاونتر لاستلام طلبك',
  'Back to home': 'العودة للرئيسية',
  'Order again': 'اطلب مرة أخرى',
  // profile / staff
  'Email': 'البريد الإلكتروني',
  'Phone': 'الهاتف',
  'Data source': 'مصدر البيانات',
  'Language': 'اللغة',
  'Cafeteria staff mode\nScan pickup QR & manage orders': 'وضع موظف الكافيتريا\nامسح رمز الاستلام وأدر الطلبات',
  'Sign out': 'تسجيل الخروج',
  'Staff · Orders': 'الموظف · الطلبات',
  'No orders yet': 'لا توجد طلبات بعد',
  'Order not found for this university': 'لم يتم العثور على الطلب في هذه الجامعة',
  "Point the camera at the customer's QR code": 'وجّه الكاميرا نحو رمز QR الخاص بالعميل',
  'Demo (offline data)': 'تجريبي (بيانات محلية)',
  'Cloud Firestore': 'Cloud Firestore',
  // statuses (also used by models)
  'Order placed ': 'تم إرسال الطلب',
};

String tr(String en) {
  if (uiLang != 'ar') return en;
  return _ar[en] ?? en;
}

/// Translate a template containing {0}, {1}… and fill the arguments.
String trf(String en, List<Object?> args) {
  var s = tr(en);
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  return s;
}

/// Drop-in replacement for [m.Text] that translates its literal.
class Text extends m.StatelessWidget {
  final String data;
  final m.TextStyle? style;
  final m.TextAlign? textAlign;
  final int? maxLines;
  final m.TextOverflow? overflow;
  const Text(this.data,
      {super.key, this.style, this.textAlign, this.maxLines, this.overflow});
  @override
  m.Widget build(m.BuildContext context) => m.Text(tr(data),
      style: style, textAlign: textAlign, maxLines: maxLines, overflow: overflow);
}
