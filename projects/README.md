# مجلد تسليم مشاريع المتدربين — BarberGo (`projects/`)

يُخصَّص هذا المجلد لتسليم **نسخة مستقلة وكاملة لكل متدرب** من مشروع **BarberGo** من وجهة نظره الهندسية والتصميمية، بحيث يظهر مشروع كل متدرب بشكل منفصل تماماً عن بقية زملائه.

---

## هيكل المجلدات المطلوب
ينشئ كل متدرب مجلداً واحداً فقط باسم حسابه على GitHub داخل `projects/`:

```text
projects/
├── <student-1-username>/      # مشروع Flutter كامل ومستقل للمتدرب الأول
│   ├── lib/
│   ├── test/
│   ├── pubspec.yaml
│   └── README.md
├── <student-2-username>/      # مشروع Flutter كامل ومستقل للمتدرب الثاني
└── ...
```

---

## خطوات البدء والتسليم (التزم بها بدقة)

1. **اسحب آخر تحديث لفرع `develop` وأنشئ فرعك المستقل:**
   ```bash
   git checkout develop
   git pull origin develop
   git checkout -b project/<your-github-username>
   ```
2. **أنشئ مشروع Flutter الخاص بك داخل مجلدك فقط:**
   ```bash
   cd projects
   fvm flutter create <your-github-username>
   ```
   *(أو أنشئ المجلد `projects/<your-github-username>/` وضع مشروعك بداخله مباشرة).*
3. **المرجع الأساسي والاسترشادي:**
   - **وثيقة المتطلبات:** [docs/barbergo_system_analysis.md](../docs/barbergo_system_analysis.md)
   - **الفيديو المسجّل** الذي يستعرض المطلوب وتفاصيل الواجهات.
   - **النسخة الاسترشادية للواجهات (للمعاينة فقط):** موجودة على الفرع المستقل `feat/flutter-base-ui` *(غير مدموج ومخصص للاسترشاد فقط — صمّم ونفّذ مشروعك بأسلوبك ورؤيتك الخاصة)*.
4. **ارفع عملك باستمرار وافتح Pull Request إلى `develop`:**
   ```bash
   git add projects/<your-github-username>
   git commit -m "feat(<your-github-username>): ..."
   git push -u origin project/<your-github-username>
   ```
   - افتح **Pull Request** من فرعك `project/<your-github-username>` إلى فرع **`develop`** (وليس `main`).
   - أضف في وصف الـ PR رقم الـ Issue (`Closes #<id>`) ولقطات شاشة من تطبيقك.

---

## قواعد إلزامية
- ✅ **مسموح لك بالتعديل داخل `projects/<your-github-username>/` فقط.**
- ❌ **ممنوع تماماً** تعديل أو حذف مجلد أي متدرب آخر.
- ❌ **ممنوع تماماً** تعديل `docs/barbergo_system_analysis.md` أو ملفات `.github/`.
- ❌ **ممنوع رفع** مجلدات البناء (`build/`, `.dart_tool/`, `.fvm/`) أو أي ملفات أسرار (`.env`, `secrets.md`).
- ✅ تأكد قبل فتح أو تحديث الـ PR من نجاح `fvm flutter analyze` و`fvm flutter test` داخل مجلد مشروعك.
