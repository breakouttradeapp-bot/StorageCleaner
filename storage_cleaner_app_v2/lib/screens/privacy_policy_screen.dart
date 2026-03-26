import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Privacy Policy',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Last updated: March 2024',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 24),
            _Section(
              title: '1. Information We Collect',
              body:
                  'Storage Cleaner does not collect, store, or transmit any personal data. All file scanning is performed entirely on your device. We do not have access to your files, contacts, messages, or any personal information.',
            ),
            _Section(
              title: '2. Permissions Used',
              body:
                  '• Storage Permission: Required to scan and clean files on your device. Only used locally.\n• Notification Permission: Used to send weekly cleaning reminders (optional).\n\nAll permissions are used solely for the stated functionality.',
            ),
            _Section(
              title: '3. Advertising',
              body:
                  'This app uses Google AdMob for advertising. AdMob may collect device identifiers to serve personalized ads. You can opt-out via your device settings. See Google\'s Privacy Policy for details.',
            ),
            _Section(
              title: '4. WhatsApp Disclaimer',
              body:
                  'This app is NOT affiliated with, endorsed by, or connected to WhatsApp Inc. or Meta Platforms, Inc. "WhatsApp" is a registered trademark of WhatsApp Inc.',
            ),
            _Section(
              title: '5. File Deletion',
              body:
                  'Files are only deleted upon your explicit confirmation. We always ask before deleting anything. Deleted files cannot be recovered through this app.',
            ),
            _Section(
              title: '6. Data Security',
              body:
                  'Since we do not collect any personal data, there is no data stored on our servers. Your files and data remain on your device at all times.',
            ),
            _Section(
              title: '7. Children\'s Privacy',
              body:
                  'This app does not knowingly collect any information from children under 13. The app is designed for general use.',
            ),
            _Section(
              title: '8. Contact',
              body:
                  'If you have any questions about this Privacy Policy, please contact us at:\nsupport@storagecleaner.app',
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.verified_user_rounded,
                      color: AppColors.primary, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your privacy is our priority. Storage Cleaner operates entirely offline and never shares your data.',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(body,
              style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.7)),
        ],
      ),
    );
  }
}
