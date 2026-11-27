import 'package:pos_payment_kit/pos_payment_kit.dart' as pos;

import '../../../../core/domain/payment_method.dart';
import '../../domain/entities/checkout_request.dart';

/// A payment request as the data layer sends it to the plugin.
class PaymentRequestModel {
  /// Creates the model.
  const PaymentRequestModel({
    required this.orderId,
    required this.amountInCents,
    required this.method,
    required this.installments,
  });

  /// Model of [request].
  factory PaymentRequestModel.fromEntity(CheckoutRequest request) =>
      PaymentRequestModel(
        orderId: request.orderId,
        amountInCents: request.amountInCents,
        method: request.method.name,
        installments: request.installments,
      );

  /// Reads a model saved with [toJson].
  factory PaymentRequestModel.fromJson(Map<String, Object?> json) =>
      PaymentRequestModel(
        orderId: json['orderId']! as String,
        amountInCents: json['amountInCents']! as int,
        method: json['method']! as String,
        installments: json['installments']! as int,
      );

  final String orderId;
  final int amountInCents;

  /// [PaymentMethod] name.
  final String method;
  final int installments;

  Map<String, Object?> toJson() => {
        'orderId': orderId,
        'amountInCents': amountInCents,
        'method': method,
        'installments': installments,
      };

  /// Entity of this model.
  CheckoutRequest toEntity() => CheckoutRequest(
        orderId: orderId,
        amountInCents: amountInCents,
        method: PaymentMethod.values.byName(method),
        installments: installments,
      );

  /// Request for the plugin. Throws an [ArgumentError] for invalid values.
  pos.PaymentRequest toPlugin() => pos.PaymentRequest(
        orderId: orderId,
        amountInCents: amountInCents,
        method: pos.PaymentMethod.values.byName(method),
        installments: installments,
      );
}
