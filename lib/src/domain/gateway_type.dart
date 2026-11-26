/// Payment gateways the plugin can use.
///
/// Both gateways are fictional and simulated on the native side. The enum
/// [name] is the value sent over the platform channel.
enum GatewayType {
  /// Gateway with a blocking SDK. The native adapter runs it on a background
  /// thread.
  simPay,

  /// Gateway with a callback SDK that sends screen messages during the
  /// payment.
  novaPay,
}
