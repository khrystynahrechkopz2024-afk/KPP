import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';

/// Файл, збережений у хмарному сховищі.
class StoredFile {
  const StoredFile({required this.name, required this.url, required this.path});

  final String name;

  /// Посилання для завантаження (download URL).
  final String url;

  /// Шлях у Firebase Storage, наприклад `cvs/{uid}/cv.pdf`.
  final String path;
}

/// Робота з Firebase Storage: резюме кандидатів і фото профілю.
///
/// Структура сховища:
/// - cvs/{uid}/{час}_{назва файлу} — резюме;
/// - avatars/{uid}/avatar.jpg — фото профілю.
class FileStorageRepository {
  FileStorageRepository({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  static String contentTypeFor(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    return switch (ext) {
      'pdf' => 'application/pdf',
      'doc' => 'application/msword',
      'docx' => 'application/vnd.openxmlformats-officedocument'
          '.wordprocessingml.document',
      'png' => 'image/png',
      _ => 'image/jpeg',
    };
  }

  /// Завантажує резюме з файлу на пристрої.
  Future<StoredFile> uploadCv({
    required String uid,
    required File file,
    required String fileName,
  }) async {
    final path = 'cvs/$uid/${DateTime.now().millisecondsSinceEpoch}_$fileName';
    final ref = _storage.ref(path);
    await ref.putFile(
      file,
      SettableMetadata(contentType: contentTypeFor(fileName)),
    );
    return StoredFile(
      name: fileName,
      url: await ref.getDownloadURL(),
      path: path,
    );
  }

  /// Завантажує резюме з байтів (використовується для демо-даних).
  Future<StoredFile> uploadCvBytes({
    required String uid,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final path = 'cvs/$uid/$fileName';
    final ref = _storage.ref(path);
    await ref.putData(
      bytes,
      SettableMetadata(contentType: contentTypeFor(fileName)),
    );
    return StoredFile(
      name: fileName,
      url: await ref.getDownloadURL(),
      path: path,
    );
  }

  /// Завантажує фото профілю й повертає посилання на нього.
  Future<String> uploadAvatar({required String uid, required File file}) async {
    final ref = _storage.ref('avatars/$uid/avatar.jpg');
    await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    return ref.getDownloadURL();
  }

  /// Видаляє файл; відсутність файлу не вважається помилкою.
  Future<void> delete(String path) async {
    if (path.isEmpty) return;
    try {
      await _storage.ref(path).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
  }

  /// Завантажує файл зі сховища у тимчасову папку, щоб відкрити його.
  Future<File> downloadToTemp({
    required String path,
    required String fileName,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await _storage.ref(path).writeToFile(file);
    return file;
  }
}
