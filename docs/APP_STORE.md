# App Store Notes / ملاحظات App Store

## English

The current open-source build is intended for direct distribution outside the Mac App Store after Developer ID signing and notarization.

For a Mac App Store version, the app should be adjusted:

- Enable App Sandbox.
- Remove administrator cleanup.
- Make `/Library/Updates` review-only or remove it.
- Use user-selected folders and security-scoped bookmarks for persistent access.
- Avoid broad automatic scanning outside the app container unless the user grants access.
- Keep notification reminders optional.

## العربية

النسخة الحالية موجهة للتوزيع المباشر خارج Mac App Store بعد توقيع Developer ID والتوثيق من Apple.

لنسخة Mac App Store، يفضل تعديل التطبيق كالتالي:

- تفعيل App Sandbox.
- إزالة تنظيف صلاحيات المدير.
- جعل `/Library/Updates` للعرض فقط أو حذفه.
- استخدام مجلدات يختارها المستخدم وsecurity-scoped bookmarks للوصول المستمر.
- تجنب الفحص الواسع خارج حاوية التطبيق إلا بعد إذن واضح من المستخدم.
- إبقاء تنبيهات الأذكار اختيارية.
