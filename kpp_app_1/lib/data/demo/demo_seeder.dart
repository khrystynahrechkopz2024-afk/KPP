import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../firebase_options.dart';
import '../models/application_stage.dart';
import '../models/company.dart';
import '../models/interview.dart';
import '../models/job_application.dart';
import '../models/user_profile.dart';
import '../models/user_role.dart';
import '../models/vacancy.dart';
import '../repositories/file_storage_repository.dart';
import '../repositories/job_board_repository.dart';
import '../repositories/user_repository.dart';

/// Демонстраційний акаунт.
class DemoAccount {
  const DemoAccount(this.key, this.email, this.name, this.role,
      {this.phone = '', this.city = ''});

  final String key;
  final String email;
  final String name;
  final UserRole role;
  final String phone;
  final String city;
}

/// Створює в Firebase демонстраційні акаунти з даними, щоб можна було
/// показати всі сценарії: вакансії кількох компаній, заявки на різних
/// етапах, майбутні й минулі співбесіди, резюме кандидатів.
///
/// Кожен документ записується від імені його власника (сідер входить у
/// відповідний демо-акаунт), тому дані проходять ті самі правила безпеки,
/// що й дані звичайних користувачів. Сідер працює в окремому екземплярі
/// Firebase і не впливає на вхід користувача в застосунку.
class DemoSeeder {
  /// Встановіть false, щоб не створювати демо-дані.
  static const enabled = true;

  /// Збільште, щоб оновити демо-дані (наприклад, дати співбесід).
  static const version = 1;

  static const password = 'Demo12345';

  static const accounts = [
    DemoAccount('brighttech', 'hr.brighttech@example.com', 'Ірина Литвин',
        UserRole.employer, city: 'Львів'),
    DemoAccount('novapay', 'jobs.novapay@example.com', 'Олег Савчук',
        UserRole.employer, city: 'Київ'),
    DemoAccount('lumen', 'careers.lumen@example.com', 'Дарина Мороз',
        UserRole.employer, city: 'Віддалено'),
    DemoAccount('olena', 'olena.koval@example.com', 'Олена Коваль',
        UserRole.seeker, phone: '+380501234567', city: 'Львів'),
    DemoAccount('andrii', 'andrii.melnyk@example.com', 'Андрій Мельник',
        UserRole.seeker, phone: '+380671112233', city: 'Київ'),
    DemoAccount('mariia', 'mariia.shevchuk@example.com', 'Марія Шевчук',
        UserRole.seeker, city: 'Тернопіль'),
  ];

  static const _cvFiles = {
    'olena': 'CV_Olena_Koval.pdf',
    'andrii': 'CV_Andrii_Melnyk.pdf',
    'mariia': 'CV_Mariia_Shevchuk.pdf',
  };

  late final FirebaseAuth _auth;
  late final UserRepository _users;
  late final JobBoardRepository _jobs;
  late final FileStorageRepository _files;
  late final FirebaseFirestore _db;

  final _uids = <String, String>{};
  final _vacancies = <String, Vacancy>{};
  final _applications = <String, JobApplication>{};

  /// Запускається у фоні під час старту застосунку; виконується один раз.
  static Future<void> runOnce() async {
    if (!enabled) return;
    final prefs = await SharedPreferences.getInstance();
    final key = 'demo_seeded_v$version';
    if (prefs.getBool(key) ?? false) return;
    try {
      final seeded = await DemoSeeder()._run();
      if (seeded) await prefs.setBool(key, true);
    } catch (e, stack) {
      debugPrint('Demo seeding failed: $e\n$stack');
    }
  }

  Future<bool> _run() async {
    final app = Firebase.apps.any((a) => a.name == 'demo-seeder')
        ? Firebase.app('demo-seeder')
        : await Firebase.initializeApp(
            name: 'demo-seeder',
            options: DefaultFirebaseOptions.currentPlatform,
          );
    _auth = FirebaseAuth.instanceFor(app: app);
    _db = FirebaseFirestore.instanceFor(app: app);
    _users = UserRepository(firestore: _db);
    _jobs = FirestoreJobBoardRepository(firestore: _db);
    _files = FileStorageRepository(storage: FirebaseStorage.instanceFor(app: app));

    // Якщо дані поточної версії вже створено (наприклад, з іншого пристрою).
    final first = await _signIn(accounts.first);
    final doc = await _db.collection('users').doc(first).get();
    if (doc.data()?['demoVersion'] == version) {
      await _auth.signOut();
      return true;
    }

    for (final a in accounts.where((a) => a.role == UserRole.employer)) {
      await _seedEmployer(a);
    }
    for (final a in accounts.where((a) => a.role == UserRole.seeker)) {
      await _seedSeeker(a);
    }
    for (final a in accounts.where((a) => a.role == UserRole.employer)) {
      await _seedInterviews(a);
    }
    for (final a in accounts) {
      await _signIn(a);
      await _db
          .collection('users')
          .doc(_uids[a.key])
          .update({'demoVersion': version});
    }
    await _auth.signOut();
    return true;
  }

