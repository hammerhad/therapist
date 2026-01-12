import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/payment_repository_impl.dart';
import '../../domain/entities/payment_entity.dart';
import '../../domain/repositories/payment_repository.dart';

/// Payment state class
class PaymentState {
  final bool isLoading;
  final PaymentEntity? payment;
  final String? error;

  const PaymentState({
    this.isLoading = false,
    this.payment,
    this.error,
  });

  PaymentState copyWith({
    bool? isLoading,
    PaymentEntity? payment,
    String? error,
  }) {
    return PaymentState(
      isLoading: isLoading ?? this.isLoading,
      payment: payment ?? this.payment,
      error: error,
    );
  }
}

/// Payment state notifier
class PaymentNotifier extends StateNotifier<PaymentState> {
  final PaymentRepository _repository;

  PaymentNotifier({required PaymentRepository repository})
      : _repository = repository,
        super(const PaymentState());

  /// Start payment process
  Future<PaymentEntity?> startPayment(double amount) async {
    state = state.copyWith(isLoading: true, error: null);

    final request = PaymentRequest(
      amount: amount,
      type: PaymentType.subscription,
    );

    final result = await _repository.startPayment(request);

    return result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
        return null;
      },
      (payment) {
        state = state.copyWith(
          isLoading: false,
          payment: payment,
          error: null,
        );
        return payment;
      },
    );
  }

  /// Clear state
  void clear() {
    state = const PaymentState();
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Payment provider
final paymentProvider =
    StateNotifierProvider<PaymentNotifier, PaymentState>((ref) {
  return PaymentNotifier(
    repository: ref.watch(paymentRepositoryProvider),
  );
});

/// Available subscription plans (hardcoded for now, can be fetched from API)
final subscriptionPlansProvider = Provider<List<SubscriptionPlanEntity>>((ref) {
  return const [
    SubscriptionPlanEntity(
      id: 'monthly',
      name: 'Monthly',
      description: 'Perfect for trying out',
      price: 9.99,
      currency: '\$',
      durationDays: 30,
      features: [
        'Unlimited messages',
        'Access to all therapists',
        'Chat history',
        'Priority support',
      ],
    ),
    SubscriptionPlanEntity(
      id: 'quarterly',
      name: 'Quarterly',
      description: 'Most popular choice',
      price: 24.99,
      currency: '\$',
      durationDays: 90,
      features: [
        'Unlimited messages',
        'Access to all therapists',
        'Chat history',
        'Priority support',
        'Save 17%',
      ],
      isPopular: true,
    ),
    SubscriptionPlanEntity(
      id: 'yearly',
      name: 'Yearly',
      description: 'Best value',
      price: 79.99,
      currency: '\$',
      durationDays: 365,
      features: [
        'Unlimited messages',
        'Access to all therapists',
        'Chat history',
        'Priority support',
        'Save 33%',
        'Exclusive features',
      ],
    ),
  ];
});
