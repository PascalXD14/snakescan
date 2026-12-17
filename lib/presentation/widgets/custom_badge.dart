import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class ResultStatusBadge extends StatelessWidget {
  final bool isVenomous;
  final bool isLowConfidence;
  final bool isUnknown;
  final double confidence;

  const ResultStatusBadge({
    super.key,
    required this.isVenomous,
    required this.isLowConfidence,
    this.isUnknown = false,
    required this.confidence,
  });

  @override
  Widget build(BuildContext context) {
    if (isUnknown) {
      return _buildPill(
        bgColor: AppTheme.warningBg.withValues(alpha: 0.95),
        borderColor: AppTheme.warningAmber,
        textColor: AppTheme.warningAmber,
        icon: Icons.hide_image_outlined,
        text: 'OBJEK BUKAN ULAR',
      );
    }

    if (isLowConfidence) {
      return _buildPill(
        bgColor: AppTheme.warningBg.withValues(alpha: 0.95),
        borderColor: AppTheme.warningAmber,
        textColor: AppTheme.warningAmber,
        icon: Icons.help_outline_rounded,
        text:
            '${isVenomous ? 'BERBISA' : 'TIDAK BERBISA'} • KEYAKINAN RENDAH (${(confidence * 100).toStringAsFixed(1)}%)',
      );
    }

    if (isVenomous) {
      return _buildPill(
        bgColor: AppTheme.dangerBg.withValues(alpha: 0.95),
        borderColor: AppTheme.dangerRed,
        textColor: AppTheme.dangerRed,
        icon: Icons.warning_amber_rounded,
        text: 'BERBISA • BAHAYA TINGGI',
      );
    }

    return _buildPill(
      bgColor: AppTheme.safeBg.withValues(alpha: 0.95),
      borderColor: AppTheme.safeGreen,
      textColor: AppTheme.safeGreen,
      icon: Icons.verified_user_rounded,
      text: 'TIDAK BERBISA • AMAN',
    );
  }

  Widget _buildPill({
    required Color bgColor,
    required Color borderColor,
    required Color textColor,
    required IconData icon,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: borderColor.withValues(alpha: 0.65), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 17),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w800,
                fontSize: 11.5,
                letterSpacing: 0.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
