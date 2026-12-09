import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/company.dart';
import '../models/interview.dart';
import '../models/job_application.dart';
import '../models/vacancy.dart';

/// Контракт доступу до компаній, вакансій, заявок і співбесід.
///
/// Методи watch* повертають Stream: Firestore надсилає нові дані щоразу,
/// коли документ змінюється на будь-якому пристрої, тож інтерфейс
/// синхронізується в реальному часі.
abstract interface class JobBoardRepository {
  String newId();

  Stream<Company?> watchCompany(String ownerId);
  Future<void> saveCompany(Company company);
  Future<void> deleteCompany(String ownerId);

  Stream<List<Vacancy>> watchOpenVacancies();
  Stream<List<Vacancy>> watchVacanciesByOwner(String ownerId);
  Future<void> saveVacancy(Vacancy vacancy);
  Future<void> deleteVacancy(Vacancy vacancy);

  Stream<List<JobApplication>> watchApplicationsBySeeker(String seekerId);
  Stream<List<JobApplication>> watchApplicationsByEmployer(String employerId);
  Future<void> saveApplication(JobApplication application);
  Future<void> updateApplicationCv(JobApplication application);
  Future<void> updateApplicationStage(JobApplication application);
  Future<void> deleteApplication(JobApplication application);

  Stream<List<Interview>> watchInterviewsBySeeker(String seekerId);
  Stream<List<Interview>> watchInterviewsByEmployer(String employerId);
  Future<void> saveInterview(Interview interview);
  Future<void> updateInterviewResponse(Interview interview);
  Future<void> deleteInterview(String interviewId);
}

/// Реалізація на Cloud Firestore.
///
/// Колекції: companies, vacancies, applications, interviews. Кожен запит
/// містить умову на власника (ownerId, seekerId або employerId), бо правила
/// безпеки дозволяють читати лише власні документи.
class FirestoreJobBoardRepository implements JobBoardRepository {
  FirestoreJobBoardRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _companies =>
      _db.collection('companies');
  CollectionReference<Map<String, dynamic>> get _vacancies =>
      _db.collection('vacancies');
  CollectionReference<Map<String, dynamic>> get _applications =>
      _db.collection('applications');
  CollectionReference<Map<String, dynamic>> get _interviews =>
      _db.collection('interviews');

  @override
  String newId() => _db.collection('_').doc().id;

  // ---------- Компанії ----------

  @override
  Stream<Company?> watchCompany(String ownerId) =>
      _companies.doc(ownerId).snapshots().map((doc) {
        final data = doc.data();
        return data == null ? null : Company.fromMap(doc.id, data);
      });

  @override
  Future<void> saveCompany(Company company) async {
    final batch = _db.batch();
    batch.set(_companies.doc(company.ownerId), company.toMap());
    // Назва компанії дублюється у вакансіях — оновлюємо її одним пакетом.
    final vacancies =
        await _vacancies.where('ownerId', isEqualTo: company.ownerId).get();
    for (final doc in vacancies.docs) {
      batch.update(doc.reference, {'companyName': company.name});
    }
    await batch.commit();
  }

  @override
  Future<void> deleteCompany(String ownerId) async {
    final batch = _db.batch();
    final vacancies =
        await _vacancies.where('ownerId', isEqualTo: ownerId).get();
    final applications =
        await _applications.where('employerId', isEqualTo: ownerId).get();
    final interviews =
        await _interviews.where('employerId', isEqualTo: ownerId).get();
    for (final doc in [
      ...vacancies.docs,
      ...applications.docs,
      ...interviews.docs,
    ]) {
      batch.delete(doc.reference);
    }
    batch.delete(_companies.doc(ownerId));
    await batch.commit();
  }

  // ---------- Вакансії ----------

