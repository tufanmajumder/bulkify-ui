import 'package:flutter_riverpod/flutter_riverpod.dart';

class PaymentMethodState {
  final bool isCashExpanded;
  final bool isCashSelected;

  PaymentMethodState({
    this.isCashExpanded = true,
    this.isCashSelected = false,
  });

  PaymentMethodState copyWith({
    bool? isCashExpanded,
    bool? isCashSelected,
  }) {
    return PaymentMethodState(
      isCashExpanded: isCashExpanded ?? this.isCashExpanded,
      isCashSelected: isCashSelected ?? this.isCashSelected,
    );
  }
}

class PaymentMethodNotifier extends Notifier<PaymentMethodState> {
  @override
  PaymentMethodState build() {
    return PaymentMethodState(
      isCashExpanded: true,
      isCashSelected: false,
    );
  }

  void toggleCashExpanded() {
    state = state.copyWith(isCashExpanded: !state.isCashExpanded);
  }

  void toggleCash(bool value) {
    state = state.copyWith(isCashSelected: value);
  }
}

final paymentMethodProvider =
    NotifierProvider<PaymentMethodNotifier, PaymentMethodState>(
      PaymentMethodNotifier.new,
    );
