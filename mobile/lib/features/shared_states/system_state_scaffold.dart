import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_buttons_and_inputs.dart';

class SystemStateScaffold extends StatelessWidget {
  const SystemStateScaffold({
    super.key,
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.extra,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.4),
                      width: 1.8,
                    ),
                  ),
                  child: Icon(icon, size: 46, color: accentColor),
                ),
                const SizedBox(height: 22),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 10),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (extra != null) ...<Widget>[
                  const SizedBox(height: 18),
                  extra!,
                ],
                const SizedBox(height: 26),
                PrimaryButton(label: primaryLabel, onPressed: onPrimary),
                if (secondaryLabel != null && onSecondary != null) ...<Widget>[
                  const SizedBox(height: 10),
                  SecondaryButton(label: secondaryLabel!, onPressed: onSecondary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