  /// Вхід у демо-акаунт; якщо його ще немає — створення.
  Future<String> _signIn(DemoAccount account) async {
    UserCredential credential;
    try {
      credential = await _auth.signInWithEmailAndPassword(
          email: account.email, password: password);
    } on FirebaseAuthException {
      credential = await _auth.createUserWithEmailAndPassword(
          email: account.email, password: password);
      await credential.user!.updateDisplayName(account.name);
    }
    final uid = credential.user!.uid;
    _uids[account.key] = uid;
    if (await _users.get(uid) == null) {
      await _users.create(UserProfile(
        uid: uid,
        email: account.email,
        role: account.role,
        name: account.name,
        phone: account.phone,
        city: account.city,
      ));
    }
    return uid;
  }

  static DateTime _at(int dayOffset, int hour, [int minute = 0]) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + dayOffset, hour, minute);
  }

  // ---------- Роботодавці: компанії та вакансії ----------

  Future<void> _seedEmployer(DemoAccount account) async {
    final uid = await _signIn(account);
    final company = switch (account.key) {
      'brighttech' => Company(
          id: uid,
          ownerId: uid,
          name: 'BrightTech',
          city: 'Львів',
          website: 'https://brighttech.example.com',
          email: account.email,
          description: 'Продуктова компанія, що розробляє сервіси для освіти.',
        ),
      'novapay' => Company(
          id: uid,
          ownerId: uid,
          name: 'NovaPay Systems',
          city: 'Київ',
          website: 'https://novapay.example.com',
          email: account.email,
          description: 'Фінтех-компанія: платіжні рішення для бізнесу.',
        ),
      _ => Company(
          id: uid,
          ownerId: uid,
          name: 'Lumen Labs',
          city: 'Віддалено',
          website: 'https://lumenlabs.example.com',
          email: account.email,
          description: 'Студія дизайну та розробки мобільних застосунків.',
        ),
    };
    await _jobs.saveCompany(company);

    Vacancy vacancy(String key, String title, String salary,
            EmploymentType type, String description, int day) =>
        Vacancy(
          id: 'demo-$key',
          companyId: company.id,
          companyName: company.name,
          ownerId: uid,
          title: title,
          city: company.city,
          salary: salary,
          type: type,
          description: description,
          createdAt: _at(day, 9),
        );

    final list = switch (account.key) {
      'brighttech' => [
          vacancy('flutter', 'Junior Flutter Developer', '25 000 – 35 000 грн',
              EmploymentType.fullTime,
              'Розробка мобільного застосунку на Flutter, робота з REST API '
                  'та Firebase. Знання Dart і Git обов\'язкове.',
              -3),
          vacancy('qa', 'QA Engineer', '30 000 – 40 000 грн',
              EmploymentType.fullTime,
              'Ручне та автоматизоване тестування веб- і мобільних '
                  'застосунків, ведення тест-кейсів.',
              -5),
        ],
      'novapay' => [
          vacancy('backend', 'Backend Developer (Node.js)', 'від 2 500 \$',
              EmploymentType.remote,
              'Розробка мікросервісів платіжної платформи. Досвід від 2 років, '
                  'PostgreSQL, Docker.',
              -7),
        ],
      _ => [
          vacancy('designer', 'UI/UX Designer', '', EmploymentType.partTime,
              'Проєктування інтерфейсів мобільних застосунків у Figma, '
                  'підготовка дизайн-систем.',
              -9),
          vacancy('intern', 'Стажер-розробник Flutter', 'оплачуване стажування',
              EmploymentType.internship,
              'Тримісячне стажування з наставником. Підійде студентам '
                  'старших курсів.',
              -1),
        ],
    };
    for (final v in list) {
      await _jobs.saveVacancy(v);
      _vacancies[v.id] = v;
    }
  }

  // ---------- Пошукачі: резюме та заявки ----------

  Future<void> _seedSeeker(DemoAccount account) async {
    final uid = await _signIn(account);
    final cvName = _cvFiles[account.key]!;
    final bytes = await rootBundle.load('assets/demo/$cvName');
    final cv = await _files.uploadCvBytes(
      uid: uid,
      bytes: bytes.buffer.asUint8List(),
      fileName: cvName,
    );

    Future<void> apply(String key, String vacancyKey,
        List<(ApplicationStage, int)> steps) async {
      final v = _vacancies['demo-$vacancyKey']!;
      final application = JobApplication(
        id: 'demo-app-$key',
        vacancyId: v.id,
        vacancyTitle: v.title,
        companyName: v.companyName,
        employerId: v.ownerId,
        seekerId: uid,
        seekerName: account.name,
        seekerEmail: account.email,
        seekerPhone: account.phone,
        cvName: cv.name,
        cvUrl: cv.url,
        cvPath: cv.path,
        history: [
          for (final (stage, day) in steps) StageChange(stage, _at(day, 12)),
        ],
      );
      // Повторний запуск (нова версія) замінює заявку повністю.
      final ref = _db.collection('applications').doc(application.id);
      if ((await ref.get()).exists) await ref.delete();
      // Кандидат подає заявку на етапі «Подано», як у застосунку;
      // наступні етапи проставляє роботодавець (див. _seedInterviews).
      await _jobs.saveApplication(
          application.copyWith(history: [application.history.first]));
      _applications[key] = application;
    }

    switch (account.key) {
      case 'olena':
        await apply('olena-flutter', 'flutter', [
          (ApplicationStage.submitted, -3),
          (ApplicationStage.review, -2),
          (ApplicationStage.interview, -1),
        ]);
        await apply('olena-backend', 'backend', [
          (ApplicationStage.submitted, -7),
          (ApplicationStage.review, -6),
          (ApplicationStage.interview, -5),
          (ApplicationStage.testTask, -2),
        ]);
        await apply('olena-qa', 'qa', [(ApplicationStage.submitted, 0)]);
        await apply('olena-designer', 'designer', [
          (ApplicationStage.submitted, -9),
          (ApplicationStage.rejected, -6),
        ]);
      case 'andrii':
        await apply('andrii-flutter', 'flutter', [
          (ApplicationStage.submitted, -1),
        ]);
        await apply('andrii-intern', 'intern', [
          (ApplicationStage.submitted, -1),
          (ApplicationStage.review, 0),
        ]);
      case 'mariia':
        await apply('mariia-qa', 'qa', [
          (ApplicationStage.submitted, -4),
          (ApplicationStage.interview, -2),
        ]);
    }
  }

  // ---------- Роботодавці: етапи заявок і співбесіди ----------

  Future<void> _seedInterviews(DemoAccount account) async {
    final uid = await _signIn(account);

    // Роботодавець переводить заявки на запланований етап.
    for (final a in _applications.values.where((a) => a.employerId == uid)) {
      if (a.history.length > 1) await _jobs.updateApplicationStage(a);
    }

    Future<void> interview(String key, String applicationKey, DateTime start,
        int minutes, InterviewFormat format, String location, String notes,
        InterviewResponse response) async {
      final a = _applications[applicationKey]!;
      final ref = _db.collection('interviews').doc('demo-int-$key');
      if ((await ref.get()).exists) await ref.delete();
      await _jobs.saveInterview(Interview(
        id: ref.id,
        applicationId: a.id,
        employerId: uid,
        seekerId: a.seekerId,
        vacancyTitle: a.vacancyTitle,
        companyName: a.companyName,
        seekerName: a.seekerName,
        start: start,
        durationMinutes: minutes,
        format: format,
        location: location,
        notes: notes,
        response: response,
      ));
    }

    switch (account.key) {
      case 'brighttech':
        await interview(
            'olena-flutter',
            'olena-flutter',
            _at(2, 10),
            60,
            InterviewFormat.online,
            'https://meet.google.com/abc-defg-hij',
            'Технічна співбесіда з тімлідом. Підготуйте приклади проєктів.',
            InterviewResponse.pending);
        await interview(
            'mariia-qa',
            'mariia-qa',
            _at(1, 11),
            45,
            InterviewFormat.office,
            'вул. Шевченка, 10, офіс 5',
            'Зустріч із QA-лідом.',
            InterviewResponse.confirmed);
      case 'novapay':
        await interview(
            'olena-backend',
            'olena-backend',
            _at(-5, 14),
            45,
            InterviewFormat.phone,
            '+380441234567',
            'Знайомство з HR.',
            InterviewResponse.confirmed);
    }
  }
}
