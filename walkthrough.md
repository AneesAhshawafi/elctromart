# 🛒 ElectroMart — شرح شامل للمشروع

---

## 🗺️ خريطة المشروع الكاملة (Project Map)

```
elctromart/
├── pubspec.yaml                  ← إعدادات المشروع والمكتبات
└── lib/
    ├── main.dart                 ← نقطة البداية (Entry Point)
    ├── models/
    │   └── product_model.dart    ← نموذج البيانات
    ├── services/
    │   └── product_service.dart  ← طبقة الشبكة والكاش
    ├── providers/
    │   ├── cart_provider.dart    ← إدارة حالة السلة
    │   └── favorite_provider.dart← إدارة المفضلة + حفظ محلي
    ├── screens/
    │   ├── home_screen.dart      ← الشاشة الرئيسية
    │   ├── category_screen.dart  ← شاشة الفئات
    │   ├── favorite_screen.dart  ← شاشة المفضلة
    │   ├── cart_screen.dart      ← شاشة السلة
    │   └── product_detail_screen.dart ← تفاصيل المنتج
    └── widgets/
        └── bottom_nav_bar.dart   ← شريط التنقل
```

---

## 🔄 خريطة تتبع الكود (Code Flow Map)

```
┌─────────────────────────────────────────────────────────────────┐
│                        APP STARTUP                              │
│                                                                 │
│  main() async                                                   │
│    │                                                            │
│    ├─► WidgetsFlutterBinding.ensureInitialized()               │
│    │                                                            │
│    ├─► FavoriteProvider()                                       │
│    │       └─► loadFavorites()  ──► favorites.json (disk)      │
│    │                                                            │
│    └─► runApp(MyApp)                                            │
│             └─► MultiProvider                                   │
│                   ├── CartProvider                              │
│                   └── FavoriteProvider (pre-loaded)            │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      NAVIGATION LAYER                           │
│                                                                 │
│  MainScreen (BottomNavigationBar)                               │
│    ├── [0] HomeScreen                                           │
│    ├── [1] CategoryScreen                                       │
│    ├── [2] FavoriteScreen                                       │
│    └── [3] CartScreen                                           │
└─────────────────────────────────────────────────────────────────┘
                              │
          ┌───────────────────┼───────────────────┐
          ▼                   ▼                   ▼
   HomeScreen          CategoryScreen       FavoriteScreen
       │                     │
       └─────────┬───────────┘
                 ▼
        ProductService.fetchProducts(url)
                 │
        ┌────────┴────────┐
        │ Online? ✅      │ Offline? ❌
        ▼                 ▼
   HTTP GET          Load from
   DummyJSON         cached_*.json
        │                 │
        ▼                 ▼
   Save to          isOffline = true
   cache file       Show Banner
        │
        ▼
   List<Product>  ──► UI renders cards
        │
        ├─► Heart pressed ──► FavoriteProvider.toggleFavorite()
        │                           └─► Save favorites.json
        │
        └─► "Add to Cart" ──► CartProvider.addToCart()
```

---

## 📄 شرح كل ملف بالتفصيل

---

### 1️⃣ `pubspec.yaml` — ملف الإعدادات

**ما هو؟** ملف YAML يحدد هوية المشروع وكل المكتبات الخارجية.

```yaml
dependencies:
  flutter:          # إطار العمل الأساسي
  provider: ^6.1.1  # إدارة الحالة (State Management)
  http: ^1.2.0      # طلبات HTTP للـ API
  path_provider:    # الوصول لمجلدات الجهاز (Documents, Cache)
```

> **المفهوم:** كل مكتبة تضاف هنا يتم تحميلها عبر `flutter pub get`.
> الرمز `^` يعني "أي إصدار متوافق أكبر من أو يساوي".

---

### 2️⃣ `main.dart` — نقطة البداية

