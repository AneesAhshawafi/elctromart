# 📊 دليل تدفق البيانات في ElectroMart (Data Flow Guide)

يستعرض هذا المستند تفاصيل تدفق وإدارة البيانات داخل تطبيق **ElectroMart** بعد الترحيل الكامل إلى قاعدة بيانات **Google Cloud Firestore**. ويشمل ذلك استخدام المزامنة الفورية (Real-time Streams)، والتعامل الذكي مع حالات الاتصال بالإنترنت، ومزامنة المفضلة السحابية الخاصة بكل مستخدم.

---

## 🗺️ الهيكل العام للبيانات (Data Architecture Overview)

يعتمد التطبيق على بنية برمجية ثلاثية الطبقات (**Architecture Layers**) لضمان فصل المسؤوليات وتوفير أقصى مرونة:

```mermaid
graph TD
    UI[طبقة العرض والواجهات UI Screen / Widgets]
    Provider[طبقة إدارة الحالة State Providers]
    Service[طبقة الخدمات والربط السحابي Services / Repository]
    Firestore[قاعدة بيانات السحابة Firestore DB]
    
    UI <-->|استماع واستدعاء| Provider
    UI <-->|استماع مباشر للبث| Firestore
    Provider <-->|عمليات الكتابة والطلب| Firestore
    Service --->|ملقم البيانات Seeder| Firestore
    
    classDef main fill:#0c1e35,color:#fff,stroke:#f04e23,stroke-width:2px;
    classDef cloud fill:#7b3a00,color:#fff,stroke:#fff,stroke-width:1px;
    class UI,Provider,Service main;
    class Firestore cloud;
```

---

## 1️⃣ تدفق التشغيل الأول والملقم التلقائي (Startup & Seeding Flow)

عند فتح التطبيق لأول مرة، يتم التأكد من تهيئة Firebase ومصادقة المستخدم، والتحقق التلقائي من توفر الكتالوج لملئه بمنتجات مميزة فوراً:

### 🔄 المخطط التدفقي لتهيئة التشغيل:

```mermaid
sequenceDiagram
    autonumber
    participant App as نقطة البداية main()
    participant Firebase as بيئة عمل Firebase
    participant Provider as FavoriteProvider
    participant DB as Cloud Firestore (products)
    participant Seeder as ProductService Seeder

    App->>Firebase: تهيئة الاتصال السحابي (initializeApp)
    App->>Provider: إنشاء واستماع لحالة المستخدم (authStateChanges)
    App->>Seeder: استدعاء seedDatabaseIfEmpty()
    Seeder->>DB: تحقق هل توجد منتجات؟ (limit 1)
    
    alt قاعدة البيانات فارغة ❌
        Seeder->>DB: رفع 12 منتجًا إلكترونيًا مميزًا
        Note over Seeder,DB: صور عالية الدقة من Unsplash + أسعار وخصومات
    else قاعدة البيانات ممتلئة ✅
        Note over Seeder,DB: تخطي عملية الملقّم تلقائيًا
    end
```

> [!NOTE]
> يضمن الملقم التلقائي حصول المستخدم على تجربة بصرية مذهلة بمجرد تشغيل التطبيق دون الحاجة لرفع يدوي مسبق للمنتجات.

---

## 2️⃣ بث المنتجات والتعامل الذكي مع الشبكة (Products Stream & Debounce Flow)

هذا هو تدفق عرض المنتجات في الشاشة الرئيسية وشاشة الفئات، وهو مدعوم بآلية **منع وميض الأوفلاين المؤقت (Anti-Flashing Debounce)** للتغلب على كاش Firestore الأولي:

### 🔄 المخطط التدفقي لمعالجة اتصال الشبكة:

