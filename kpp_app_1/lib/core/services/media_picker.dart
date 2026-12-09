import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';

/// Помилка під час вибору або відкриття файлу.
class MediaException implements Exception {
  const MediaException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Файл резюме, обраний на пристрої, але ще не завантажений у сховище.
class PickedCv {
  const PickedCv({
    required this.name,
    required this.file,
    required this.sizeBytes,
  });

  final String name;
  final File file;
  final int sizeBytes;

  /// Розмір у зручному вигляді: «245 КБ», «1,2 МБ».
  String get sizeLabel {
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).ceil()} КБ';
    final mb =
        (sizeBytes / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',');
    return '$mb МБ';
  }
}

/// Вибір файлів на пристрої (резюме, фото) та їх відкриття.
class MediaPicker {
  static const cvExtensions = ['pdf', 'doc', 'docx'];
  static const maxCvBytes = 5 * 1024 * 1024;

  final _imagePicker = ImagePicker();

  /// Системний діалог вибору резюме. Повертає null, якщо вибір скасовано.
  Future<PickedCv?> pickCv() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: cvExtensions,
    );
    if (file == null) return null;
    final path = file.path;
    if (path == null) {
      throw const MediaException('Не вдалося прочитати файл. Оберіть інший.');
    }
    final extension = file.name.split('.').last.toLowerCase();
    if (!cvExtensions.contains(extension)) {
      throw const MediaException('Підтримуються лише файли PDF, DOC і DOCX.');
    }
    final local = File(path);
    final size = await local.length();
    if (size > maxCvBytes) {
      throw const MediaException('Файл більший за 5 МБ. Оберіть менший файл.');
    }
    return PickedCv(name: file.name, file: local, sizeBytes: size);
  }

  /// Вибір фото з галереї; зображення зменшується до 512 px.
  Future<File?> pickPhoto() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    return image == null ? null : File(image.path);
  }

  /// Відкриває файл у програмі для перегляду документів.
  Future<void> open(File file) async {
    final result = await OpenFilex.open(file.path);
    if (result.type != ResultType.done) {
      throw const MediaException(
          'Немає програми для перегляду цього файлу. Встановіть, наприклад, '
          'переглядач PDF.');
    }
  }
}
