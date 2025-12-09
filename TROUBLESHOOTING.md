# خطوات تشخيص مشكلة الأزرار

## الخطوة 1: تنظيف المشروع
```bash
cd example
flutter clean
flutter pub get
```

## الخطوة 2: توصيل الجهاز والتحقق منه
```bash
# تحقق من أن الجهاز متصل
flutter devices

# يجب أن ترى جهاز Android في القائمة
```

## الخطوة 3: تشغيل التطبيق مع مراقبة الـ Logs
افتح نافذتين من الـ Terminal:

### النافذة الأولى: تشغيل التطبيق
```bash
cd example
flutter run
```

### النافذة الثانية: مراقبة Android Logs
```bash
adb logcat | findstr "NativeEncryptedStorage flutter"
```

## الخطوة 4: اختبار الأزرار
بعد تشغيل التطبيق:

1. **اضغط على زر "Encryption Test" (الأخضر)**
   - يجب أن ترى في الـ logs:
     ```
     🟢 Encryption button clicked!
     🔵 _testEncryption called!
     🔵 Key: your_key, Value: kmnbvgfty765rfd
     🔵 Calling native write...
     🔵 onMethodCall received: write
     🔵 Processing write method
     🔵 Encrypting and saving: key=your_key
     🟢 Write successful
     🟢 Native write completed successfully!
     🟢 UI updated with success message
     ```

2. **اضغط على زر "Decryption Test" (الأحمر)**
   - يجب أن ترى في الـ logs:
     ```
     🔴 Decryption button clicked!
     🔵 _testDecryption called!
     🔵 Key: your_key
     🔵 Calling native read...
     🔵 onMethodCall received: read
     🔵 Processing read method
     🔵 Loading and decrypting: key=your_key
     🟢 Read successful: value=kmnbvgfty765rfd
     🟢 Native read completed! Result: kmnbvgfty765rfd
     🟢 UI updated with decryption result
     ```

3. **اضغط على زر "Show Encrypted Data" (البرتقالي)**
   - يجب أن ترى:
     ```
     🟠 Show Encrypted Data button clicked!
     ```

## ما الذي نبحث عنه؟

### السيناريو 1: لا ترى أي logs عند الضغط على الأزرار
**المشكلة**: الأزرار لا تستجيب للضغط
**الحلول المحتملة**:
- تأكد من أن التطبيق يعمل على الجهاز الصحيح
- أعد تشغيل التطبيق بعد عمل `flutter clean`
- تأكد من أن الشاشة لا تحتوي على overlay يمنع اللمس

### السيناريو 2: ترى logs الضغط لكن لا ترى logs من Native
**المشكلة**: الاتصال بين Flutter و Android لا يعمل
**الحلول المحتملة**:
- تحقق من اسم القناة (Channel Name)
- تأكد من أن الـ Plugin مسجل بشكل صحيح
- أعد بناء المشروع بالكامل

### السيناريو 3: ترى logs خطأ (🔴)
**المشكلة**: هناك خطأ في الكود
**الحل**: شارك رسالة الخطأ الكاملة

### السيناريو 4: ترى كل الـ logs لكن الـ UI لا يتحدث
**المشكلة**: مشكلة في `setState`
**الحل**: تحقق من أن الـ Widget لا يزال mounted

## ملاحظات مهمة
- تأكد من أن الجهاز في وضع Developer Mode
- تأكد من تفعيل USB Debugging
- إذا كنت تستخدم emulator، تأكد من أنه يعمل بشكل صحيح
