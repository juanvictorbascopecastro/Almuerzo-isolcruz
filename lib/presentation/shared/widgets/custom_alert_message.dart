import 'package:flutter/material.dart';

enum AlertType { info, success, warning, error, pending }

class CustomAlertMessage extends StatelessWidget {
  final AlertType type;
  final String title;
  final String message;

  const CustomAlertMessage({
    super.key,
    required this.type,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;

    switch (type) {
      case AlertType.success:
        color = Colors.green;
        icon = Icons.check_circle_outline;
        break;
      case AlertType.warning:
        color = Colors.orange;
        icon = Icons.warning_amber_rounded;
        break;
      case AlertType.error:
        color = Colors.red;
        icon = Icons.error_outline;
        break;
      case AlertType.pending:
        color = Colors.blue;
        icon = Icons.hourglass_empty;
        break;
      case AlertType.info:
      default:
        color = Colors.blue;
        icon = Icons.info_outline;
        break;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 40 : 20),
        border: Border.all(color: color.withAlpha(isDark ? 80 : 60)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title.isNotEmpty) ...[
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isDark
                          ? color.withOpacity(1.0)
                          : color.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
