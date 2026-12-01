import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../localization/app_text.dart';
import '../widgets/app_dialogs.dart';

Future<void> openSupportWhatsApp(BuildContext context) async {
  final uri = Uri.https('wa.me', '/2250709404845', {
    'text': 'Bonjour, je souhaite contacter le support Heki Clean.',
  });

  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }

  if (!opened && context.mounted) {
    await showAppErrorDialog(
      context,
      title: appText(context, 'WhatsApp indisponible', 'WhatsApp unavailable'),
      message: appText(
        context,
        'Impossible d’ouvrir WhatsApp pour le moment.',
        'Unable to open WhatsApp right now.',
      ),
    );
  }
}