**ما هو؟** أول ملف يُنفَّذ عند تشغيل التطبيق.

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // ① تهيئة Flutter
  
  final favoriteProvider = FavoriteProvider();
  await favoriteProvider.loadFavorites();    // ② تحميل المفضلة من الملف
  
  runApp(MyApp(favoriteProvider: favoriteProvider)); // ③ تشغيل التطبيق
}
```

| السطر | المفهوم |
|-------|---------|
| `Future<void> main() async` | جعل main غير متزامن للسماح بعمليات `await` |
| `ensureInitialized()` | يجب استدعاؤها قبل أي عملية Flutter في main |
| `ChangeNotifierProvider.value(value: ...)` | تمرير instance موجود مسبقاً بدل إنشاء جديد |

**تدفق `MyApp`:**
```
MyApp
 └── MultiProvider         ← يوفر CartProvider و FavoriteProvider لكل الشجرة
      └── MaterialApp       ← يضبط الثيم واللغة
           └── MainScreen   ← الشاشة الرئيسية
```

---

### 3️⃣ `models/product_model.dart` — نموذج البيانات

**ما هو؟** الـ Blueprint (القالب) الذي يصف شكل المنتج في الكود.

#### البنية الكاملة:

```
Product
├── Fields (الحقول)
│   ├── id, name, category, description    ← معلومات أساسية
│   ├── price, oldPrice                    ← الأسعار
│   ├── imageUrl, discountPercent, timeLeft← الصورة والخصم
│   └── isNetworkImage (getter)            ← هل الصورة من الإنترنت؟
│
├── Constructors (طرق الإنشاء)
│   ├── Product({...})           ← الإنشاء العادي (للبيانات المحلية)
│   ├── Product.fromJson(json)   ← من DummyJSON API       [Exercise 1]
│   ├── Product.fromFavJson(json)← من ملف المفضلة         [Exercise 2]
│   └── Product.fromCacheJson(json)← من ملف الكاش        [Exercise 3]
│
└── Serializers (طرق التحويل لـ JSON)
    ├── toFavJson()      ← {id, name, price, image} فقط   [Exercise 2]
    └── toCacheJson()    ← كل الحقول                      [Exercise 3]
```

#### مثال على `fromJson`:
```dart
// DummyJSON يُرجع:
// { "id": 1, "title": "iPhone", "thumbnail": "https://...", "price": 549.99 }

factory Product.fromJson(Map<String, dynamic> json) {
  return Product(
    id:       json['id'].toString(),    // رقم → نص
    name:     json['title'],            // title → name (تغيير الاسم)
    imageUrl: json['thumbnail'],        // thumbnail → imageUrl (تغيير الاسم)
    price:    (json['price'] as num).toDouble(),
    ...
  );
}
```

---

### 4️⃣ `services/product_service.dart` — طبقة الخدمات

**ما هو؟** المسؤول الوحيد عن التواصل مع الإنترنت وحفظ البيانات محلياً.

#### ثوابت الـ Endpoints:
```dart
const Map<String, String> productEndpoints = {
  'All':         'https://dummyjson.com/products?limit=20',
  'Smartphones': 'https://dummyjson.com/products/category/smartphones',
  'Laptops':     'https://dummyjson.com/products/category/laptops',
  'Accessories': 'https://dummyjson.com/products/category/mobile-accessories',
};
```

#### منطق `fetchProducts`:
```
fetchProducts(url)
     │
     ├──► [Try] http.get(url).timeout(10s)
     │         │
     │         ├── statusCode == 200? ✅
     │         │        ├── Parse JSON → List<Product>
     │         │        ├── _saveToCache(products)    [Exercise 3]
     │         │        └── return ProductFetchResult(isOffline: false)
     │         │
     │         └── statusCode != 200? → throw HttpException
     │
     └──► [Catch]
           ├── SocketException   → لا يوجد إنترنت
           ├── TimeoutException  → انتهت المهلة
           └── HttpException     → خطأ من السيرفر
                    │
                    └──► _loadFromCache(cacheKey)
                               └── return ProductFetchResult(isOffline: true)
```

#### تسمية ملفات الكاش:
```
URL: .../products/category/smartphones
                              ↓
                        cached_smartphones.json

URL: .../products?limit=20
                   ↓
              cached_all.json
```

---

### 5️⃣ `providers/favorite_provider.dart` — إدارة المفضلة

**ما هو؟** يخزن ويدير قائمة المنتجات المفضلة، ويحفظها على الجهاز.

#### دورة حياة البيانات:
```
App Start
   └─► loadFavorites()
         ├── فتح favorites.json
         ├── تحويل JSON → List<Product>  (fromFavJson)
         └── notifyListeners() → تحديث UI