```mermaid
graph TD
    Start[بدء الاستماع للبثsnapshots] --> CacheSnapshot[وصول لقطة بيانات الكاش الأولى]
    CacheSnapshot --> SetTimer[بدء مؤقت ذكي Timer لمدة 1 ثانية]
    
    SetTimer --> CheckServer{هل استجاب الخادم السحابي خلال ثانية؟}
    
    CheckServer -- نعم متصل أونلاين ✅ --> ServerSnapshot[وصول لقطة بيانات السيرفر]
    ServerSnapshot --> CancelTimer[إلغاء المؤقت الذكي فوراً]
    CancelTimer --> KeepOnline[إبقاء حالة الاتصال Active Online]
    KeepOnline --> NormalUI[عرض المنتجات دون أي وميض أو تنبيهات]
    
    CheckServer -- لا منقطع أوفلاين ❌ --> Timeout[انتهاء المؤقت السنوي]
    Timeout --> SetOffline[تحويل حالة التطبيق لـ isOffline = true]
    SetOffline --> ShowOfflineUI[عرض لافتة الأوفلاين العلوية ورسالة تنبيه عائمة]
    
    ShowOfflineUI --> Retry[الضغط على Retry أو عودة الإنترنت تلقائياً]
    Retry --> ServerSnapshot
    
    classDef online fill:#0c1e35,color:#fff,stroke:#2e7d32,stroke-width:2px;
    classDef offline fill:#7b3a00,color:#fff,stroke:#ff8f00,stroke-width:2px;
    class KeepOnline,NormalUI online;
    class SetOffline,ShowOfflineUI offline;
```

### 📄 فكرة الكود البرمجي المطبق:
لتفادي تحويل التطبيق لوضع الأوفلاين لمجرد أن أول استجابة تأتي من الكاش المحلي بسرعة، قمنا بإدخال مؤقت تأخيري:
1. يتم فلترة المنتجات على الخادم سحابياً عبر الاستعلام `.where()`.
2. يتم تشغيل البث باستخدام `snapshots(includeMetadataChanges: true)` لاستقبال تحديث تغير مصدر البيانات.
3. يتم إرجاء إشهار حالة الأوفلاين لـ `1 ثانية`؛ فإذا تم الاتصال بالسيرفر خلالها، يتم إلغاء العملية بصمت لضمان تجربة سلسة وخالية من المتاعب.

---

## 3️⃣ مزامنة المفضلة السحابية (Cloud Favorites Synchronization Flow)

عند تفاعل المستخدم بالضغط على زر المفضلة ❤️، تتم مزامنة الإجراءات فوراً مع الحساب السحابي بشكل مخصص وآمن لكل مستخدم على حدة.

### 🔄 المخطط التدفقي للمزامنة الحية للمفضلة:

```mermaid
sequenceDiagram
    autonumber
    participant UI as واجهة المستخدم (بطاقة المنتج)
    participant FavProvider as موفر المفضلة FavoriteProvider
    participant SubCollection as وثيقة المستخدم الفرعية (favorites)
    participant UserDoc as وثيقة المستخدم الرئيسية (users/{userId})

    UI->>FavProvider: الضغط على زر القلب ❤️ (toggleFavorite)
    
    alt المنتج غير موجود بالمفضلة ➕
        FavProvider->>SubCollection: إضافة المنتج بصيغته المصغرة set()
        FavProvider->>UserDoc: تسجيل التعريف + زيادة العداد update(favoritesCount +1)
    else المنتج موجود مسبقاً بالعامة ➖
        FavProvider->>SubCollection: حذف وثيقة المنتج delete()
        FavProvider->>UserDoc: خفض العداد update(favoritesCount -1)
    end
    
    SubCollection-->>FavProvider: تحديث فوري للبث الحي (snapshots listener)
    FavProvider-->>UI: notifyListeners() تحديث شكل القلب والعداد بالواجهة فوراً
```

> [!IMPORTANT]
> يتم تخزين بيانات المفضلة بصيغة مصغرة (المعرّف، الاسم، السعر، الصورة) لتحسين أداء القراءة وتقليل حجم البيانات المنقولة والعمليات على خوادم Firestore، مع الاحتفاظ بـ `favoritesCount` في المستند الرئيسي لإحصائيات المستخدم.

---

## 🏆 ملخص الاستفادة البنيوية (Summary of Architectural Benefits)

* **الكاش التلقائي (Offline-First)**: يستمر التطبيق بالعمل وعرض قائمة المنتجات والمفضلة بكفاءة مطلقة حتى مع انقطاع الإنترنت الكامل، معتمداً على الكاش المحلي لـ Firestore.
* **الأداء الاقتصادي (Payload Optimization)**: تقليل العمليات السحابية عبر حفظ بيانات المفضلة بصيغة مختصرة بدلاً من رفع الاستجابة الكاملة للكتالوج.
* **تكامل الإشعارات التفاعلية (Rich Micro-interactions)**: تفاعل فوري ومنع الوميض عند استعلام البيانات، مع توفير مؤشر أخضر عائم مبهج عند العودة لوضع الاتصال التام بالإنترنت.
