import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/app_widgets.dart';

Future<void> callPhoneNumber(BuildContext context, String phone) async {
  final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  if (clean.isEmpty) {
    showMessage(context, 'No phone number provided.');
    return;
  }

  final uri = Uri(scheme: 'tel', path: clean);
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    showMessage(context, 'Could not open the phone dialer.');
  }
}
