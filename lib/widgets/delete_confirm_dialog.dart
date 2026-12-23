import 'package:flutter/material.dart';

import 'package:lean_bmi_calc/core/constants/app_colors.dart';

/// Displays a confirmation dialog before deleting a BMI history record.
Future<bool> showDeleteConfirmDialog(
  BuildContext context, {
  required String recordName,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => DeleteConfirmDialog(recordName: recordName),
  );
  return result ?? false;
}

/// Modal alert dialog confirming deletion of a BMI record.
class DeleteConfirmDialog extends StatelessWidget {
  const DeleteConfirmDialog({
    super.key,
    required this.recordName,
  });

  final String recordName;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surfacePure,
      surfaceTintColor: AppColors.surfacePure,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: AppColors.glassBorder, width: 1.2),
      ),
      title: const Text(
        'Hapus Riwayat BMI?',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.charcoal,
        ),
      ),
      content: Text(
        'Data riwayat milik "$recordName" akan dihapus dari daftar. '
        'Tindakan ini tidak dapat dibatalkan.',
        style: const TextStyle(
          fontSize: 14,
          height: 1.5,
          color: AppColors.textSecondary,
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
            side: const BorderSide(color: AppColors.inputBorder),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          ),
          child: const Text(
            'Batal',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.danger,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          ),
          child: const Text(
            'Hapus',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
