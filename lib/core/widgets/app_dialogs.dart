import 'package:flutter/material.dart';

import '../localization/app_text.dart';
import '../theme/app_colors.dart';

/// Fenêtre d'erreur bloquante avec un unique bouton « Okay ».
///
/// Contrairement à un [SnackBar], le message reste à l'écran tant que
/// l'utilisateur ne l'a pas explicitement refermé : il ne peut donc pas
/// disparaître avant d'avoir été lu.
Future<void> showAppErrorDialog(
  BuildContext context, {
  required String message,
  String? title,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final text = Theme.of(dialogContext).textTheme;
      return AlertDialog(
        icon: const Icon(
          Icons.error_outline_rounded,
          color: AppColors.danger,
          size: 36,
        ),
        title: Text(
          title ?? appText(dialogContext, 'Oups', 'Something went wrong'),
        ),
        content: Text(message, style: text.bodyMedium),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Okay'),
          ),
        ],
      );
    },
  );
}
