# pos_checkout_demo

🇧🇷 Português · 🇺🇸 [English](README.en.md)

App de exemplo do plugin `pos_payment_kit`: um checkout de POS para o
fictício "Café Aurora", feito com **flutter_modular 6** e **MobX**. Os
gateways são simulados no lado nativo.

## Idioma

O código é em inglês. A interface é em **português (padrão) ou inglês**,
com a localização do Flutter (`flutter_localizations` + `gen-l10n`):

- `lib/l10n/app_pt.arb` e `lib/l10n/app_en.arb` guardam todos os textos da
  interface, com chaves em inglês (`formChargeButton`,
  `rejectionInsufficientFundsTitle`...).
- O **botão de idioma** (ícone de tradução), no topo da tela de checkout,
  troca o idioma. O `LanguageController` (em `core/language/`) salva a
  escolha no shared_preferences, o `AppWidget` redesenha o app na hora, e o
  `TerminalDatasource.setLanguage` reinicia o terminal (`dispose` +
  `initialize` com o novo `language`), para os textos da tela do terminal
  acompanharem a interface. Um terminal que ainda não iniciou já inicia no
  idioma novo.
- `lib/l10n/gen/` é gerado pelo `make codegen` e commitado; o CI confere se
  está atualizado, como o código do MobX.
- Domínio, data e controllers não guardam textos de interface. Eles
  devolvem enums (`PaymentFormError`, `RejectionReason`, `CheckoutFailure`,
  `CancellationRefusal`, `SettingsFailure`...), e o
  `presentation/*_texts.dart` de cada módulo converte em texto.
- Os valores são **sempre em reais**; só a pontuação segue o idioma:
  `R$ 1.234,56` em português, `R$ 1,234.56` em inglês. As datas são
  `26/11/2026 14:05` em português e `2026-11-26 14:05` em inglês. O campo de
  valor aceita os dois formatos (`1.234,56`, `1,234.56`, `25,90`, `25.90`,
  `25`).
- Adicionar um idioma é adicionar um arquivo `.arb`; o código não muda.

```sh
make app-run          # na raiz do repositório, com um aparelho conectado
make app-release-apk  # APK de release, assinado com a chave de debug
```

## Estrutura

```
lib/app/
  app_module.dart        módulo raiz: importa o CoreModule, rotas
  app_widget.dart        MaterialApp.router(routerConfig: Modular.routerConfig)
  core/
    core_module.dart     exportedBinds: PosPaymentKit, TerminalDatasource,
                         TerminalSettingsStorage, TransactionsLocalDatasource,
                         AppLanguageStorage, LanguageStore, LanguageController
    data/                TerminalDatasource: inicia o terminal uma vez e o
                         troca (dispose + initialize);
                         TerminalSettingsStorage, AppLanguageStorage e
                         TransactionsLocalDatasource: shared_preferences
    domain/              TerminalSettings, Gateway, PaymentMethod, AppLanguage
    formatters/          valores e datas (pontuação de cada idioma)
    l10n/                context.l10n, textos e formatos compartilhados
    language/            store, controller e botão de idioma
  modules/checkout/      rota "/"
    checkout_module.dart importa o CoreModule, binds, rotas
    checkout_binds.dart  void checkoutBinds(Injector i)
    data/                datasource (o único código que conhece o plugin),
                         models com fromJson/toJson, repository
    domain/              entidades, enums, exceptions, contrato do repository
    presentation/        controller (regras), store MobX (só estado),
                         estados sealed, página com Observer + switch
  modules/transactions/  rotas "/transactions/" e "/transactions/:id"
                         (mesmas camadas do checkout)
  modules/settings/      rota "/settings/" (mesmas camadas do checkout)
lib/l10n/                app_pt.arb, app_en.arb e gen/ (gerado)
```

## Fluxo de checkout

1. **Formulário:** valor, método e parcelas (só no crédito). Os chips de
   valores de teste preenchem os valores mágicos.
2. **Processamento:** as mensagens do terminal chegam ao vivo pelo event
   channel ("Insira ou aproxime o cartão", "Digite a senha"... ou os textos
   em inglês). O `PopScope` bloqueia o botão voltar enquanto o pagamento
   roda.
3. **Comprovante** para um pagamento aprovado, ou uma tela de erro (recusado,
   timeout, erro no terminal, cancelado pelo cliente, terminal ocupado) com
   "Tentar de novo" e "Alterar pagamento".

Todo pagamento aprovado fica salvo no histórico local.

## Fluxo de transações

1. **Histórico** (`/transactions/`, o ícone de recibo na tela de checkout):
   os pagamentos aprovados, do mais novo para o mais antigo, com o status.
2. **Detalhe** (`/transactions/:id`): todos os campos do comprovante e
   "Cancelar transação", com um diálogo de confirmação.
3. **Cancelamento:** o `cancel` do plugin roda no terminal. Enquanto roda, o
   botão voltar fica bloqueado; depois, a tela mostra "Transação cancelada"
   ou o motivo da recusa (não encontrada, já cancelada, ocupado, timeout,
   erro no terminal). O histórico guarda o novo status.

Os terminais simulados guardam as transações só na memória, então um
pagamento de uma sessão anterior do app aparece como "não encontrada" no
terminal.

## Fluxo de configurações

1. **Configurações** (`/settings/`, o ícone de engrenagem na tela de
   checkout): o estado do terminal pelo `getStatus` (não iniciado, pronto ou
   ocupado), o gateway (SimPay ou NovaPay), o id do terminal e o timeout do
   pagamento.
2. **Aplicar:** o app confere se o terminal não está ocupado, chama
   `dispose`, salva as configurações e chama `initialize` com as novas.
   Enquanto roda, o botão voltar fica bloqueado; depois, a tela mostra o
   novo estado, ou por que falhou.
3. As configurações ficam salvas, então o app inicia o mesmo gateway depois
   de reiniciar. Na primeira vez, usa o NovaPay no terminal `AURORA-01`. O
   terminal inicia no primeiro pagamento, cancelamento ou aplicação.

## Testes

```sh
make test-app
```

- Data: models, datasources (com uma plataforma fake do plugin e o
  shared_preferences simulado) e repositories.
- Controllers: o `fake_async` reproduz a sequência do NovaPay segundo a
  segundo; os estados do cancelamento são conferidos passo a passo.
- App completo: `test/app/`, com o lado nativo do plugin trocado pelo
  `PosPaymentKitPlatform.instance`. Cada arquivo monta o app uma vez: veja o
  motivo em `test/app/app_harness.dart`.
- `integration_test/` roda os gateways reais num aparelho:
  `cd example && fvm flutter test integration_test`.
