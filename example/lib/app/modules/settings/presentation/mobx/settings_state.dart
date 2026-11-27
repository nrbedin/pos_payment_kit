import '../../../../core/domain/terminal_settings.dart';
import '../../domain/exceptions/settings_exception.dart';

/// States of reading the settings.
sealed class SettingsLoadState {
  const SettingsLoadState();
}

/// Reading the saved settings.
final class SettingsLoading extends SettingsLoadState {
  const SettingsLoading();
}

/// The settings in use, to fill in the form.
final class SettingsLoaded extends SettingsLoadState {
  const SettingsLoaded(this.settings);

  final TerminalSettings settings;
}

/// States of switching the terminal to new settings.
sealed class ApplyState {
  const ApplyState();
}

/// Nothing was applied yet.
final class ApplyIdle extends ApplyState {
  const ApplyIdle();
}

/// The terminal is restarting (`dispose` + `initialize`). The operator
/// cannot leave the screen.
final class Applying extends ApplyState {
  const Applying(this.target);

  /// Settings being applied.
  final TerminalSettings target;
}

/// The terminal runs with [settings].
final class Applied extends ApplyState {
  const Applied(this.settings);

  final TerminalSettings settings;
}

/// The settings were not applied. [failure] says why.
final class ApplyFailed extends ApplyState {
  const ApplyFailed(this.failure);

  final SettingsFailure failure;
}
