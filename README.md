# pos_payment_kit

🇧🇷 Português · 🇺🇸 [English](README.en.md)

[![CI](https://github.com/nrbedin/pos_payment_kit/actions/workflows/ci.yml/badge.svg)](https://github.com/nrbedin/pos_payment_kit/actions/workflows/ci.yml)

Plugin Flutter (Android, Java) que dá ao app **uma única API de pagamento**
para terminais POS Android. Cada adquirente ou terminal é um adapter nativo
escolhido por configuração, e o app Flutter nunca sabe qual SDK está por
baixo.

> Projeto de portfólio. Os gateways são fictícios e simulados: nenhum
> adquirente, terminal ou SDK proprietário real é usado. A loja do app de
> exemplo ("Café Aurora") também é fictícia.

<p>
  <img src="docs/screenshots/splash.png" alt="Splash" width="160">
  <img src="docs/screenshots/light-form.png" alt="Formulário de pagamento" width="160">
  <img src="docs/screenshots/light-processing.png" alt="Mensagens do terminal ao vivo" width="160">
  <img src="docs/screenshots/light-receipt.png" alt="Comprovante" width="160">
  <img src="docs/screenshots/dark-form.png" alt="Formulário no tema escuro" width="160">
</p>

## Funcionalidades

- **Uma única API Dart:** `initialize`, `pay`, `cancel`, `getStatus`, `events`
  e `dispose`, com tipos `sealed` para resultados e eventos.
- **Adapters nativos trocáveis:** dois gateways simulados com estilos de SDK
  opostos, para mostrar a normalização:
  - o **SimPay** tem um SDK bloqueante, que o adapter roda numa thread de
    fundo;
  - o **NovaPay** tem um SDK por listener, com mensagens de tela ao vivo.
- **Mensagens do terminal ao vivo** por um `EventChannel` ("Insira ou
  aproxime o cartão", "Digite a senha", "Retire o cartão"...), no idioma
  passado ao `initialize`: português do Brasil (o padrão) ou inglês.
- **Regras nativas compartilhadas**, iguais para todos os gateways:
  - uma operação por vez;
  - um timeout configurável, que aborta o SDK;
  - resultados sempre na main thread, entregues uma única vez;
  - códigos de erro normalizados;
  - número do cartão mascarado antes de sair do adapter.
- **Valores mágicos:** os centavos do valor decidem o resultado, como os
  cartões de teste de um sandbox.
- **App de exemplo** (`example/`, `pos_checkout_demo`) com **flutter_modular 6**
  e **MobX**: checkout, histórico de transações com cancelamento,
  configurações do terminal e troca de idioma.

## Arquitetura

```mermaid
flowchart LR
  subgraph App["App Flutter"]
    UI["Páginas + stores MobX"] --> Repo["Repositories"]
    Repo --> DS["Datasources<br/>(o único código que conhece o plugin)"]
  end

  subgraph Dart["pos_payment_kit (Dart)"]
    Facade["PosPaymentKit"] --> Platform["PosPaymentKitPlatform"]
    Platform --> MC["MethodChannelPosPaymentKit"]
  end

  subgraph Android["pos_payment_kit (Android, Java)"]
    Plugin["PosPaymentKitPlugin"] --> Session["TerminalSession<br/>ocupado · timeout · main thread"]
    Session --> Factory["GatewayFactory"]
    Factory --> SimPay["SimPayAdapter"]
    Factory --> NovaPay["NovaPayAdapter"]
    SimPay --> SimSdk["SimPayFakeSdk<br/>(bloqueante)"]
    NovaPay --> NovaSdk["NovaPayFakeSdk<br/>(listener)"]
  end

  DS --> Facade
  MC -- "MethodChannel<br/>dev.nrbedin/pos_payment_kit" --> Plugin
  Plugin -- "EventChannel<br/>dev.nrbedin/pos_payment_kit/events" --> MC
```

- **Dart:** a fachada conversa com uma platform interface
  (`plugin_platform_interface`), então os testes trocam o lado nativo por uma
  fake. Os mappers convertem os mapas do canal em objetos de domínio; uma
  resposta em formato inesperado vira `INVALID_RESPONSE`.
- **Android:** a `TerminalSession` guarda as regras comuns a todos os
  gateways. Cada adapter só traduz o seu SDK: tipos, threads e códigos de
  erro. Adicionar um gateway não muda a sessão, o canal nem o código Dart:
  veja [docs/ADDING_A_GATEWAY.md](docs/ADDING_A_GATEWAY.md) (em inglês).

### Camadas do app de exemplo

Cada módulo do app (`checkout`, `transactions`, `settings`) tem as mesmas
três camadas, e as dependências apontam sempre para o domínio:

```mermaid
flowchart LR
  subgraph P["presentation"]
    Page["Página<br/>(Observer + switch)"] --> Ctrl["Controller<br/>(regras de tela)"]
    Ctrl --> Store["Store MobX<br/>(só estado)"]
  end
  subgraph D["domain"]
    Entities["Entidades, enums,<br/>exceptions"]
    Contract["Contrato do repository"]
  end
  subgraph DA["data"]
    Impl["Repository impl"] --> Source["Datasource"]
    Source --> Models["Models<br/>(fromJson/toJson)"]
  end
  Ctrl --> Contract
  Impl -. implementa .-> Contract
  Source --> Plugin["pos_payment_kit"]
```

- **domain** não importa nada de fora dele: nem Flutter, nem MobX, nem o
  plugin. Entidades, enums de erro e o contrato do repository.
- **data** implementa o contrato. Só o datasource conhece o plugin; os
  models convertem os tipos do plugin e do shared_preferences em entidades.
- **presentation** depende só do contrato. O controller tem as regras, a
  store MobX guarda o estado (estados `sealed`), e a página desenha cada
  estado com um `switch`. Os textos ficam em `*_texts.dart` e nos `.arb`:
  o domínio devolve enums, nunca textos.
- **Injeção:** cada módulo do flutter_modular registra os seus binds; o
  `CoreModule` exporta o que é compartilhado (o terminal, o armazenamento,
  o idioma). Os testes trocam o lado nativo do plugin por uma fake e testam
  cada camada separada, além do app completo.

### Um pagamento NovaPay

```mermaid
sequenceDiagram
  autonumber
  participant UI as UI Flutter
  participant Kit as PosPaymentKit
  participant Plugin as PosPaymentKitPlugin
  participant Session as TerminalSession
  participant Adapter as NovaPayAdapter
  participant SDK as NovaPayFakeSdk

  UI->>Kit: events.listen()
  UI->>Kit: pay(PaymentRequest)
  Kit->>Plugin: MethodChannel "pay"
  Plugin->>Session: pay(request)
  Session->>Session: ocupado = true, inicia o timeout
  Session->>Adapter: pay(request, events, callback)
  Adapter->>SDK: startTransaction(listener)
  SDK-->>Adapter: onDisplayMessage("Insira ou aproxime o cartão")
  Adapter-->>Session: evento display (thread do SDK)
  Session-->>Plugin: post para a main thread
  Plugin-->>UI: EventChannel {type: display}
  SDK-->>Adapter: onCardDetected, "Digite a senha", onAuthorizing...
  Adapter-->>UI: eventos cardRead / display / processing
  SDK-->>Adapter: onApproved(recibo com o PAN completo)
  Adapter-->>Session: PaymentResult.approved(PAN mascarado)
  Session->>Session: ocupado = false, cancela o timeout
  Session-->>Plugin: evento finished, depois o resultado (main thread)
  Plugin-->>Kit: {status: approved, transactionId, maskedPan...}
  Kit-->>UI: PaymentApproved
```

Se o terminal não responde a tempo (um valor `,13`), o timeout da sessão
dispara: ela chama `abort()` no adapter, devolve `timedOut` e descarta
qualquer resposta atrasada do SDK.

## Uso

```dart
final kit = PosPaymentKit();

await kit.initialize(
  gateway: GatewayType.novaPay,
  terminalId: 'AURORA-01',
  paymentTimeout: const Duration(seconds: 30), // o padrão
  language: TerminalLanguage.english, // textos do terminal; pt-BR por padrão
);

final subscription = kit.events.listen((event) {
  if (event is PaymentDisplayMessage) print(event.message);
});

final result = await kit.pay(PaymentRequest(
  amountInCents: 2590,
  method: PaymentMethod.credit,
  installments: 2,
  orderId: 'order-42',
));

switch (result) {
  case PaymentApproved(:final transactionId, :final maskedPan):
    print('Aprovado: $transactionId ($maskedPan)');
  case PaymentDeclined(:final errorCode):
    print('Recusado: ${errorCode.code}');
  case PaymentCancelled():
  case PaymentTimedOut():
  case PaymentFailed():
    print('Não aprovado: $result');
}

await subscription.cancel();
```

- O resultado de um pagamento, inclusive um cartão recusado, é um
  `PaymentResult`. Um comando que falha antes de ter resultado (não
  inicializado, gateway ocupado, resposta inválida) lança uma
  `PosPaymentException` com um `PosErrorCode` normalizado.
- `cancel(transactionId)` estorna um pagamento aprovado e devolve um
  `CancellationResult` (sucesso, ou recusa com um código).
- Chamar `initialize` de novo troca o gateway em uso. `dispose` o encerra.

## Gateways

| Gateway | Estilo do SDK (simulado) | Threads | Mensagens do terminal |
|---|---|---|---|
| `simPay` | Chamadas bloqueantes com códigos numéricos de resposta (`51` saldo insuficiente, `96` falha...) | O adapter roda cada chamada num executor de fundo, com uma thread | Um evento `processing` |
| `novaPay` | Callbacks de listener com tipos próprios (`NovaError`, motivos de recusa, recibos) | O SDK responde da própria thread; o adapter não precisa de nenhuma | Textos de tela ao vivo, com atrasos realistas |

## Valores mágicos

Os gateways simulados decidem o resultado pelos centavos do valor:

| Centavos | Resultado | Resultado no Dart |
|---|---|---|
| `,05` | Recusado: saldo insuficiente | `PaymentDeclined(INSUFFICIENT_FUNDS)` |
| `,13` | O terminal nunca responde | `PaymentTimedOut` (depois do `paymentTimeout`) |
| `,66` | Erro no terminal | `PaymentFailed(TERMINAL_ERROR)` |
| `,77` | Cancelado pelo cliente | `PaymentCancelled` |
| qualquer outro | Aprovado | `PaymentApproved` |

## Contrato do canal

- MethodChannel: `dev.nrbedin/pos_payment_kit`
- EventChannel: `dev.nrbedin/pos_payment_kit/events`

| Método | Argumentos | Retorno |
|---|---|---|
| `initialize` | `{gateway, terminalId, timeoutMs?, language?}` | `null` ou `PlatformException(code)` |
| `pay` | `{amountInCents, method, installments, orderId}` | `{status, transactionId?, authorizationCode?, cardBrand?, maskedPan?, errorCode?, message?}` |
| `cancel` | `{transactionId}` | `{status, errorCode?, message?}` |
| `getStatus` | nenhum | `{initialized, gateway?, busy}` |
| `dispose` | nenhum | `null` |

- `gateway`: `simPay` ou `novaPay`.
- `timeoutMs`: quanto tempo um pagamento ou cancelamento pode levar antes de
  terminar em timeout (padrão 30 000). Esse timer fica no lado nativo.
- `language`: idioma dos textos que o terminal mostra ao cliente, `pt-BR`
  (padrão) ou `en`. Muda só os textos da tela, nunca os valores, a moeda ou
  os códigos. Para trocar, chame `initialize` de novo.
- Roda um pagamento ou cancelamento por vez; outra chamada recebe
  `GATEWAY_BUSY`.
- `method`: `credit`, `debit`, `voucher` ou `pix`. Só `credit` aceita mais
  de uma parcela (até 12).
- Status do `pay`: `approved`, `declined`, `cancelled`, `timedOut` ou
  `failed`.
- Status do `cancel`: `cancelled` ou `rejected`. O `cancel` estorna um
  pagamento aprovado; ele não interrompe um pagamento em andamento.
- Evento: `{type, message?, orderId?, timestamp}`:
  - `type` é `display`, `processing`, `cardRead` ou `finished`;
  - `timestamp` é em milissegundos desde a epoch.
  - Todo pagamento termina com um evento `finished`.
- Códigos de erro (`PlatformException.code` e `errorCode`):
  `NOT_INITIALIZED`, `INVALID_ARGUMENT`, `UNKNOWN_GATEWAY`, `GATEWAY_BUSY`,
  `DECLINED`, `INSUFFICIENT_FUNDS`, `TIMEOUT`, `TERMINAL_ERROR`,
  `CANCELLED_BY_CUSTOMER`, `TRANSACTION_NOT_FOUND`, `ALREADY_CANCELLED`.
  - No Dart, qualquer outro código vira `UNKNOWN`, e o código original fica
    em `rawCode`.
  - Uma resposta em formato inesperado vira `INVALID_RESPONSE`.

## Regras nativas

- Nada bloqueia a main thread. Resultados e eventos sempre voltam ao Dart
  pela main thread.
- Cada operação recebe exatamente uma resposta. Uma resposta atrasada,
  depois de um timeout ou de um `dispose`, é descartada.
- Os logs usam a tag `PosPaymentKit` e o id do pedido, da transação ou do
  terminal (`adb logcat -s PosPaymentKit`).
- O número completo do cartão nunca sai do adapter, nem nos logs. Só
  `**** **** **** 1234` chega ao Dart.
- Os ids de transação têm o prefixo do gateway (`SP-`, `NP-`), então um
  gateway nunca cancela a transação de outro.

## App de exemplo

`example/` (`pos_checkout_demo`) é um checkout de POS para o "Café Aurora",
feito com flutter_modular 6 e MobX. Só a camada `data/` de cada módulo
conhece o plugin. O código é em inglês. A interface é em **português ou
inglês** (localização do Flutter, `lib/l10n/app_pt.arb` e `app_en.arb`), com
um botão de idioma no topo da tela de checkout. Os valores são sempre em
reais. Veja [example/README.md](example/README.md) para a estrutura e os
fluxos:

- **Checkout:** valor, método, parcelas e atalhos para os valores mágicos. As
  mensagens do terminal aparecem ao vivo, e o botão voltar fica bloqueado
  durante o pagamento. O resultado é um comprovante, ou uma tela de erro com
  "Tentar de novo".
- **Transações:** histórico local (shared_preferences), detalhe e
  "Cancelar transação" pelo plugin.
- **Configurações:** escolha do gateway, do id do terminal e do timeout.
  Aplicar chama `dispose` e `initialize`, e mostra o estado do terminal.
- **Idioma:** a troca redesenha o app e reinicia o terminal no mesmo idioma,
  então os textos da tela do terminal acompanham a interface.
- **Tema:** claro, escuro ou igual ao celular, pelo botão de tema no topo
  da tela de checkout. A escolha fica salva.

```sh
make app-run          # com um aparelho ou emulador conectado
make app-release-apk  # APK de release (assinado com a chave de debug)
```

## Testes

| Onde | O quê | Quantidade |
|---|---|---|
| `test/` | Dart: domínio, mappers, method e event channels (lado nativo simulado), fachada (plataforma fake) | 54 |
| `android/src/test/` | JUnit 4: regras da sessão (scheduler fake com relógio manual), DTOs, factory, valores mágicos, máscara do PAN, os dois adapters e SDKs fake, chamadas do plugin, idioma do terminal | 80 |
| `example/test/` | App: models, datasources, repositories, controllers (`fake_async`), fluxos completos com uma plataforma fake do plugin, nos dois idiomas, splash, tema | 93 |
| `example/integration_test/` | Os dois gateways reais de ponta a ponta, num aparelho | — |

```sh
make check                                           # tudo o que o CI roda
cd example && fvm flutter test integration_test      # precisa de um aparelho
```

## Desenvolvimento

A versão do Flutter (3.27.1) está fixada no `.fvmrc` e é usada pelo
[FVM](https://fvm.app). O build Android precisa do JDK 17
(`brew install openjdk@17`).

```sh
make setup          # instala o Flutter fixado e baixa as dependências
make check          # formatação, análise, testes Dart, do app e JUnit
make codegen        # gera de novo o código do MobX e da localização (commitado)
make                # lista todos os comandos
```

O CI (GitHub Actions) lê a versão do Flutter no `.fvmrc` e roda `make deps`,
`make check-codegen` e `make check`.

- **Plugin:** Java 17, AGP 8.7.3.
- **App de exemplo:** Gradle 8.10.2, Kotlin 2.2.0.

## Autora

**Naiara Bedin**: desenvolvedora de software.

- Portfólio: [nrbedin.github.io](https://nrbedin.github.io)
- LinkedIn: [linkedin.com/in/naiara-bedin](https://www.linkedin.com/in/naiara-bedin)
- GitHub: [@nrbedin](https://github.com/nrbedin)

Outro projeto: [pix_brcode](https://github.com/nrbedin/pix_brcode), geração e
leitura de BR Code Pix em Dart.

## Licença

[MIT](LICENSE)
