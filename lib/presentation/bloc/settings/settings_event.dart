import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingsEvent {
  const LoadSettings();
}

class ToggleNotification extends SettingsEvent {
  final bool enabled;

  const ToggleNotification(this.enabled);

  @override
  List<Object> get props => [enabled];
}

class UpdateNotificationTime extends SettingsEvent {
  final int hour;
  final int minute;

  const UpdateNotificationTime({
    required this.hour,
    required this.minute,
  });

  @override
  List<Object> get props => [hour, minute];
}

class ToggleTheme extends SettingsEvent {
  final String themeMode;

  const ToggleTheme(this.themeMode);

  @override
  List<Object> get props => [themeMode];
}
