import 'package:flutter/material.dart';
// ignore_for_file: unused_import
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';

/// Menu settings dialog widget.
class MenuSettingsDialog extends StatelessWidget {
  const MenuSettingsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.settings, color: AppColors.primaryOrange),
          const SizedBox(width: 8),
          const Text('Menu Settings'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(Icons.refresh, color: AppColors.info),
            title: const Text('Refresh Menu'),
            subtitle: const Text('Reload all menu items'),
            onTap: () {
              Navigator.pop(context);
              // Implement refresh functionality
            },
          ),
          ListTile(
            leading: Icon(Icons.file_download, color: AppColors.success),
            title: const Text('Export Menu'),
            subtitle: const Text('Download menu as PDF'),
            onTap: () {
              Navigator.pop(context);
              // Implement export functionality
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
