# Job Tracker (kpp_app_1)

Кросплатформний застосунок «Трекер пошуку роботи» (Flutter, цільова платформа — Android).

Дві ролі, які обираються під час реєстрації:

- **Пошукач роботи** — каталог вакансій із пошуком, фільтром і сортуванням, подання заявок,
  відстеження етапів розгляду, підтвердження співбесід.
- **Роботодавець** — профіль компанії, публікація та редагування вакансій, перегляд кандидатів,
  зміна етапів заявок, призначення співбесід.

## Технології

- Firebase Authentication (email/пароль, відновлення та зміна пароля), Analytics, Crashlytics;
- керування станом — `flutter_bloc` (Cubit);
- локальне збереження — `shared_preferences`;
- резюме (CV) — вибір файлу `file_picker`, копія в папці застосунку (`path_provider`), перегляд `open_filex`.

## Структура `lib/`

```
lib/
├── main.dart                 # ініціалізація Firebase і Crashlytics
├── app.dart                  # MaterialApp, провайдери, вибір екрана за роллю
├── core/                     # тема, валідатори, форматування дат, спільні віджети
├── data/
│   ├── models/               # Company, Vacancy, JobApplication, Interview, UserProfile
│   ├── repositories/         # AuthRepository, ProfileRepository, JobBoardRepository
│   └── local/seed_data.dart  # початковий каталог вакансій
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
