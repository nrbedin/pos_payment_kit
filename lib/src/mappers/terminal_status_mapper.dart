import '../domain/gateway_type.dart';
import '../domain/terminal_status.dart';
import 'map_reader.dart';

/// Reads the map returned by the `getStatus` method.
abstract final class TerminalStatusMapper {
  /// Returns the status in [map]. Throws a [FormatException] when the map
  /// is not a valid status.
  static TerminalStatus fromMap(Map<Object?, Object?> map) {
    final gatewayName = map.optionalField<String>('gateway');
    final gateway = gatewayName == null
        ? null
        : GatewayType.values.asNameMap()[gatewayName];
    if (gatewayName != null && gateway == null) {
      throw FormatException('Unknown gateway "$gatewayName"');
    }
    return TerminalStatus(
      initialized: map.requireField<bool>('initialized'),
      busy: map.requireField<bool>('busy'),
      gateway: gateway,
    );
  }
}
