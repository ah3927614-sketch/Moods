# احساسِ حدیث (Ehsaas-e-Hadees)

موڈ کے مطابق مستند احادیث اور واقعات، پُرسکون آوازوں اور خوبصورت اردو UI کے ساتھ۔

## فیچرز (Features)
- **6 موڈز:** خوش، اداس، سکون، غصہ، پریشان، تھکا ہوا
- **مستند اردو احادیث و واقعات:** ہر موڈ کے لیے 3 مستند واقعات مع عربی متن، اردو تفصیل، خلاصہ/پیغام، راوی اور حوالہ (صحیح بخاری، صحیح مسلم، سنن ابی داؤد، جامع ترمذی وغیرہ)
- **پُرسکون بیک گراؤنڈ آوازیں:** ہر موڈ کی اپنی ambient audio + اضافی آوازیں (`ocean_dusk.mp3`, `thunder_clap.mp3`)
- **خوبصورت UI:** اینیمیٹڈ موڈ بیک گراؤنڈز، چمکتے ہوئے Orbs، ساکورا پتوں کی اینیمیشن، اور گلاس مارفک کارڈز
- **پسندیدہ، کاپی اور شیئر:** واقعات کو محفوظ (Bookmark)، کاپی اور شیئر کرنے کی سہولت + فونٹ سائز ایڈجسٹمنٹ

## APK بنانے کا طریقہ (How to Build APK)

### طریقہ 1: لوکل پی سی پر (اگر Flutter انسٹال ہو)
```bash
flutter create --platforms=android --org com.ehsaas.ahadees .
flutter pub get
dart run flutter_launcher_icons
flutter build apk --release --split-per-abi
```
تیار APK یہاں ملے گی:
`build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`

### طریقہ 2: بغیر Flutter انسٹال کیے (GitHub Actions)
اس پروجیکٹ میں `.github/workflows/build-apk.yml` شامل ہے۔ اگر آپ اسے GitHub repository پر push کریں تو GitHub خودکار طریقے سے APK build کر کے Artifacts میں دے دے گا۔
