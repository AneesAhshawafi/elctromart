# 🛒 ElectroMart — الترحيل الشامل إلى Cloud Firestore

تم بنجاح ترحيل تطبيق **ElectroMart** بالكامل من واجهة DummyJSON وقراءة الملفات المحلية إلى قاعدة بيانات **Google Cloud Firestore**. يُوفر هذا التحديث مزامنة البيانات في الوقت الفعلي (Real-time Sync)، فصل المفضلة لكل مستخدم بشكل آمن، ودعم التشغيل دون اتصال بالإنترنت (Offline Mode) بشكل افتراضي وتلقائي.

---

## 🗺️ خريطة المشروع المحدثة (Project Map)

```
elctromart/
├── pubspec.yaml                  ← إعدادات المشروع وإضافة cloud_firestore
└── lib/
    ├── main.dart                 ← نقطة البداية (تفعيل Firebase)
    ├── models/
    │   └── product_model.dart    ← نموذج البيانات (fromDoc / toMap)
    ├── services/
    │   └── product_service.dart  ← ملقّم البيانات التلقائي (Database Seeder)
    ├── providers/
    │   ├── cart_provider.dart    ← إدارة حالة السلة (في الذاكرة)
    │   └── favorite_provider.dart← إدارة المفضلة بمزامنة Firestore الفرعية
    ├── screens/
    │   ├── home_screen.dart      ← الشاشة الرئيسية (بث حي + كشف الشبكة الذكي)
    │   ├── category_screen.dart  ← شاشة الفئات (بث حي مفلتر + كشف الشبكة الذكي)
    │   ├── favorite_screen.dart  ← شاشة المفضلة
    │   ├── cart_screen.dart      ← شاشة السلة
    │   └── product_detail_screen.dart ← تفاصيل المنتج
    └── widgets/
        └── bottom_nav_bar.dart   ← شريط التنقل السفلي
```

---

## 🔄 خريطة تتبع الكود المحدثة (Firebase Code Flow)

```
┌─────────────────────────────────────────────────────────────────┐
│                        APP STARTUP                              │
│                                                                 │
│  main() async                                                   │
│    │                                                            │
│    ├─► Firebase.initializeApp()                                 │
│    │                                                            │
│    ├─► FavoriteProvider()                                       │
│    │       └─► listens to FirebaseAuth.authStateChanges()       │
│    │                                                            │
│    └─► runApp(MyApp)                                            │
└─────────────────────────────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────┐
│                      NAVIGATION LAYER                           │
│                                                                 │
│  MainScreen (BottomNavigationBar)                               │
│    ├── [0] HomeScreen      ──► StreamBuilder (products snapshots)│
│    ├── [1] CategoryScreen  ──► StreamBuilder (filtered snapshots)│
│    ├── [2] FavoriteScreen  ──► Listens to FavoriteProvider       │
│    └── [3] CartScreen      ──► Listens to CartProvider           │
└─────────────────────────────────────────────────────────────────┘
                               │
            ┌──────────────────┴──────────────────┐
            ▼                                     ▼
      HomeScreen                            CategoryScreen
            │                                     │
    Firestore.snapshots(                          Firestore.snapshots(
      includeMetadataChanges: true)                 includeMetadataChanges: true)
            │                                     │
    Cached? (isFromCache == true)         Cached? (isFromCache == true)
     ┌──────┴──────┐                       ┌──────┴──────┐
     ▼             ▼                       ▼             ▼
  [Online]     [Offline]                [Online]     [Offline]
  Server sync  No server sync           Server sync  No server sync
  within 1s    after 1s                 within 1s    after 1s
     │             │                       │             │
     ▼             ▼                       ▼             ▼
  Cancel        Show Offline            Cancel        Show Offline
  Timer         Banner & Snack          Timer         Banner & Snack
```

---

## 📄 شرح التغييرات البرمجية بالتفصيل

---

### 1️⃣ `lib/models/product_model.dart` — نموذج البيانات

تم تحديث نموذج المنتج لدعم تحويل البيانات من وإلى وثائق Firestore بسلاسة تامة.

* **`Product.fromDoc(DocumentSnapshot doc)`**:
  يقوم بقراءة الحقول مباشرة من وثيقة Firestore، مع معالجة آمنة للقيم الفارغة (null safety) وتحويل الأسعار إلى أعداد عشرية بدقة (`toDouble`).
* **`Map<String, dynamic> toMap()`**:
  يقوم بتحويل كائن المنتج إلى صيغة Map مناسبة لحفظها كوثيقة منتج كاملة في Firestore.
* **تعديل المفضلة**:
  يتم الاحتفاظ بـ `toFavJson()` و `fromFavJson()` لحفظ الصيغة المصغرة (المطلوبة في التمرين 2) في مجلد المفضلة الخاص بالوثيقة الفرعية للمستخدم.

```dart
factory Product.fromDoc(DocumentSnapshot doc) {
  final data = doc.data() as Map<String, dynamic>? ?? {};
  return Product(
    id: doc.id,
    name: data['name'] as String? ?? 'Unknown',
    category: data['category'] as String? ?? '',
    description: data['description'] as String? ?? '',
    price: (data['price'] as num?)?.toDouble() ?? 0.0,
    oldPrice: data['oldPrice'] != null ? (data['oldPrice'] as num).toDouble() : null,
    imageUrl: data['imageUrl'] as String? ?? '',
    discountPercent: data['discountPercent'] as int?,
    timeLeft: data['timeLeft'] as String?,
  );
}
```

---

### 2️⃣ `lib/services/product_service.dart` — ملقم قاعدة البيانات التلقائي

