import 'package:equatable/equatable.dart';

/// Payment type enum
enum PaymentType {
  subscription,
}

/// Payment request entity
class PaymentRequest extends Equatable {
  final double amount;
  final PaymentType type;

  const PaymentRequest({
    required this.amount,
    this.type = PaymentType.subscription,
  });

  String get typeString {
    switch (type) {
      case PaymentType.subscription:
        return 'SUBSCRIPTION';
    }
  }

  @override
  List<Object?> get props => [amount, type];
}

/// Payment response entity
class PaymentEntity extends Equatable {
  final String externalOrderId;
  final String redirectUrl;

  const PaymentEntity({
    required this.externalOrderId,
    required this.redirectUrl,
  });

  @override
  List<Object?> get props => [externalOrderId, redirectUrl];
}

/// Subscription plan entity
class SubscriptionPlanEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final double price;
  final String currency;
  final int durationDays;
  final List<String> features;
  final bool isPopular;

  const SubscriptionPlanEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.durationDays,
    required this.features,
    this.isPopular = false,
  });

  /// Formatted price
  String get formattedPrice => '$currency${price.toStringAsFixed(2)}';

  /// Duration in months (approximate)
  int get durationMonths => (durationDays / 30).round();

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        price,
        currency,
        durationDays,
        features,
        isPopular,
      ];
}
