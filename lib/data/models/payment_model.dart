import '../../domain/entities/payment_entity.dart';

/// Payment request model
class PaymentRequestModel {
  final double amount;
  final String type;

  const PaymentRequestModel({
    required this.amount,
    this.type = 'SUBSCRIPTION',
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'type': type,
    };
  }

  factory PaymentRequestModel.fromEntity(PaymentRequest entity) {
    return PaymentRequestModel(
      amount: entity.amount,
      type: entity.typeString,
    );
  }
}

/// Payment response model
class PaymentModel extends PaymentEntity {
  const PaymentModel({
    required super.externalOrderId,
    required super.redirectUrl,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      externalOrderId: json['external_order_id'] as String,
      redirectUrl: json['redirect_url'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'external_order_id': externalOrderId,
      'redirect_url': redirectUrl,
    };
  }
}

/// Subscription plan model
class SubscriptionPlanModel extends SubscriptionPlanEntity {
  const SubscriptionPlanModel({
    required super.id,
    required super.name,
    required super.description,
    required super.price,
    required super.currency,
    required super.durationDays,
    required super.features,
    super.isPopular,
  });

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String? ?? '\$',
      durationDays: json['duration_days'] as int? ?? 30,
      features: (json['features'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      isPopular: json['is_popular'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'currency': currency,
      'duration_days': durationDays,
      'features': features,
      'is_popular': isPopular,
    };
  }
}
