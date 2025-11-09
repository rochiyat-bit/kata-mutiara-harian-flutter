import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ActionButtons extends StatelessWidget {
  final VoidCallback onShare;
  final VoidCallback onFavorite;
  final VoidCallback onRefresh;
  final bool isFavorite;

  const ActionButtons({
    super.key,
    required this.onShare,
    required this.onFavorite,
    required this.onRefresh,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Share Button
          _ActionButton(
            icon: Icons.share,
            label: 'Bagikan',
            onTap: onShare,
            color: AppColors.info,
          ),

          // Favorite Button
          _ActionButton(
            icon: isFavorite ? Icons.favorite : Icons.favorite_border,
            label: isFavorite ? 'Favorit' : 'Suka',
            onTap: onFavorite,
            color: isFavorite ? AppColors.error : AppColors.iconLight,
          ),

          // Refresh Button
          _ActionButton(
            icon: Icons.refresh,
            label: 'Refresh',
            onTap: onRefresh,
            color: AppColors.success,
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
