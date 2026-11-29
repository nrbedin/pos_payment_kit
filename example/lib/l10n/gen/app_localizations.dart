import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt')
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'POS Checkout Demo'**
  String get appTitle;

  /// No description provided for @languageTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get languageTooltip;

  /// No description provided for @themeTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Tema'**
  String get themeTooltip;

  /// No description provided for @themeSystem.
  ///
  /// In pt, this message translates to:
  /// **'Igual ao celular'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get themeDark;

  /// No description provided for @methodCredit.
  ///
  /// In pt, this message translates to:
  /// **'Crédito'**
  String get methodCredit;

  /// No description provided for @methodDebit.
  ///
  /// In pt, this message translates to:
  /// **'Débito'**
  String get methodDebit;

  /// No description provided for @methodVoucher.
  ///
  /// In pt, this message translates to:
  /// **'Vale-refeição'**
  String get methodVoucher;

  /// No description provided for @methodPix.
  ///
  /// In pt, this message translates to:
  /// **'Pix'**
  String get methodPix;

  /// No description provided for @methodWithInstallments.
  ///
  /// In pt, this message translates to:
  /// **'{method} · {count}x'**
  String methodWithInstallments(String method, int count);

  /// No description provided for @retryButton.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get retryButton;

  /// No description provided for @newPaymentButton.
  ///
  /// In pt, this message translates to:
  /// **'Novo pagamento'**
  String get newPaymentButton;

  /// No description provided for @terminalBusy.
  ///
  /// In pt, this message translates to:
  /// **'O terminal está ocupado com outra operação. Aguarde um momento.'**
  String get terminalBusy;

  /// No description provided for @checkoutHistoryTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Transações'**
  String get checkoutHistoryTooltip;

  /// No description provided for @checkoutSettingsTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get checkoutSettingsTooltip;

  /// No description provided for @formTitle.
  ///
  /// In pt, this message translates to:
  /// **'Novo pagamento'**
  String get formTitle;

  /// No description provided for @formAmountLabel.
  ///
  /// In pt, this message translates to:
  /// **'Valor'**
  String get formAmountLabel;

  /// No description provided for @formAmountHint.
  ///
  /// In pt, this message translates to:
  /// **'0,00'**
  String get formAmountHint;

  /// No description provided for @formInstallmentsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Parcelas'**
  String get formInstallmentsLabel;

  /// No description provided for @formSinglePayment.
  ///
  /// In pt, this message translates to:
  /// **'À vista'**
  String get formSinglePayment;

  /// No description provided for @formInstallmentOption.
  ///
  /// In pt, this message translates to:
  /// **'{count}x'**
  String formInstallmentOption(int count);

  /// No description provided for @formChargeButton.
  ///
  /// In pt, this message translates to:
  /// **'Cobrar'**
  String get formChargeButton;

  /// No description provided for @formTestAmountsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Valores de teste'**
  String get formTestAmountsTitle;

  /// No description provided for @formTestAmountsHint.
  ///
  /// In pt, this message translates to:
  /// **'Os gateways simulados decidem o resultado pelos centavos.'**
  String get formTestAmountsHint;

  /// No description provided for @formErrorInvalidAmount.
  ///
  /// In pt, this message translates to:
  /// **'Informe um valor maior que zero.'**
  String get formErrorInvalidAmount;

  /// No description provided for @formErrorAmountTooHigh.
  ///
  /// In pt, this message translates to:
  /// **'O valor máximo é {max}.'**
  String formErrorAmountTooHigh(String max);

  /// No description provided for @formErrorInstallments.
  ///
  /// In pt, this message translates to:
  /// **'Só o crédito aceita parcelas.'**
  String get formErrorInstallments;

  /// No description provided for @magicApproved.
  ///
  /// In pt, this message translates to:
  /// **'Aprovado'**
  String get magicApproved;

  /// No description provided for @magicDeclined.
  ///
  /// In pt, this message translates to:
  /// **'Recusado'**
  String get magicDeclined;

  /// No description provided for @magicTimeout.
  ///
  /// In pt, this message translates to:
  /// **'Sem resposta'**
  String get magicTimeout;

  /// No description provided for @magicTerminalError.
  ///
  /// In pt, this message translates to:
  /// **'Erro no terminal'**
  String get magicTerminalError;

  /// No description provided for @magicCustomerCancels.
  ///
  /// In pt, this message translates to:
  /// **'Cliente cancela'**
  String get magicCustomerCancels;

  /// No description provided for @magicChip.
  ///
  /// In pt, this message translates to:
  /// **'{label} · ,{cents}'**
  String magicChip(String label, String cents);

  /// No description provided for @processingConnecting.
  ///
  /// In pt, this message translates to:
  /// **'Conectando ao terminal...'**
  String get processingConnecting;

  /// No description provided for @processingHint.
  ///
  /// In pt, this message translates to:
  /// **'Siga as instruções do terminal. Não saia desta tela.'**
  String get processingHint;

  /// No description provided for @stepCardRead.
  ///
  /// In pt, this message translates to:
  /// **'Cartão lido'**
  String get stepCardRead;

  /// No description provided for @stepCardReadWith.
  ///
  /// In pt, this message translates to:
  /// **'Cartão lido ({mode})'**
  String stepCardReadWith(String mode);

  /// No description provided for @stepAuthorizing.
  ///
  /// In pt, this message translates to:
  /// **'Autorizando...'**
  String get stepAuthorizing;

  /// No description provided for @stepFinished.
  ///
  /// In pt, this message translates to:
  /// **'Finalizado'**
  String get stepFinished;

  /// No description provided for @receiptApproved.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento aprovado'**
  String get receiptApproved;

  /// No description provided for @fieldMethod.
  ///
  /// In pt, this message translates to:
  /// **'Forma de pagamento'**
  String get fieldMethod;

  /// No description provided for @fieldCard.
  ///
  /// In pt, this message translates to:
  /// **'Cartão'**
  String get fieldCard;

  /// No description provided for @fieldNumber.
  ///
  /// In pt, this message translates to:
  /// **'Número'**
  String get fieldNumber;

  /// No description provided for @fieldAuthorization.
  ///
  /// In pt, this message translates to:
  /// **'Autorização'**
  String get fieldAuthorization;

  /// No description provided for @fieldTransaction.
  ///
  /// In pt, this message translates to:
  /// **'Transação'**
  String get fieldTransaction;

  /// No description provided for @fieldOrder.
  ///
  /// In pt, this message translates to:
  /// **'Pedido'**
  String get fieldOrder;

  /// No description provided for @fieldDate.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get fieldDate;

  /// No description provided for @fieldGateway.
  ///
  /// In pt, this message translates to:
  /// **'Gateway'**
  String get fieldGateway;

  /// No description provided for @fieldApprovedAt.
  ///
  /// In pt, this message translates to:
  /// **'Aprovada em'**
  String get fieldApprovedAt;

  /// No description provided for @fieldCancelledAt.
  ///
  /// In pt, this message translates to:
  /// **'Cancelada em'**
  String get fieldCancelledAt;

  /// No description provided for @rejectionDeclinedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento recusado'**
  String get rejectionDeclinedTitle;

  /// No description provided for @rejectionDeclinedText.
  ///
  /// In pt, this message translates to:
  /// **'O emissor do cartão recusou o pagamento.'**
  String get rejectionDeclinedText;

  /// No description provided for @rejectionInsufficientFundsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Saldo insuficiente'**
  String get rejectionInsufficientFundsTitle;

  /// No description provided for @rejectionInsufficientFundsText.
  ///
  /// In pt, this message translates to:
  /// **'O cartão não tem saldo ou limite suficiente.'**
  String get rejectionInsufficientFundsText;

  /// No description provided for @rejectionTimedOutTitle.
  ///
  /// In pt, this message translates to:
  /// **'O terminal não respondeu'**
  String get rejectionTimedOutTitle;

  /// No description provided for @rejectionTimedOutText.
  ///
  /// In pt, this message translates to:
  /// **'Confira o terminal antes de cobrar de novo.'**
  String get rejectionTimedOutText;

  /// No description provided for @rejectionCancelledTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cancelado no terminal'**
  String get rejectionCancelledTitle;

  /// No description provided for @rejectionCancelledText.
  ///
  /// In pt, this message translates to:
  /// **'O cliente cancelou o pagamento.'**
  String get rejectionCancelledText;

  /// No description provided for @rejectionTerminalErrorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Erro no terminal'**
  String get rejectionTerminalErrorTitle;

  /// No description provided for @rejectionTerminalErrorText.
  ///
  /// In pt, this message translates to:
  /// **'O terminal não conseguiu concluir o pagamento.'**
  String get rejectionTerminalErrorText;

  /// No description provided for @failedTitle.
  ///
  /// In pt, this message translates to:
  /// **'O pagamento não começou'**
  String get failedTitle;

  /// No description provided for @failureNotReady.
  ///
  /// In pt, this message translates to:
  /// **'O terminal não está pronto. Confira nas Configurações.'**
  String get failureNotReady;

  /// No description provided for @failureInvalidPayment.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento inválido. Confira os valores.'**
  String get failureInvalidPayment;

  /// No description provided for @failureUnexpected.
  ///
  /// In pt, this message translates to:
  /// **'Erro inesperado. Confira o terminal antes de cobrar de novo.'**
  String get failureUnexpected;

  /// No description provided for @changePaymentButton.
  ///
  /// In pt, this message translates to:
  /// **'Alterar pagamento'**
  String get changePaymentButton;

  /// No description provided for @transactionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Transações'**
  String get transactionsTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum pagamento ainda. Os pagamentos aprovados aparecem aqui.'**
  String get historyEmpty;

  /// No description provided for @historyFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível ler o histórico.'**
  String get historyFailed;

  /// No description provided for @statusApproved.
  ///
  /// In pt, this message translates to:
  /// **'Aprovada'**
  String get statusApproved;

  /// No description provided for @statusCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Cancelada'**
  String get statusCancelled;

  /// No description provided for @detailTitle.
  ///
  /// In pt, this message translates to:
  /// **'Transação'**
  String get detailTitle;

  /// No description provided for @detailNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Esta transação não está no histórico.'**
  String get detailNotFound;

  /// No description provided for @cancelDialogTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar esta transação?'**
  String get cancelDialogTitle;

  /// No description provided for @cancelDialogBody.
  ///
  /// In pt, this message translates to:
  /// **'{amount} volta para o cliente. Não dá para desfazer.'**
  String cancelDialogBody(String amount);

  /// No description provided for @cancelDialogKeep.
  ///
  /// In pt, this message translates to:
  /// **'Manter'**
  String get cancelDialogKeep;

  /// No description provided for @cancelTransactionButton.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar transação'**
  String get cancelTransactionButton;

  /// No description provided for @cancelInProgress.
  ///
  /// In pt, this message translates to:
  /// **'Cancelando no terminal... Não saia desta tela.'**
  String get cancelInProgress;

  /// No description provided for @cancelDone.
  ///
  /// In pt, this message translates to:
  /// **'Transação cancelada.'**
  String get cancelDone;

  /// No description provided for @refusalNotFound.
  ///
  /// In pt, this message translates to:
  /// **'O terminal não conhece esta transação. Ela pode ser de outro gateway ou de uma sessão anterior do terminal simulado.'**
  String get refusalNotFound;

  /// No description provided for @refusalAlreadyCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Esta transação já foi cancelada.'**
  String get refusalAlreadyCancelled;

  /// No description provided for @refusalTimedOut.
  ///
  /// In pt, this message translates to:
  /// **'O terminal não respondeu. Tente de novo.'**
  String get refusalTimedOut;

  /// No description provided for @refusalTerminalError.
  ///
  /// In pt, this message translates to:
  /// **'O terminal não conseguiu cancelar a transação.'**
  String get refusalTerminalError;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settingsTitle;

  /// No description provided for @terminalCardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Terminal'**
  String get terminalCardTitle;

  /// No description provided for @refreshTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar'**
  String get refreshTooltip;

  /// No description provided for @statusUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Desconhecido'**
  String get statusUnknown;

  /// No description provided for @statusNotStarted.
  ///
  /// In pt, this message translates to:
  /// **'Não iniciado (inicia no primeiro pagamento)'**
  String get statusNotStarted;

  /// No description provided for @statusReady.
  ///
  /// In pt, this message translates to:
  /// **'{gateway} · pronto'**
  String statusReady(String gateway);

  /// No description provided for @statusBusy.
  ///
  /// In pt, this message translates to:
  /// **'{gateway} · ocupado'**
  String statusBusy(String gateway);

  /// No description provided for @statusUnknownGateway.
  ///
  /// In pt, this message translates to:
  /// **'Gateway desconhecido'**
  String get statusUnknownGateway;

  /// No description provided for @gatewayTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gateway'**
  String get gatewayTitle;

  /// No description provided for @simPayDescription.
  ///
  /// In pt, this message translates to:
  /// **'SDK bloqueante, rodando numa thread de fundo. Uma mensagem de \"processando\" por pagamento.'**
  String get simPayDescription;

  /// No description provided for @novaPayDescription.
  ///
  /// In pt, this message translates to:
  /// **'SDK por callbacks, com mensagens de tela ao vivo: insira o cartão, digite a senha, retire o cartão.'**
  String get novaPayDescription;

  /// No description provided for @terminalIdLabel.
  ///
  /// In pt, this message translates to:
  /// **'ID do terminal'**
  String get terminalIdLabel;

  /// No description provided for @timeoutLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tempo limite do pagamento'**
  String get timeoutLabel;

  /// No description provided for @timeoutOption.
  ///
  /// In pt, this message translates to:
  /// **'{seconds} segundos'**
  String timeoutOption(int seconds);

  /// No description provided for @applyButton.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar'**
  String get applyButton;

  /// No description provided for @applying.
  ///
  /// In pt, this message translates to:
  /// **'Reiniciando o terminal com {gateway}...'**
  String applying(String gateway);

  /// No description provided for @applied.
  ///
  /// In pt, this message translates to:
  /// **'{gateway} pronto no terminal {terminalId}.'**
  String applied(String gateway, String terminalId);

  /// No description provided for @settingsInvalidTerminalId.
  ///
  /// In pt, this message translates to:
  /// **'O ID do terminal aceita de 3 a 20 letras, números ou hífens.'**
  String get settingsInvalidTerminalId;

  /// No description provided for @settingsBusy.
  ///
  /// In pt, this message translates to:
  /// **'O terminal está ocupado. Aguarde o pagamento ou o cancelamento terminar.'**
  String get settingsBusy;

  /// No description provided for @settingsInvalid.
  ///
  /// In pt, this message translates to:
  /// **'Confira as configurações e tente de novo.'**
  String get settingsInvalid;

  /// No description provided for @settingsStartFailed.
  ///
  /// In pt, this message translates to:
  /// **'O terminal não iniciou com estas configurações. O próximo pagamento tenta de novo.'**
  String get settingsStartFailed;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'pt': return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
