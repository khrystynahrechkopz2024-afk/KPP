import 'package:flutter_test/flutter_test.dart';
import 'package:kpp_app_1/data/models/application_stage.dart';
import 'package:kpp_app_1/data/models/interview.dart';
import 'package:kpp_app_1/data/models/job_application.dart';
import 'package:kpp_app_1/data/models/vacancy.dart';
import 'package:kpp_app_1/logic/vacancies/vacancies_state.dart';

void main() {
  final created = DateTime(2026, 12, 1, 10);

  Vacancy vacancy(String id, String title, DateTime date,
          [EmploymentType type = EmploymentType.fullTime]) =>
      Vacancy(
        id: id,
        companyId: 'c1',
        companyName: 'BrightTech',
        ownerId: 'e1',
        title: title,
        createdAt: date,
        type: type,
      );

  test('Vacancy зберігається та відновлюється з JSON', () {
    final v = vacancy('1', 'QA Engineer', created, EmploymentType.remote);
    final restored = Vacancy.fromMap(v.id, v.toMap());
    expect(restored.title, 'QA Engineer');
    expect(restored.type, EmploymentType.remote);
    expect(restored.createdAt, created);
  });

  test('поточний етап заявки — останній запис історії', () {
    final app = JobApplication(
      id: 'a1',
      vacancyId: '1',
      vacancyTitle: 'QA Engineer',
      companyName: 'BrightTech',
      employerId: 'e1',
      seekerId: 's1',
      seekerName: 'Олена Коваль',
      seekerEmail: 'olena@example.com',
      history: [
        StageChange(ApplicationStage.submitted, created),
        StageChange(ApplicationStage.interview,
            created.add(const Duration(days: 2))),
      ],
    );
    expect(app.stage, ApplicationStage.interview);
    expect(JobApplication.fromMap(app.id, app.toMap()).history.length, 2);
  });

  test('кінець співбесіди обчислюється з тривалості', () {
    final interview = Interview(
      id: 'i1',
      applicationId: 'a1',
      employerId: 'e1',
      seekerId: 's1',
      vacancyTitle: 'QA Engineer',
      companyName: 'BrightTech',
      seekerName: 'Олена Коваль',
      start: created,
      durationMinutes: 45,
    );
    expect(interview.end, DateTime(2026, 12, 1, 10, 45));
  });

  test('пошук, фільтр і сортування вакансій', () {
    final state = VacanciesState(vacancies: [
      vacancy('1', 'Flutter Developer', created),
      vacancy('2', 'QA Engineer', created.add(const Duration(days: 1))),
      vacancy('3', 'Flutter Intern', created.add(const Duration(days: 2)),
          EmploymentType.internship),
    ]);

    expect(state.visible.first.id, '3');
    expect(state.copyWith(newestFirst: false).visible.first.id, '1');
    expect(state.copyWith(query: 'flutter').visible.length, 2);
    expect(
      state
          .copyWith(typeFilter: () => EmploymentType.internship)
          .visible
          .single
          .id,
      '3',
    );
  });
}
