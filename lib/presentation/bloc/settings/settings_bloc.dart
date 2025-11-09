import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../core/constants/notification_constants.dart';
import '../../../core/constants/storage_keys.dart';
import '../../../data/datasources/local/shared_prefs_service.dart';
import 'settings_event.dart';
import 'settings_state.dart';

@injectable
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SharedPrefsService sharedPrefsService;

  SettingsBloc({
    required this.sharedPrefsService,
  }) : super(const SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<ToggleNotification>(_onToggleNotification);
    on<UpdateNotificationTime>(_onUpdateNotificationTime);
    on<ToggleTheme>(_onToggleTheme);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final notificationEnabled =
          await sharedPrefsService.getBool(StorageKeys.notificationEnabled) ??
              true;

      final notificationTimeStr =
          await sharedPrefsService.getString(StorageKeys.notificationTime);

      int notificationHour = NotificationConstants.defaultNotificationHour;
      int notificationMinute = NotificationConstants.defaultNotificationMinute;

      if (notificationTimeStr != null) {
        final parts = notificationTimeStr.split(':');
        if (parts.length == 2) {
          notificationHour = int.tryParse(parts[0]) ?? notificationHour;
          notificationMinute = int.tryParse(parts[1]) ?? notificationMinute;
        }
      }

      final themeMode =
          await sharedPrefsService.getString(StorageKeys.themeMode) ?? 'system';

      emit(SettingsLoaded(
        notificationEnabled: notificationEnabled,
        notificationHour: notificationHour,
        notificationMinute: notificationMinute,
        themeMode: themeMode,
      ));
    } catch (e) {
      emit(SettingsError('Gagal memuat pengaturan: $e'));
    }
  }

  Future<void> _onToggleNotification(
    ToggleNotification event,
    Emitter<SettingsState> emit,
  ) async {
    if (state is SettingsLoaded) {
      final currentState = state as SettingsLoaded;

      await sharedPrefsService.setBool(
        StorageKeys.notificationEnabled,
        event.enabled,
      );

      emit(currentState.copyWith(notificationEnabled: event.enabled));
    }
  }

  Future<void> _onUpdateNotificationTime(
    UpdateNotificationTime event,
    Emitter<SettingsState> emit,
  ) async {
    if (state is SettingsLoaded) {
      final currentState = state as SettingsLoaded;

      final timeString = '${event.hour}:${event.minute}';
      await sharedPrefsService.setString(
        StorageKeys.notificationTime,
        timeString,
      );

      emit(currentState.copyWith(
        notificationHour: event.hour,
        notificationMinute: event.minute,
      ));
    }
  }

  Future<void> _onToggleTheme(
    ToggleTheme event,
    Emitter<SettingsState> emit,
  ) async {
    if (state is SettingsLoaded) {
      final currentState = state as SettingsLoaded;

      await sharedPrefsService.setString(
        StorageKeys.themeMode,
        event.themeMode,
      );

      emit(currentState.copyWith(themeMode: event.themeMode));
    }
  }
}
