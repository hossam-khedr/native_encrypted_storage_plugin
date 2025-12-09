@echo off
echo ========================================
echo   مراقبة Logs للتطبيق
echo ========================================
echo.
echo جاري مراقبة الـ logs...
echo اضغط Ctrl+C للخروج
echo.
echo ========================================
echo.

adb logcat -c
adb logcat | findstr "NativeEncryptedStorage flutter 🔵 🟢 🔴 🟠 ⚠️"
