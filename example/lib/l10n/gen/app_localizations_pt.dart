import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'POS Checkout Demo';

  @override
  String get languageTooltip => 'Idioma';

  @override
  String get themeTooltip => 'Tema';

  @override
  String get themeSystem => 'Igual ao celular';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get methodCredit => 'Crédito';

  @override
  String get methodDebit => 'Débito';

  @override
  String get methodVoucher => 'Vale-refeição';

  @override
  String get methodPix => 'Pix';

  @override
  String methodWithInstallments(String method, int count) {
    return '$method · ${count}x';
  }

  @override
  String get retryButton => 'Tentar de novo';

  @override
  String get newPaymentButton => 'Novo pagamento';

  @override
  String get terminalBusy => 'O terminal está ocupado com outra operação. Aguarde um momento.';

  @override
  String get checkoutHistoryTooltip => 'Transações';

  @override
  String get checkoutSettingsTooltip => 'Configurações';

  @override
  String get formTitle => 'Novo pagamento';

  @override
  String get formAmountLabel => 'Valor';

  @override
  String get formAmountHint => '0,00';

  @override
  String get formInstallmentsLabel => 'Parcelas';

  @override
  String get formSinglePayment => 'À vista';

  @override
  String formInstallmentOption(int count) {
    return '${count}x';
  }

  @override
  String get formChargeButton => 'Cobrar';

  @override
  String get formTestAmountsTitle => 'Valores de teste';

  @override
  String get formTestAmountsHint => 'Os gateways simulados decidem o resultado pelos centavos.';

  @override
  String get formErrorInvalidAmount => 'Informe um valor maior que zero.';

  @override
  String formErrorAmountTooHigh(String max) {
    return 'O valor máximo é $max.';
  }

  @override
  String get formErrorInstallments => 'Só o crédito aceita parcelas.';

  @override
  String get magicApproved => 'Aprovado';

  @override
  String get magicDeclined => 'Recusado';

  @override
  String get magicTimeout => 'Sem resposta';

  @override
  String get magicTerminalError => 'Erro no terminal';

  @override
  String get magicCustomerCancels => 'Cliente cancela';

  @override
  String magicChip(String label, String cents) {
    return '$label · ,$cents';
  }

  @override
  String get processingConnecting => 'Conectando ao terminal...';

  @override
  String get processingHint => 'Siga as instruções do terminal. Não saia desta tela.';

  @override
  String get stepCardRead => 'Cartão lido';

  @override
  String stepCardReadWith(String mode) {
    return 'Cartão lido ($mode)';
  }

  @override
  String get stepAuthorizing => 'Autorizando...';

  @override
  String get stepFinished => 'Finalizado';

  @override
  String get receiptApproved => 'Pagamento aprovado';

  @override
  String get fieldMethod => 'Forma de pagamento';

  @override
  String get fieldCard => 'Cartão';

  @override
  String get fieldNumber => 'Número';

  @override
  String get fieldAuthorization => 'Autorização';

  @override
  String get fieldTransaction => 'Transação';

  @override
  String get fieldOrder => 'Pedido';

  @override
  String get fieldDate => 'Data';

  @override
  String get fieldGateway => 'Gateway';

  @override
  String get fieldApprovedAt => 'Aprovada em';

  @override
  String get fieldCancelledAt => 'Cancelada em';

  @override
  String get rejectionDeclinedTitle => 'Pagamento recusado';

  @override
  String get rejectionDeclinedText => 'O emissor do cartão recusou o pagamento.';

  @override
  String get rejectionInsufficientFundsTitle => 'Saldo insuficiente';

  @override
  String get rejectionInsufficientFundsText => 'O cartão não tem saldo ou limite suficiente.';

  @override
  String get rejectionTimedOutTitle => 'O terminal não respondeu';

  @override
  String get rejectionTimedOutText => 'Confira o terminal antes de cobrar de novo.';

  @override
  String get rejectionCancelledTitle => 'Cancelado no terminal';

  @override
  String get rejectionCancelledText => 'O cliente cancelou o pagamento.';

  @override
  String get rejectionTerminalErrorTitle => 'Erro no terminal';

  @override
  String get rejectionTerminalErrorText => 'O terminal não conseguiu concluir o pagamento.';

  @override
  String get failedTitle => 'O pagamento não começou';

  @override
  String get failureNotReady => 'O terminal não está pronto. Confira nas Configurações.';

  @override
  String get failureInvalidPayment => 'Pagamento inválido. Confira os valores.';

  @override
  String get failureUnexpected => 'Erro inesperado. Confira o terminal antes de cobrar de novo.';

  @override
  String get changePaymentButton => 'Alterar pagamento';

  @override
  String get transactionsTitle => 'Transações';

  @override
  String get historyEmpty => 'Nenhum pagamento ainda. Os pagamentos aprovados aparecem aqui.';

  @override
  String get historyFailed => 'Não foi possível ler o histórico.';

  @override
  String get statusApproved => 'Aprovada';

  @override
  String get statusCancelled => 'Cancelada';

  @override
  String get detailTitle => 'Transação';

  @override
  String get detailNotFound => 'Esta transação não está no histórico.';

  @override
  String get cancelDialogTitle => 'Cancelar esta transação?';

  @override
  String cancelDialogBody(String amount) {
    return '$amount volta para o cliente. Não dá para desfazer.';
  }

  @override
  String get cancelDialogKeep => 'Manter';

  @override
  String get cancelTransactionButton => 'Cancelar transação';

  @override
  String get cancelInProgress => 'Cancelando no terminal... Não saia desta tela.';

  @override
  String get cancelDone => 'Transação cancelada.';

  @override
  String get refusalNotFound => 'O terminal não conhece esta transação. Ela pode ser de outro gateway ou de uma sessão anterior do terminal simulado.';

  @override
  String get refusalAlreadyCancelled => 'Esta transação já foi cancelada.';

  @override
  String get refusalTimedOut => 'O terminal não respondeu. Tente de novo.';

  @override
  String get refusalTerminalError => 'O terminal não conseguiu cancelar a transação.';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get terminalCardTitle => 'Terminal';

  @override
  String get refreshTooltip => 'Atualizar';

  @override
  String get statusUnknown => 'Desconhecido';

  @override
  String get statusNotStarted => 'Não iniciado (inicia no primeiro pagamento)';

  @override
  String statusReady(String gateway) {
    return '$gateway · pronto';
  }

  @override
  String statusBusy(String gateway) {
    return '$gateway · ocupado';
  }

  @override
  String get statusUnknownGateway => 'Gateway desconhecido';

  @override
  String get gatewayTitle => 'Gateway';

  @override
  String get simPayDescription => 'SDK bloqueante, rodando numa thread de fundo. Uma mensagem de \"processando\" por pagamento.';

  @override
  String get novaPayDescription => 'SDK por callbacks, com mensagens de tela ao vivo: insira o cartão, digite a senha, retire o cartão.';

  @override
  String get terminalIdLabel => 'ID do terminal';

  @override
  String get timeoutLabel => 'Tempo limite do pagamento';

  @override
  String timeoutOption(int seconds) {
    return '$seconds segundos';
  }

  @override
  String get applyButton => 'Aplicar';

  @override
  String applying(String gateway) {
    return 'Reiniciando o terminal com $gateway...';
  }

  @override
  String applied(String gateway, String terminalId) {
    return '$gateway pronto no terminal $terminalId.';
  }

  @override
  String get settingsInvalidTerminalId => 'O ID do terminal aceita de 3 a 20 letras, números ou hífens.';

  @override
  String get settingsBusy => 'O terminal está ocupado. Aguarde o pagamento ou o cancelamento terminar.';

  @override
  String get settingsInvalid => 'Confira as configurações e tente de novo.';

  @override
  String get settingsStartFailed => 'O terminal não iniciou com estas configurações. O próximo pagamento tenta de novo.';
}
