import 'package:mobx/mobx.dart';

import '../../domain/entities/terminal_status_info.dart';
import 'settings_state.dart';

part 'settings_store.g.dart';

/// Observable state of the settings screen.
///
/// It only holds the state; `SettingsController` decides the transitions.
class SettingsStore = SettingsStoreBase with _$SettingsStore;

/// Base of [SettingsStore], used by mobx_codegen.
abstract class SettingsStoreBase with Store {
  /// State of reading the settings.
  @observable
  SettingsLoadState load = const SettingsLoading();

  /// State of the terminal, when known.
  @observable
  TerminalStatusInfo? status;

  /// State of applying new settings.
  @observable
  ApplyState apply = const ApplyIdle();

  /// Whether the terminal is restarting. While it is, the operator cannot
  /// leave the screen.
  @computed
  bool get isApplying => apply is Applying;

  @action
  void setLoad(SettingsLoadState value) => load = value;

  @action
  void setStatus(TerminalStatusInfo? value) => status = value;

  @action
  void setApply(ApplyState value) => apply = value;
}
