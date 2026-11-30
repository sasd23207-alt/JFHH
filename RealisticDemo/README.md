# Realistic Demo (Godot 4.3 / Android)

لعبة تجريبية: شخصية وطريق وسيارات وأشجار وعشب وانفجارات، مبنية بمحرك Godot 4.3
بوضع التوافق (Compatibility) عشان تشتغل على جوالات متوسطة مثل Galaxy A23.

## بناء ملف APK على GitHub (بدون تثبيت أي شي على جهازك)
1. أنشئ مستودع جديد على GitHub (Repository).
2. ارفع كل محتويات هذا المجلد، وانتبه إن مجلد `.github` يترفع (مجلد مخفي).
   إذا ما ترفع: من GitHub اختر Add file > Create new file، اكتب المسار
   `.github/workflows/android.yml` وانسخ داخله محتوى الملف `android-workflow.yml`.
3. افتح تبويب **Actions** > **Build Android APK** > **Run workflow**.
4. بعد ما يخلص (5 إلى 10 دقائق) افتح التشغيل ونزّل **RealisticDemo-apk** من قسم Artifacts.
5. فك الضغط وثبّت `RealisticDemo.apk` على جوالك.

السكربت `tools/fetch_assets.sh` ينزّل خامات مجانية أثناء البناء. لو فشل التحميل، اللعبة تشتغل بخامات بديلة مدمجة.

## تحسين الجودة بأصول حقيقية
ضع الأصول المرخصة المناسبة داخل مجلدات assets:
- `assets/characters/player.glb`
- `assets/models/car.glb`
- `assets/textures/ground_diff.jpg` وملحقاتها
- `assets/textures/road_diff.jpg`

## تجربة على الكمبيوتر
ثبّت Godot 4.3، افتح المجلد، واضغط F5. الحركة WASD، الجري Shift، القفز Space، الانفجار E.
على الجوال: عصا في اليسار، اسحب باليمين للكاميرا، وأزرار JUMP وBOOM.
