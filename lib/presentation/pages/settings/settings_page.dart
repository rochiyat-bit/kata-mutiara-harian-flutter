import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/snackbar_helper.dart';
import '../../bloc/settings/settings_bloc.dart';
import '../../bloc/settings/settings_event.dart';
import '../../bloc/settings/settings_state.dart';
import '../../widgets/custom_app_bar.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _getAppVersion();
  }

  void _loadSettings() {
    context.read<SettingsBloc>().add(const LoadSettings());
  }

  Future<void> _getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = '${packageInfo.version} (${packageInfo.buildNumber})';
    });
  }

  Future<void> _selectNotificationTime(
    BuildContext context,
    int currentHour,
    int currentMinute,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: currentHour, minute: currentMinute),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Theme.of(context).cardColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      context.read<SettingsBloc>().add(
            UpdateNotificationTime(
              hour: picked.hour,
              minute: picked.minute,
            ),
          );
      SnackBarHelper.showSuccess(
        context,
        'Waktu notifikasi diperbarui',
      );
    }
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tentang Aplikasi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppConstants.appName,
              style: TextStyles.titleMedium,
            ),
            const SizedBox(height: 8),
            Text('Versi: $_appVersion'),
            const SizedBox(height: 16),
            const Text(
              'Aplikasi Kata Mutiara Harian memberikan inspirasi dan motivasi setiap hari melalui quote-quote pilihan.',
            ),
            const SizedBox(height: 16),
            const Text('© 2024 Your Company'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _rateApp() async {
    final uri = Uri.parse(AppConstants.playStoreUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        SnackBarHelper.showError(
          context,
          'Tidak dapat membuka Play Store',
        );
      }
    }
  }

  Future<void> _shareApp() async {
    await Share.share(
      'Dapatkan inspirasi harian dengan ${AppConstants.appName}!\n\n'
      'Download di: ${AppConstants.playStoreUrl}',
    );
  }

  Future<void> _openPrivacyPolicy() async {
    final uri = Uri.parse(AppConstants.privacyPolicyUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.inAppWebView);
    } else {
      if (mounted) {
        SnackBarHelper.showError(
          context,
          'Tidak dapat membuka halaman',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Pengaturan',
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          if (state is! SettingsLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            children: [
              // Notifications Section
              _SectionHeader(title: 'Notifikasi'),
              SwitchListTile(
                title: const Text('Aktifkan Notifikasi'),
                subtitle: const Text('Terima quote harian setiap hari'),
                value: state.notificationEnabled,
                activeColor: AppColors.primary,
                onChanged: (value) {
                  context.read<SettingsBloc>().add(ToggleNotification(value));
                },
              ),
              if (state.notificationEnabled)
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: const Text('Waktu Notifikasi'),
                  subtitle: Text(
                    '${state.notificationHour.toString().padLeft(2, '0')}:${state.notificationMinute.toString().padLeft(2, '0')}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _selectNotificationTime(
                    context,
                    state.notificationHour,
                    state.notificationMinute,
                  ),
                ),

              const Divider(),

              // App Section
              _SectionHeader(title: 'Aplikasi'),
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: const Text('Beri Rating'),
                subtitle: const Text('Bantu kami dengan memberikan rating'),
                onTap: _rateApp,
              ),
              ListTile(
                leading: const Icon(Icons.share),
                title: const Text('Bagikan Aplikasi'),
                subtitle: const Text('Ajak teman untuk menggunakan aplikasi'),
                onTap: _shareApp,
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Kebijakan Privasi'),
                onTap: _openPrivacyPolicy,
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Tentang Aplikasi'),
                subtitle: Text('Versi $_appVersion'),
                onTap: () => _showAboutDialog(context),
              ),

              const SizedBox(height: 32),

              // App Logo and Credits
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.format_quote,
                        size: 40,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppConstants.appName,
                      style: TextStyles.titleMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Versi $_appVersion',
                      style: TextStyles.bodySmall.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyles.titleSmall.copyWith(
          color: AppColors.primary,
        ),
      ),
    );
  }
}