User taps ❤️
   └─► toggleFavorite(product)
         ├── إضافة/إزالة من _favorites
         ├── notifyListeners() → تحديث UI فوراً
         └─► _saveFavorites()
               ├── تحويل List<Product> → JSON (toFavJson)
               └── كتابة favorites.json على الجهاز

التنسيق المحفوظ في favorites.json:
[
  {"id": "1", "name": "iPhone", "price": 549.99, "image": "https://..."},
  {"id": "5", "name": "MacBook", "price": 1299.99, "image": "https://..."}
]
```

#### معالجة الأخطاء:
```dart
// أول تشغيل للتطبيق - الملف غير موجود
if (!await file.exists()) {
  return; // لا خطأ، فقط ابدأ بقائمة فارغة
}

// خطأ في قراءة الملف
on FileSystemException catch (e) {
  print('Error: $e'); // سجّل الخطأ لكن لا توقف التطبيق
}
```

---

### 6️⃣ `providers/cart_provider.dart` — إدارة السلة

**ما هو؟** يدير قائمة المنتجات في سلة التسوق (في الذاكرة فقط).

```
CartProvider
├── _items: List<CartItem>
│
├── Getters
│   ├── totalItems    ← مجموع الكميات
│   └── totalPrice    ← المجموع الكلي
│
└── Methods
    ├── addToCart(product)      ← يضيف أو يزيد الكمية
    ├── removeFromCart(id)      ← يحذف المنتج
    ├── increaseQuantity(id)    ← + 1
    ├── decreaseQuantity(id)    ← - 1 (أو حذف إذا = 0)
    └── clearCart()             ← تفريغ السلة
```

> **ملاحظة:** السلة لا تُحفظ على الجهاز. إذا أغلقت التطبيق، تُفرغ السلة.
> هذا خيار تصميمي شائع للتطبيقات التي تعتمد على تسجيل الدخول.

---

### 7️⃣ `screens/home_screen.dart` — الشاشة الرئيسية

**ما هو؟** أول ما يراه المستخدم. تعرض منتجات من API مع فئات قابلة للتبديل.

#### بنية الشاشة:
```
HomeScreen
├── _isOffline Banner (Exercise 3 - يظهر فقط عند انقطاع الإنترنت)
├── SingleChildScrollView
│   ├── _buildHeader()           ← شعار ElectroMart + أيقونات
│   ├── _categoryChips()         ← 4 أزرار: All, Phones, Laptops, Accessories
│   │       └── onTap → _loadProducts(key)  ← يجلب من API
│   │
│   ├── [Loading] CircularProgressIndicator  (Exercise 1)
│   └── [Loaded]
│       ├── _sectionHeader("Featured Deals")
│       ├── _productRow(_featured)           ← أول 4 منتجات
│       ├── _sectionHeader("Best Sellers")
│       └── _productRow(_bestSellers)        ← المنتجات 5-8
│
└── كل بطاقة منتج تحتوي:
    ├── Image.network() / Image.asset()  (Exercise 1)
    ├── ❤️ toggle → FavoriteProvider     (Exercise 2)
    └── 🛒 Add to Cart → CartProvider
```

#### استدعاء API عند الضغط على Chip:
```dart
// عند الضغط على "Phones"
_loadProducts('Smartphones')
  → productEndpoints['Smartphones']
  → 'https://dummyjson.com/products/category/smartphones'
  → ProductService.fetchProducts(url)
  → setState({ _featured = products.take(4), _bestSellers = products.skip(4).take(4) })
