// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'language_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$LanguageStore on LanguageStoreBase, Store {
  late final _$languageAtom =
      Atom(name: 'LanguageStoreBase.language', context: context);

  @override
  AppLanguage get language {
    _$languageAtom.reportRead();
    return super.language;
  }

  @override
  set language(AppLanguage value) {
    _$languageAtom.reportWrite(value, super.language, () {
      super.language = value;
    });
  }

  late final _$LanguageStoreBaseActionController =
      ActionController(name: 'LanguageStoreBase', context: context);

  @override
  void setLanguage(AppLanguage value) {
    final _$actionInfo = _$LanguageStoreBaseActionController.startAction(
        name: 'LanguageStoreBase.setLanguage');
    try {
      return super.setLanguage(value);
    } finally {
      _$LanguageStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
language: ${language}
    ''';
  }
}
