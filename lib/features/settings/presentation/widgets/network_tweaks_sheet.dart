import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/settings/presentation/widgets/custom_selection_tile.dart';
import 'package:manager/l10n/l10n.dart';

/// Bottom sheet to switch network optimisations on or off (Off on top).
class NetworkTweaksSheet extends StatelessWidget {
  final bool enabled;
  final ValueChanged<bool> onSelected;

  const NetworkTweaksSheet({
    super.key,
    required this.enabled,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final options = [
      (
        value: false,
        label: 'OFF',
        title: context.l10n.networkTweaksOff,
        subtitle: context.l10n.networkTweaksOffDesc,
      ),
      (
        value: true,
        label: 'ON',
        title: context.l10n.networkTweaksOn,
        subtitle: context.l10n.networkTweaksOnDesc,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusXLarge),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppConstants.spacing12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppConstants.spacing20),
            Padding(
              padding: AppConstants.paddingHorizontal,
              child: Row(
                children: [
                  Icon(Icons.wifi_rounded, color: colorScheme.primary),
                  const SizedBox(width: AppConstants.spacing12),
                  Text(
                    context.l10n.networkTweaks,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacing20),
            ...options.map((option) {
              final isSelected = enabled == option.value;
              return SelectionTile(
                iconText: option.label,
                iconTextStyle: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: isSelected
                      ? colorScheme.primary
                      : (isDark
                            ? colorScheme.onSurfaceVariant
                            : colorScheme.onSurface.withValues(alpha: 0.75)),
                ),
                title: option.title,
                subtitle: option.subtitle,
                isSelected: isSelected,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelected(option.value);
                },
              );
            }),
            const SizedBox(height: AppConstants.spacing20),
          ],
        ),
      ),
    );
  }
}
