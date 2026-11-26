// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$SettingsStore on SettingsStoreBase, Store {
  Computed<bool>? _$isApplyingComputed;

  @override
  bool get isApplying =>
      (_$isApplyingComputed ??= Computed<bool>(() => super.isApplying,
              name: 'SettingsStoreBase.isApplying'))
          .value;

  late final _$loadAtom =
      Atom(name: 'SettingsStoreBase.load', context: context);

  @override
  SettingsLoadState get load {
    _$loadAtom.reportRead();
    return super.load;
  }

  @override
  set load(SettingsLoadState value) {
    _$loadAtom.reportWrite(value, super.load, () {
      super.load = value;
    });
  }

  late final _$statusAtom =
      Atom(name: 'SettingsStoreBase.status', context: context);

  @override
  TerminalStatusInfo? get status {
    _$statusAtom.reportRead();
    return super.status;
  }

  @override
  set status(TerminalStatusInfo? value) {
    _$statusAtom.reportWrite(value, super.status, () {
      super.status = value;
    });
  }

  late final _$applyAtom =
      Atom(name: 'SettingsStoreBase.apply', context: context);

  @override
  ApplyState get apply {
    _$applyAtom.reportRead();
    return super.apply;
  }

  @override
  set apply(ApplyState value) {
    _$applyAtom.reportWrite(value, super.apply, () {
      super.apply = value;
    });
  }

  late final _$SettingsStoreBaseActionController =
      ActionController(name: 'SettingsStoreBase', context: context);

  @override
  void setLoad(SettingsLoadState value) {
    final _$actionInfo = _$SettingsStoreBaseActionController.startAction(
        name: 'SettingsStoreBase.setLoad');
    try {
      return super.setLoad(value);
    } finally {
      _$SettingsStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setStatus(TerminalStatusInfo? value) {
    final _$actionInfo = _$SettingsStoreBaseActionController.startAction(
        name: 'SettingsStoreBase.setStatus');
    try {
      return super.setStatus(value);
    } finally {
      _$SettingsStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setApply(ApplyState value) {
    final _$actionInfo = _$SettingsStoreBaseActionController.startAction(
        name: 'SettingsStoreBase.setApply');
    try {
      return super.setApply(value);
    } finally {
      _$SettingsStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
load: ${load},
status: ${status},
apply: ${apply},
isApplying: ${isApplying}
    ''';
  }
}