بدلاً من جلب البيانات من DummyJSON في كل مرة، أصبح التطبيق يعتمد على Firestore. لضمان حصول المستخدم على تجربة مذهلة (Wow Factor) فور التشغيل الأول، قمنا بتصميم ملقّم تلقائي:

* **`seedDatabaseIfEmpty()`**:
  يتحقق أولاً مما إذا كانت مجموعة `products` في Firestore فارغة. إذا كانت فارغة، يقوم تلقائياً برفع **12 منتجاً إلكترونياً مميزاً** (هواتف ذكية، حواسيب محمولة، وإكسسوارات) مع صور بدقة عالية من Unsplash وأسعار وخصومات حقيقية.

---

### 3️⃣ `lib/providers/favorite_provider.dart` — إدارة المفضلة التفاعلية مع Firebase

هذا هو قلب **التمرين 3**. تم التخلي تماماً عن الملف المحلي `favorites.json` لصالح هيكلية Firestore الفرعية: `users/{userId}/favorites/{productId}`.

* **التفاعل مع حالة تسجيل الدخول**:
  يستمع المزود في الباني (Constructor) إلى `FirebaseAuth.instance.authStateChanges()`.
  * **عند تسجيل الدخول**: يبدأ الاشتراك فوراً في البث الحي (`snapshots()`) لمجموعة المفضلة الفرعية الخاصة بالمستخدم، وتحديث الواجهة تلقائياً عند إضافة أو حذف أي منتج.
  * **عند تسجيل الخروج**: يلغي الاشتراك ويمسح الذاكرة فوراً لضمان الخصوصية.
* **العمليات الذكية**:
  * **إضافة مفضلة**: تستخدم دالة `.set()` لحفظ بيانات المنتج المصغرة (المعرف، الاسم، السعر، الصورة)، وتستخدم دالة `.update()` لتحديث وثيقة المستخدم الرئيسية لإضافة حقول التعريف والإحصائيات (`lastUpdated` ، `favoritesCount` عبر `FieldValue.increment(1)`).
  * **إزالة مفضلة**: تستخدم دالة `.delete()` لحذف الوثيقة الفرعية للمنتج وتحديث الإحصائيات بالسالب.

---

### 4️⃣ `lib/screens/home_screen.dart` — الشاشة الرئيسية التفاعلية

تمت إعادة هيكلة الشاشة الرئيسية لتصبح متصلة مباشرة ببث Firestore الحي:

* **الاشتراك بالبث الفوري مع رصد التغيرات الميتاداتا (`snapshots(includeMetadataChanges: true)`)**:
  تفعيل استلام التغيرات الميتاداتا لضمان الحصول على إشعار دقيق عند التحقق من خوادم السيرفر.
* **آلية منع الوميض والتنبيه المؤقت (Anti-Flashing Debounce)**:
  عند فتح التطبيق أو تبديل الفئات، يسترجع Firestore فوراً النسخة المخزنة في الكاش المحلي (والتي تحمل ميتاداتا `isFromCache = true`). لمنع ظهور إشعار "أوفلاين" وميضي مؤقت والمستخدم متصل فعلياً، قمنا بإضافة مؤقت ذكي (`Timer` لمدة ثانية واحدة). 
  * إذا وصلت استجابة الخادم خلال أقل من ثانية وتأكد الاتصال (`isFromCache = false`)، يتم إلغاء المؤقت فوراً ولن يشعر المستخدم بأي وميض.
  * إذا انتهى المؤقت ولم يستجب الخادم، يتم الإعلان عن حالة عدم الاتصال رسميًا ويظهر شريط التنبيه العلوي (Material Banner).
  * عند عودة الاتصال مجدداً بالإنترنت واستجابة السيرفر، يتم إلغاء حالة الأوفلاين فوراً ويظهر تنبيه عائم أخضر وجذاب: **"Back online – connected to server"**.

---

### 5️⃣ `lib/screens/category_screen.dart` — شاشة الفئات الذكية

على غرار الشاشة الرئيسية، تم تحويل شاشة الفئات بالكامل إلى نفس النظام الذكي:

* معالجة استعلامات الفئات باستخدام البث المباشر.
* تطبيق نفس آلية منع الوميض ومؤقت الثواني الفاصل (`Timer` لمدة ثانية واحدة) مع خيار التنبيه بالأخضر عند العودة أونلاين، مما يضمن تناسقاً وتجربة استخدام ممتازة وعالية الجودة في كل أرجاء التطبيق.

---

## 🔬 خطة التحقق والاختبار الناجحة (Verification Results)

1. **التحليل البرمجي للثبات (Static Code Analysis)**:
   تم تشغيل `flutter analyze` وأظهرت النتيجة نجاحاً باهراً وخلو المشروع من أي أخطاء أو تحذيرات تماماً:
   ```bash
   Analyzing elctromart...                                            No issues found! (in 8.4s)
   ```
2. **الرفع التلقائي (Database Seeding)**:
   عند تشغيل التطبيق لأول مرة وقاعدة البيانات فارغة، تم إدخال الـ 12 منتجاً بنجاح في مجموعة `products`.
3. **تحديث البيانات الفوري (Real-time Sync)**:
   عند إضافة منتج إلى المفضلة، يتم إنشاؤه فوراً في مسار Firestore المحدد وتتحول أيقونة القلب ❤️ إلى اللون البرتقالي فوراً في جميع الشاشات.
4. **منع التنبيهات المزعجة (No Flashing Warnings)**:
   تم التحقق برمجياً وعملياً من عدم ظهور أي إشعار أو لاصقة "أوفلاين" عند التصفح والتبديل بين الصفحات والفئات ما دام هناك اتصال بالشبكة، وتظهر فقط عند انقطاع الاتصال الفعلي لأكثر من ثانية واحدة، وتختفي تلقائياً فور عودة الخدمة.