  List<Vacancy> _vacancyList(QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map((d) => Vacancy.fromMap(d.id, d.data())).toList();

  @override
  Stream<List<Vacancy>> watchOpenVacancies() => _vacancies
      .where('isOpen', isEqualTo: true)
      .snapshots()
      .map(_vacancyList);

  @override
  Stream<List<Vacancy>> watchVacanciesByOwner(String ownerId) => _vacancies
      .where('ownerId', isEqualTo: ownerId)
      .snapshots()
      .map(_vacancyList);

  @override
  Future<void> saveVacancy(Vacancy vacancy) =>
      _vacancies.doc(vacancy.id).set(vacancy.toMap());

  @override
  Future<void> deleteVacancy(Vacancy vacancy) async {
    // Разом із вакансією видаляються заявки на неї та їхні співбесіди.
    final applications = await _applications
        .where('employerId', isEqualTo: vacancy.ownerId)
        .where('vacancyId', isEqualTo: vacancy.id)
        .get();
    final applicationIds = applications.docs.map((d) => d.id).toSet();
    final interviews = await _interviews
        .where('employerId', isEqualTo: vacancy.ownerId)
        .get();
    final batch = _db.batch();
    for (final doc in applications.docs) {
      batch.delete(doc.reference);
    }
    for (final doc in interviews.docs) {
      if (applicationIds.contains(doc.data()['applicationId'])) {
        batch.delete(doc.reference);
      }
    }
    batch.delete(_vacancies.doc(vacancy.id));
    await batch.commit();
  }

  // ---------- Заявки ----------

  List<JobApplication> _applicationList(
          QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map((d) => JobApplication.fromMap(d.id, d.data())).toList();

  @override
  Stream<List<JobApplication>> watchApplicationsBySeeker(String seekerId) =>
      _applications
          .where('seekerId', isEqualTo: seekerId)
          .snapshots()
          .map(_applicationList);

  @override
  Stream<List<JobApplication>> watchApplicationsByEmployer(
          String employerId) =>
      _applications
          .where('employerId', isEqualTo: employerId)
          .snapshots()
          .map(_applicationList);

  @override
  Future<void> saveApplication(JobApplication application) =>
      _applications.doc(application.id).set(application.toMap());

  /// Пошукач змінює лише поля резюме — так дозволяють правила доступу.
  @override
  Future<void> updateApplicationCv(JobApplication application) =>
      _applications.doc(application.id).update({
        'cvName': application.cvName,
        'cvUrl': application.cvUrl,
        'cvPath': application.cvPath,
      });

  /// Роботодавець змінює лише етап та історію етапів.
  @override
  Future<void> updateApplicationStage(JobApplication application) =>
      _applications.doc(application.id).update({
        'stage': application.stage.name,
        'updatedAt': application.updatedAt,
        'history': application.history.map((h) => h.toMap()).toList(),
      });

  @override
  Future<void> deleteApplication(JobApplication application) async {
    final interviews = await _interviews
        .where('seekerId', isEqualTo: application.seekerId)
        .where('applicationId', isEqualTo: application.id)
        .get();
    final batch = _db.batch();
    for (final doc in interviews.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_applications.doc(application.id));
    await batch.commit();
  }

  // ---------- Співбесіди ----------

  List<Interview> _interviewList(QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map((d) => Interview.fromMap(d.id, d.data())).toList();

  @override
  Stream<List<Interview>> watchInterviewsBySeeker(String seekerId) =>
      _interviews
          .where('seekerId', isEqualTo: seekerId)
          .snapshots()
          .map(_interviewList);

  @override
  Stream<List<Interview>> watchInterviewsByEmployer(String employerId) =>
      _interviews
          .where('employerId', isEqualTo: employerId)
          .snapshots()
          .map(_interviewList);

  @override
  Future<void> saveInterview(Interview interview) =>
      _interviews.doc(interview.id).set(interview.toMap());

  /// Кандидат змінює лише свою відповідь на запрошення.
  @override
  Future<void> updateInterviewResponse(Interview interview) =>
      _interviews.doc(interview.id).update({'response': interview.response.name});

  @override
  Future<void> deleteInterview(String interviewId) =>
      _interviews.doc(interviewId).delete();
}
