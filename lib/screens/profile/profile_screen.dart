import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/theme/brew_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/snackbar.dart';
import '../../providers/auth_provider.dart';
import '../../providers/coffee_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/journal_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/content_frame.dart';
import '../../widgets/common/profile_avatar.dart';
import 'edit_profile_sheet.dart';

/// Profile & settings: header, profile card, settings list, session actions.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  String _sizeLabel(int bytes) {
    final kb = (bytes / 1024).round();
    return kb < 1024 ? '$kb KB' : '${(kb / 1024).toStringAsFixed(1)} MB';
  }

  Future<void> _toggleNotifications(BuildContext context, bool value) async {
    final error = await context.read<NotificationProvider>().setEnabled(value);
    if (error != null) showBrewSnack(error, isError: true);
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final provider = context.read<NotificationProvider>();
    final minutes = provider.reminderMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      helpText: 'Daily reminder time',
    );
    if (picked == null) return;
    await provider.setReminderMinutes(picked.hour * 60 + picked.minute);
  }

  Future<void> _resetData(BuildContext context) async {
    final journal = context.read<JournalProvider>();
    final favorites = context.read<FavoritesProvider>();
    final ok = await confirmDestructive(
      context,
      title: 'Erase all local data?',
      message:
          'This deletes every journal entry and favorite stored in this browser. '
          'Your account, theme and profile are kept.',
      confirmLabel: 'Erase',
    );
    if (!ok) return;
    await journal.clearAll();
    await favorites.clearAll();
    showBrewSnack('Local data erased.');
  }

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final wasGuest = auth.isGuest;
    await auth.logout();
    if (!wasGuest) showBrewSnack('You have been logged out.');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    final tt = context.tt;
    final theme = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();
    final notifications = context.watch<NotificationProvider>();
    final journal = context.watch<JournalProvider>();
    final favorites = context.watch<FavoritesProvider>();

    String notificationHint;
    if (!notifications.supported) {
      notificationHint = 'Not supported in this browser';
    } else if (notifications.enabled) {
      notificationHint = 'Daily reminder while BREWLOG is open';
    } else {
      notificationHint = 'Get a daily reminder to log your coffee';
    }

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        child: ContentFrame(
          maxWidth: 600,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: Responsive.pageTop(context) - 8),
              Row(
                children: [
                  Material(
                    color: c.surfaceAlt,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Back to home',
                      icon: const Icon(Icons.arrow_back, size: 20),
                      onPressed: () => context.go('/'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text('My Profile', style: tt.headlineSmall),
                ],
              ),
              const SizedBox(height: 20),

              // ---- Profile card ------------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  children: [
                    ProfileAvatar(
                      radius: 46,
                      name: theme.profileName,
                      bytes: theme.avatar,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            theme.profileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.headlineMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.coffee, size: 20, color: c.accent),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      auth.isLoggedIn ? (auth.email ?? '') : 'Guest mode',
                      style: tt.bodyMedium?.copyWith(color: c.textMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${journal.total} journal ${journal.total == 1 ? 'entry' : 'entries'} · '
                      '${favorites.count} ${favorites.count == 1 ? 'favorite' : 'favorites'}',
                      style: tt.bodySmall,
                    ),
                    const SizedBox(height: 18),
                    Material(
                      color: tint(c.accent, 0.14),
                      shape: const StadiumBorder(),
                      child: InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: () => showEditProfileSheet(context),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 11,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: c.accentStrong,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Edit Profile',
                                style: tt.labelLarge?.copyWith(
                                  color: c.accentStrong,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ---- Settings list -----------------------------------------
              _SettingsRow(
                icon: Icons.palette_outlined,
                label: 'Theme',
                value: _themeLabel(theme.mode),
                onTap: () => _showThemeSheet(context),
              ),
              _SettingsRow(
                icon: Icons.notifications_none_outlined,
                label: 'Notification',
                subtitle: notificationHint,
                onTap: notifications.supported
                    ? () =>
                          _toggleNotifications(context, !notifications.enabled)
                    : null,
                trailing: Switch(
                  value: notifications.enabled,
                  onChanged: notifications.supported
                      ? (value) => _toggleNotifications(context, value)
                      : null,
                ),
              ),
              if (notifications.enabled)
                _SettingsRow(
                  icon: Icons.schedule_outlined,
                  label: 'Reminder time',
                  value: notifications.reminderLabel,
                  onTap: () => _pickReminderTime(context),
                ),
              _SettingsRow(
                icon: Icons.storage_outlined,
                label: 'Your data',
                value: _sizeLabel(journal.approxStorageBytes),
                onTap: () => _showDataSheet(context),
              ),
              _SettingsRow(
                icon: Icons.help_outline,
                label: 'Help Center',
                onTap: () => _showHelpSheet(context),
              ),
              _SettingsRow(
                icon: Icons.info_outline,
                label: 'About ${AppInfo.name}',
                onTap: () => _showAboutSheet(context),
              ),
              const SizedBox(height: 32),

              // ---- Session actions ---------------------------------------
              Center(
                child: FilledButton.icon(
                  onPressed: () => _logout(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: c.surfaceAlt,
                    foregroundColor: c.text,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 36,
                      vertical: 14,
                    ),
                  ),
                  icon: Icon(
                    auth.isLoggedIn ? Icons.logout : Icons.login,
                    size: 20,
                  ),
                  label: Text(auth.isLoggedIn ? 'Log out' : 'Log in / Sign up'),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: () => _resetData(context),
                  style: TextButton.styleFrom(foregroundColor: c.danger),
                  icon: const Icon(Icons.delete_sweep_outlined, size: 20),
                  label: const Text('Erase local data'),
                ),
              ),
              const SizedBox(height: 56),
            ],
          ),
        ),
      ),
    );
  }

  // ---- Bottom sheets -------------------------------------------------------

  void _showThemeSheet(BuildContext context) {
    final provider = context.read<ThemeProvider>();
    _showSheet(
      context,
      title: 'Theme',
      builder: (sheetContext) {
        Widget option(
          ThemeMode mode,
          IconData icon,
          String label,
          String hint,
        ) {
          final c = sheetContext.brew;
          final selected = provider.mode == mode;
          return InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () {
              provider.setMode(mode);
              Navigator.of(sheetContext).pop();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
              child: Row(
                children: [
                  Icon(icon, color: selected ? c.accentStrong : c.text),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: sheetContext.tt.titleMedium),
                        Text(hint, style: sheetContext.tt.bodySmall),
                      ],
                    ),
                  ),
                  if (selected) Icon(Icons.check_circle, color: c.accentStrong),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            option(
              ThemeMode.light,
              Icons.light_mode_outlined,
              'Light',
              'Warm cream, easy in daylight',
            ),
            option(
              ThemeMode.dark,
              Icons.dark_mode_outlined,
              'Dark',
              'Deep roast, easy in the evening',
            ),
            option(
              ThemeMode.system,
              Icons.brightness_auto_outlined,
              'System',
              'Follow your device setting',
            ),
          ],
        );
      },
    );
  }

  void _showDataSheet(BuildContext context) {
    final journal = context.read<JournalProvider>();
    final favorites = context.read<FavoritesProvider>();
    final coffee = context.read<CoffeeProvider>();

    String catalog;
    if (coffee.isDemo) {
      catalog = 'Sample data (offline)';
    } else if (coffee.isPublicApi) {
      catalog = 'Public API (sampleapis.com)';
    } else {
      catalog = 'BREWLOG dataset (GitHub)';
    }

    _showSheet(
      context,
      title: 'Your data',
      builder: (sheetContext) => Column(
        children: [
          const _InfoRow(label: 'Stored on', value: 'This browser only'),
          _InfoRow(label: 'Journal entries', value: '${journal.total}'),
          _InfoRow(label: 'Favorites', value: '${favorites.count}'),
          _InfoRow(
            label: 'Journal size',
            value: '${_sizeLabel(journal.approxStorageBytes)} of about 5 MB',
          ),
          _InfoRow(label: 'Coffee catalog', value: catalog),
        ],
      ),
    );
  }

  void _showHelpSheet(BuildContext context) {
    const items = <MapEntry<String, String>>[
      MapEntry(
        'Do I need an account?',
        'No. You can continue as a guest. An account only keeps the app behind a login on this device; '
            'it is stored in this browser and does not sync between devices.',
      ),
      MapEntry(
        'Where is my journal saved?',
        'Only in this browser on this device. Nothing is uploaded. Clearing your browser data erases it.',
      ),
      MapEntry(
        'How do reminders work?',
        'Turn on Notification and allow it in your browser. You get one reminder a day at the time you choose, '
            'but only while BREWLOG is open in a browser tab. If you already logged a cup today, no reminder is shown.',
      ),
      MapEntry(
        'What does the notice on Home mean?',
        'It appears only when the BREWLOG dataset could not be loaded. BREWLOG then uses the public coffee API, '
            'or sample coffees if you are offline. Press Retry to try again.',
      ),
      MapEntry(
        'My data vanished after restarting the app.',
        'Browser storage belongs to one web address. If you run BREWLOG from VS Code, always use the same port, '
            'for example: flutter run -d chrome --web-port=5000.',
      ),
    ];

    _showSheet(
      context,
      title: 'Help Center',
      builder: (sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in items) ...[
            Text(item.key, style: sheetContext.tt.titleMedium),
            const SizedBox(height: 4),
            Text(
              item.value,
              style: sheetContext.tt.bodyMedium?.copyWith(
                color: sheetContext.brew.textMuted,
              ),
            ),
            const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }

  void _showAboutSheet(BuildContext context) {
    _showSheet(
      context,
      title: AppInfo.name,
      builder: (sheetContext) {
        final c = sheetContext.brew;
        final tt = sheetContext.tt;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version ${AppInfo.version}', style: tt.labelSmall),
            const SizedBox(height: 12),
            Text(
              'Every cup has a story. BREWLOG is a personal coffee discovery platform and coffee journal.',
              style: tt.bodyMedium?.copyWith(color: c.textMuted),
            ),
            const SizedBox(height: 16),
            Text(
              'Coffee data comes from the BREWLOG dataset, a hand-curated list hosted on GitHub. '
              'If it is unreachable, the public SampleAPIs coffee API is used. Flavor profiles are curated by BREWLOG.',
              style: tt.bodyMedium?.copyWith(color: c.textMuted),
            ),
            const SizedBox(height: 16),
            Text('Built with Flutter Web.', style: tt.bodySmall),
          ],
        );
      },
    );
  }
}

Future<void> _showSheet(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  final c = context.brew;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: c.surface,
    constraints: const BoxConstraints(maxWidth: 600),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: sheetContext.tt.headlineMedium),
              const SizedBox(height: 16),
              builder(sheetContext),
            ],
          ),
        ),
      );
    },
  );
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: subtitle == null ? 18 : 14,
          horizontal: 4,
        ),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.border)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 26),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.tt.titleMedium),
                  if (subtitle != null)
                    Text(subtitle!, style: context.tt.bodySmall),
                ],
              ),
            ),
            if (value != null) ...[
              Text(value!, style: context.tt.bodySmall),
              const SizedBox(width: 6),
            ],
            trailing ?? Icon(Icons.chevron_right, color: c.textMuted),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.tt.bodyMedium)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: context.tt.bodyMedium?.copyWith(color: c.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
