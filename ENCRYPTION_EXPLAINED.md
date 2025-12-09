# 🔐 شرح نظام التشفير - Native Encrypted Storage

## 📋 المفاهيم الأساسية

### 1. ما الذي يتم تشفيره؟
**يتم تشفير القيمة (Value) فقط**، أما المفتاح (Key) فيُستخدم كـ identifier للوصول للبيانات.

```dart
storage.write(
  key: "user_token",        // ← لا يتم تشفيره (يُستخدم للبحث)
  value: "abc123xyz"        // ← يتم تشفيره ✅
);
```

---

## 🔄 رحلة البيانات من التشفير للفك

### مثال عملي:

#### 📝 البيانات الأصلية:
```
Key   = "user_token"
Value = "1234Token"
```

#### 🔒 عملية التشفير (Encryption):

```
Step 1: Flutter يرسل البيانات
┌─────────────────────────────┐
│ Key: "user_token"           │
│ Value: "1234Token"          │
└─────────────────────────────┘
         ↓
         
Step 2: Android يستقبل البيانات
┌─────────────────────────────┐
│ NativeEncryptedStorage      │
│ onMethodCall("write")       │
└─────────────────────────────┘
         ↓
         
Step 3: الحصول على مفتاح التشفير من Keystore
┌─────────────────────────────┐
│ Android Keystore            │
│ ├─ AES-256 Key              │
│ └─ محمي بالهاردوير         │
└─────────────────────────────┘
         ↓
         
Step 4: التشفير باستخدام AES-GCM
┌─────────────────────────────┐
│ Input: "1234Token"          │
│ Algorithm: AES/GCM/NoPadding│
│ Key Size: 256 bits          │
│ IV: Random 12 bytes         │
└─────────────────────────────┘
         ↓
         
Step 5: دمج IV مع البيانات المشفرة
┌─────────────────────────────┐
│ [IV (12 bytes)]             │
│ [Encrypted Data]            │
│ [Authentication Tag]        │
└─────────────────────────────┘
         ↓
         
Step 6: تحويل إلى Base64
┌─────────────────────────────┐
│ "kJ8fH2x9..." (Base64)      │
└─────────────────────────────┘
         ↓
         
Step 7: التخزين في SharedPreferences
┌─────────────────────────────┐
│ SharedPreferences           │
│ "user_token" → "kJ8fH2x9..."│
└─────────────────────────────┘
```

#### 🔓 عملية فك التشفير (Decryption):

```
Step 1: Flutter يطلب البيانات
┌─────────────────────────────┐
│ storage.read(               │
│   key: "user_token"         │
│ )                           │
└─────────────────────────────┘
         ↓
         
Step 2: Android يقرأ من SharedPreferences
┌─────────────────────────────┐
│ SharedPreferences           │
│ "user_token" → "kJ8fH2x9..."│
└─────────────────────────────┘
         ↓
         
Step 3: تحويل من Base64
┌─────────────────────────────┐
│ [IV + Encrypted Data]       │
└─────────────────────────────┘
         ↓
         
Step 4: فصل IV عن البيانات المشفرة
┌─────────────────────────────┐
│ IV: First 12 bytes          │
│ Encrypted: Remaining bytes  │
└─────────────────────────────┘
         ↓
         
Step 5: الحصول على مفتاح التشفير من Keystore
┌─────────────────────────────┐
│ Android Keystore            │
│ └─ Same AES-256 Key         │
└─────────────────────────────┘
         ↓
         
Step 6: فك التشفير
┌─────────────────────────────┐
│ Cipher.DECRYPT_MODE         │
│ Using IV + Key              │
└─────────────────────────────┘
         ↓
         
Step 7: النتيجة النهائية
┌─────────────────────────────┐
│ "1234Token"                 │
└─────────────────────────────┘
         ↓
         
Step 8: إرجاع النتيجة لـ Flutter
┌─────────────────────────────┐
│ result.success("1234Token") │
└─────────────────────────────┘
```

---

## 🔐 التفاصيل التقنية

### 1. خوارزمية التشفير:
```
Algorithm: AES (Advanced Encryption Standard)
Mode: GCM (Galois/Counter Mode)
Padding: NoPadding
Key Size: 256 bits
IV Size: 12 bytes (96 bits)
Tag Length: 128 bits
```

### 2. أين يتم تخزين ماذا؟

