import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.compact = false, this.showTagline = false});

  final bool compact;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: compact ? 56 : 76,
          height: compact ? 56 : 76,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: AppColors.gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(compact ? 18 : 24),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.28),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(
            Icons.local_florist_rounded,
            color: Colors.white,
            size: compact ? 30 : 40,
          ),
        ),
        SizedBox(height: compact ? AppSpacing.sm : AppSpacing.lg),
        Text(
          AppConfig.appName,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (showTagline) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppStrings.appTagline,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
