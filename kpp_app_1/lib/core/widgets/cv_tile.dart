import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/file_storage_repository.dart';
import '../services/media_picker.dart';
import '../theme/app_theme.dart';
import 'dialogs.dart';

/// Картка файлу резюме.
class CvTile extends StatelessWidget {
  const CvTile({
    super.key,
    required this.name,
    required this.onTap,
    this.subtitle = 'Натисніть, щоб відкрити',
    this.trailing,
  });

  /// Картка резюме, збереженого у Firebase Storage: натискання завантажує
  /// файл і відкриває його в програмі перегляду.
  factory CvTile.stored({
    Key? key,
    required String name,
    required String storagePath,
  }) =>
      CvTile(
        key: key,
        name: name,
        onTap: storagePath.isEmpty
            ? null
            : (context) => _openStored(context, storagePath, name),
      );

  final String name;
  final void Function(BuildContext context)? onTap;
  final String subtitle;
  final Widget? trailing;

  static Future<void> _openStored(
      BuildContext context, String path, String name) async {
    final storage = context.read<FileStorageRepository>();
    final picker = context.read<MediaPicker>();
    showMessage(context, 'Завантаження резюме…');
    try {
      final file = await storage.downloadToTemp(path: path, fileName: name);
      await picker.open(file);
      if (context.mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
    } on MediaException catch (e) {
      if (context.mounted) showMessage(context, e.message, isError: true);
    } catch (_) {
      if (context.mounted) {
        showMessage(context, 'Не вдалося завантажити файл. Перевірте '
            'з\'єднання.', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPdf = name.toLowerCase().endsWith('.pdf');
    final available = onTap != null;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: available ? () => onTap!(context) : null,
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isPdf ? AppTheme.errorBg : AppTheme.blueSoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            isPdf ? Icons.picture_as_pdf_outlined : Icons.description_outlined,
            color: isPdf ? AppTheme.errorRed : AppTheme.primaryBlue,
          ),
        ),
        title: Text(
          name.isEmpty ? 'Резюме не додано' : name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: available ? Text(subtitle) : null,
        trailing: trailing ??
            (available ? const Icon(Icons.open_in_new, size: 20) : null),
      ),
    );
  }
}