#### Android Keystore (محمي بالهاردوير):
```kotlin
Alias: "native_encrypted_storage_key"
Type: AES Secret Key
Size: 256 bits
Purpose: ENCRYPT | DECRYPT
User Authentication: Not Required
```

#### SharedPreferences (ملف XML):
```xml
<!-- /data/data/com.example.app/shared_prefs/native_encrypted_storage_prefs.xml -->
<map>
    <string name="user_token">kJ8fH2x9Abc123...</string>
    <string name="password">xY9zW8vU7tS6...</string>
</map>
```

---

## 🎯 أمثلة عملية

### مثال 1: تخزين Token
```dart
// تشفير وتخزين
await storage.write(
  key: 'auth_token',
  value: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
);

// ما يتم تخزينه فعلياً:
// SharedPreferences["auth_token"] = "A8fK2mN9pQ3rT5vX7..."
//                                     ↑ مشفر بـ AES-256
```

### مثال 2: تخزين كلمة مرور
```dart
// تشفير وتخزين
await storage.write(
  key: 'user_password',
  value: 'MySecretPassword123!'
);

// ما يتم تخزينه فعلياً:
// SharedPreferences["user_password"] = "B9gL3nO0qR4sU6wY8..."
//                                       ↑ مشفر بـ AES-256
```

### مثال 3: قراءة البيانات
```dart
// قراءة وفك التشفير
final token = await storage.read(key: 'auth_token');
print(token); // "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
              // ↑ تم فك التشفير تلقائياً
```

---

## 🛡️ مستويات الأمان

### المستوى 1: التشفير
- ✅ AES-256-GCM (أقوى خوارزمية تشفير متاحة)
- ✅ IV عشوائي لكل عملية تشفير
- ✅ Authentication Tag للتحقق من سلامة البيانات

### المستوى 2: حماية المفتاح
- ✅ المفتاح محفوظ في Android Keystore
- ✅ محمي بالهاردوير (Hardware-backed)
- ✅ لا يمكن استخراجه من الجهاز
- ✅ لا يمكن نسخه أو تصديره

### المستوى 3: حماية البيانات
- ✅ البيانات مشفرة في SharedPreferences
- ✅ حتى لو حصل أحد على ملف SharedPreferences، لن يستطيع فك التشفير
- ✅ المفتاح موجود فقط في Keystore الخاص بالتطبيق

---

## 📊 مقارنة: قبل وبعد التشفير

### قبل التشفير (غير آمن):
```xml
<!-- SharedPreferences -->
<string name="user_token">1234Token</string>
<string name="password">MyPassword123</string>
```
❌ أي شخص يصل للملف يقرأ البيانات مباشرة!

### بعد التشفير (آمن):
```xml
<!-- SharedPreferences -->
<string name="user_token">kJ8fH2x9Abc123XyZ456...</string>
<string name="password">pQ3rT5vX7wY9zAb2Cd4...</string>
```
✅ البيانات مشفرة ولا يمكن قراءتها بدون المفتاح من Keystore!

---

## 🔬 كيف تتحقق من التشفير؟

### استخدم زر "Show Encrypted Data":
```dart
// عند الضغط على الزر، سترى:
Encryption Data (Base64):
kJ8fH2x9Abc123XyZ456pQ3rT5vX7wY9zAb2Cd4...

// هذا هو "1234Token" بعد التشفير!
// لاحظ أنه غير قابل للقراءة تماماً
```

---

## 💡 نصائح مهمة

### ✅ استخدم هذا النظام لـ:
- 🔑 Tokens (JWT, OAuth, etc.)
- 🔒 Passwords
- 📧 Email addresses
- 📱 Phone numbers
- 💳 Payment information
- 🆔 User IDs
- 🔐 API Keys
- 📝 أي بيانات حساسة

### ❌ لا تستخدمه لـ:
- 📊 بيانات كبيرة جداً (> 1MB)
- 🗄️ قواعد بيانات كاملة
- 📁 ملفات
- 🖼️ صور

---

## 🎓 خلاصة

1. **ما يتم تشفيره**: القيمة (Value) فقط
2. **كيف يتم التشفير**: AES-256-GCM
3. **أين يُخزن المفتاح**: Android Keystore (محمي بالهاردوير)
4. **أين تُخزن البيانات**: SharedPreferences (مشفرة)
5. **مستوى الأمان**: عالي جداً ✅

**النتيجة**: بياناتك آمنة تماماً! 🛡️
