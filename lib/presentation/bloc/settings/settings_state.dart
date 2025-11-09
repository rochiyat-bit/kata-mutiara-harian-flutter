import 'package:equatable/equatable.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object> get props => [];
}

class SettingsInitial extends SettingsState {
  const SettingsInitial();
}

class SettingsLoaded extends SettingsState {
  final bool notificationEnabled;
  final int notificationHour;
  final int notificationMinute;
  final String themeMode;

  const SettingsLoaded({
    required this.notificationEnabled,
    required this.notificationHour,
    required this.notificationMinute,
    required this.themeMode,
  });

  SettingsLoaded copyWith({
    bool? notificationEnabled,
    int? notificationHour,
    int? notificationMinute,
    String? themeMode,
  }) {
    return SettingsLoaded(
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      notificationHour: notificationHour ?? this.notificationHour,
      notificationMinute: notificationMinute ?? this.notificationMinute,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  List<Object> get props => [
        notificationEnabled,
        notificationHour,
        notificationMinute,
        themeMode,
      ];
}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError(this.message);

  @override
  List<Object> get props => [message];
}