```

---

### 8️⃣ `screens/category_screen.dart` — شاشة الفئات

**ما هو؟** شاشة مخصصة لتصفح المنتجات حسب الفئة مع قائمة عمودية.

#### الفرق عن HomeScreen:
| HomeScreen | CategoryScreen |
|-----------|---------------|
| عرض أفقي (ListView horizontal) | عرض عمودي (Column) |
| يقسم النتائج لـ Featured + Best Sellers | يعرض كل المنتجات في قائمة واحدة |
| يبدأ بـ "All" | يبدأ بـ "Smartphones" |
| 3 فئات في الـ Chips | 3 تابات (Smartphones, Laptops, Accessories) |

---

### 9️⃣ `screens/favorite_screen.dart` — شاشة المفضلة

**ما هو؟** تعرض قائمة المنتجات التي ضغط عليها المستخدم ❤️.

```
FavoriteScreen
├── إذا القائمة فارغة → _emptyState()  (أيقونة + رسالة)
└── إذا فيها منتجات → ListView.builder
    └── كل بطاقة تحتوي:
        ├── Image.network() / Image.asset()
        ├── 🗑️ زر حذف → fav.removeFromFavorites(id)
        └── 🛒 زر إضافة للسلة → cart.addToCart(product)
```

> **مهم:** هذه الشاشة لا تجلب بيانات من الإنترنت. تقرأ مباشرة من `FavoriteProvider`.

---

### 🔟 `screens/product_detail_screen.dart` — تفاصيل المنتج

**ما هو؟** تفتح عند الضغط على أي منتج وتعرض كل تفاصيله.

```
ProductDetailScreen(product: p)
├── Hero Image (340px)          ← صورة كبيرة في الأعلى
│   ├── ← زر الرجوع
│   ├── ❤️ زر المفضلة
│   └── Category Badge
├── Product Name
├── Price Row (سعر + سعر قديم + نسبة الخصم)
├── Description
├── Info Chips (Delivery, Genuine, Returns, Support)
├── [ADD TO CART] زر رئيسي
└── [ADD TO FAVORITES] زر ثانوي
```

---

### 1️⃣1️⃣ `screens/cart_screen.dart` — شاشة السلة

**ما هو؟** تعرض المنتجات في السلة مع إمكانية تغيير الكميات والحذف.

```
CartScreen
├── إذا فارغة → رسالة "Your cart is empty"
└── إذا فيها منتجات:
    ├── ListView.builder → بطاقة لكل منتج
    │   ├── صورة + اسم + سعر
    │   └── أزرار [−] [quantity] [+] [🗑️]
    └── Order Summary
        ├── Subtotal
        ├── Shipping (Free)
        └── [Checkout] زر
```

---

### 1️⃣2️⃣ `widgets/bottom_nav_bar.dart`

شريط التنقل السفلي - يحتوي على 4 أيقونات مع شارات (Badges) تُظهر عدد المنتجات.

---

## 🧠 أهم المفاهيم المكتسبة من هذا التطبيق

---

### 📌 المفهوم 1: State Management بـ Provider

```dart
// ChangeNotifier = class قادر على إخبار الـ Widgets بأن البيانات تغيرت
class FavoriteProvider extends ChangeNotifier {
  void toggleFavorite(Product p) {
    // ... تعديل البيانات
    notifyListeners(); // ← أخبر كل widget يستمع أن يُعيد البناء
  }
}

// في الـ Widget:
final fav = Provider.of<FavoriteProvider>(context);
fav.isFavorite(product) // ← يقرأ البيانات
fav.toggleFavorite(p)   // ← يعدل البيانات + يُحدث الـ UI تلقائياً
```

---

### 📌 المفهوم 2: Factory Constructors والـ Serialization

```dart
// JSON → Object (Deserialization)
factory Product.fromJson(Map<String, dynamic> json) {
  return Product(name: json['title'], ...);
}

// Object → JSON (Serialization)
Map<String, dynamic> toFavJson() => {'id': id, 'name': name, ...};

// الاستخدام:
final products = jsonList.map((e) => Product.fromJson(e)).toList();
final json = product.toFavJson();
```

---

### 📌 المفهوم 3: Async/Await وإدارة حالات التحميل

```dart
// الحالات الثلاث لأي عملية شبكية:
bool _isLoading = true;   // ⏳ جاري التحميل
bool _isOffline = false;  // 📴 بدون إنترنت
List<Product> _products = []; // ✅ البيانات

// في الـ build:
if (_isLoading)
  CircularProgressIndicator()   // عرض دوار التحميل
else if (_products.isEmpty)
  Text('No products')           // لا توجد بيانات
else
  ListView.builder(...)         // عرض البيانات
