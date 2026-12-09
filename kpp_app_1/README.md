# Job Tracker (kpp_app_1)

Кросплатформний застосунок «Трекер пошуку роботи» (Flutter, цільова платформа — Android).

Дві ролі, які обираються під час реєстрації:

- **Пошукач роботи** — каталог вакансій із пошуком, фільтром і сортуванням, подання заявок,
  відстеження етапів розгляду, підтвердження співбесід.
- **Роботодавець** — профіль компанії, публікація та редагування вакансій, перегляд кандидатів,
  зміна етапів заявок, призначення співбесід.

## Технології

- Firebase Authentication — реєстрація, вхід, відновлення та зміна пароля;
- Cloud Firestore — профілі, компанії, вакансії, заявки, співбесіди
  (синхронізація в реальному часі через Stream);
- Firebase Storage — резюме кандидатів і фото профілю;
- Firebase Analytics, Crashlytics;
- керування станом — `flutter_bloc` (Cubit);
- файли — `file_picker`, `image_picker`, `path_provider`, `open_filex`.

Правила доступу: `firestore.rules`, `storage.rules`.

## Демо-акаунти

Під час першого запуску застосунок у фоні створює демо-акаунти з даними
(`lib/data/demo/demo_seeder.dart`). Пароль для всіх — `Demo12345`.

| Email | Роль |
|---|---|
| hr.brighttech@example.com | роботодавець (BrightTech: кандидати, співбесіди) |
| jobs.novapay@example.com | роботодавець (NovaPay Systems) |
| careers.lumen@example.com | роботодавець (Lumen Labs) |
| olena.koval@example.com | пошукач (заявки на різних етапах, співбесіди) |
| andrii.melnyk@example.com | пошукач |
| mariia.shevchuk@example.com | пошукач |

## Структура `lib/`

```
lib/
├── main.dart                 # ініціалізація Firebase і Crashlytics
├── app.dart                  # MaterialApp, провайдери, вибір екрана за роллю
├── core/                     # тема, валідатори, форматування дат, спільні віджети
├── data/
│   ├── demo/                 # створення демо-акаунтів
│   ├── models/               # Company, Vacancy, JobApplication, Interview, UserProfile
│   └── repositories/         # Auth, User, JobBoard (Firestore), FileStorage
├── logic/                    # Cubit-и та стани (auth, profile, company, vacancies, ...)
└── ui/
    ├── auth/                 # вхід, реєстрація, відновлення пароля
    ├── common/               # профіль, співбесіди, перегляд вакансії
    ├── seeker/               # екрани пошукача
    └── employer/             # екрани роботодавця
```

## Запуск

```bash
flutter pub get
flutter run
flutter test
```