```

---

### 📌 المفهوم 4: Error Handling (معالجة الأخطاء)

```dart
try {
  // كود قد يفشل
  final response = await http.get(uri).timeout(Duration(seconds: 10));
  
} on SocketException {
  // لا يوجد إنترنت
  return _loadFromCache(key);
  
} on TimeoutException {
  // انتهت مهلة الاتصال
  return _loadFromCache(key);
  
} on FileSystemException {
  // خطأ في قراءة/كتابة الملف
  return ProductFetchResult(products: [], isOffline: true);
  
} catch (e) {
  // أي خطأ آخر غير متوقع
  print('Error: $e');
}
```

---

### 📌 المفهوم 5: Local File Storage

```dart
// الخطوات الثلاث للحفظ المحلي:

// 1. الحصول على مسار الملف
final dir = await getApplicationDocumentsDirectory();
final file = File('${dir.path}/favorites.json');

// 2. الكتابة
await file.writeAsString(jsonEncode(data));

// 3. القراءة
final content = await file.readAsString();
final data = jsonDecode(content) as List<dynamic>;
```

---

### 📌 المفهوم 6: Caching Pattern (نمط التخزين المؤقت)

```
كل طلب ناجح → حفظ الرد في ملف محلي
كل طلب فاشل  → قراءة الملف المحلي بدلاً منه
```

```dart
// Cache-First Strategy:
Future<ProductFetchResult> fetchProducts(String url) async {
  try {
    final response = await http.get(...);     // جرب الشبكة أولاً
    _saveToCache(products);                   // احفظ النتيجة
    return ProductFetchResult(isOffline: false);
  } catch (_) {
    return _loadFromCache(key);              // ارجع للكاش عند الفشل
  }
}
```

---

### 📌 المفهوم 7: Widget Composition (تركيب الـ Widgets)

```
تطبيق Flutter = شجرة من الـ Widgets

Scaffold
├── body: Column
│   ├── _buildHeader()      ← Widget خاص بالهيدر
│   ├── _categoryChips()    ← Widget خاص بالفئات
│   └── _productRow()       ← Widget خاص بقائمة المنتجات
│       └── _card(product)  ← Widget خاص بالبطاقة
└── bottomNavigationBar
```

> **المبدأ:** قسّم الـ UI لوظائف صغيرة مستقلة. كل دالة تبني جزءاً واحداً فقط.

---

### 📌 المفهوم 8: MultiProvider والحقن (Dependency Injection)

```dart
// بدلاً من إنشاء Provider جديد في كل مكان:
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => CartProvider()),
    ChangeNotifierProvider.value(value: favoriteProvider), // ← instance موجود
  ],
  child: MaterialApp(...),
)

// الآن في أي شاشة في التطبيق:
final cart = Provider.of<CartProvider>(context);
final fav  = Provider.of<FavoriteProvider>(context);
```

---

## 📊 ملخص التدفق الكامل (One-Page Summary)

```
المستخدم يفتح التطبيق
         ↓
main() يحمّل المفضلة من favorites.json
         ↓
HomeScreen.initState() يستدعي _loadProducts('All')
         ↓
ProductService.fetchProducts(url)
         ↓
   ┌─────┴─────┐
 إنترنت؟      لا إنترنت؟
   ↓              ↓
HTTP GET      قراءة cached_all.json
DummyJSON          ↓
   ↓          ProductFetchResult(isOffline: true)
Parse JSON         ↓
   ↓          عرض Banner "Offline mode"
Save to cache
   ↓
عرض المنتجات في Grid/List
         ↓
المستخدم يضغط ❤️
         ↓
FavoriteProvider.toggleFavorite()
         ↓
حفظ في favorites.json
         ↓
notifyListeners() → تحديث كل Widgets تستمع
```

---

> 💡 **الخلاصة:** هذا التطبيق يطبق 3 طبقات أساسية في تطوير التطبيقات:
> - **Data Layer** (Product Model + ProductService) — كيف تُجلب البيانات وتُخزَّن
> - **State Layer** (Providers) — كيف تُدار البيانات وتُوزَّع
> - **UI Layer** (Screens + Widgets) — كيف تُعرض البيانات للمستخدم
