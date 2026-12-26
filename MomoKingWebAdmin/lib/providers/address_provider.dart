import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddressModel {
  final String id;
  final String label;
  final String addressLine1;
  final String addressLine2;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.label,
    required this.addressLine1,
    required this.addressLine2,
    this.isDefault = false,
  });

  AddressModel copyWith({
    String? label,
    String? addressLine1,
    String? addressLine2,
    bool? isDefault,
  }) {
    return AddressModel(
      id: id,
      label: label ?? this.label,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

class AddressState {
  final List<AddressModel> addresses;
  final String selectedAddressId;

  const AddressState({
    required this.addresses,
    required this.selectedAddressId,
  });

  AddressModel? get selectedAddress {
    for (final addr in addresses) {
      if (addr.id == selectedAddressId) return addr;
    }
    return addresses.isNotEmpty ? addresses.first : null;
  }

  AddressState copyWith({
    List<AddressModel>? addresses,
    String? selectedAddressId,
  }) {
    return AddressState(
      addresses: addresses ?? this.addresses,
      selectedAddressId: selectedAddressId ?? this.selectedAddressId,
    );
  }
}

class AddressNotifier extends Notifier<AddressState> {
  @override
  AddressState build() {
    return const AddressState(
      selectedAddressId: '1',
      addresses: [
        AddressModel(
          id: '1',
          label: 'Home',
          addressLine1: '1001 Veterans Blvd',
          addressLine2: 'Redwood City, CA 94063',
          isDefault: true,
        ),
      ],
    );
  }

  void selectAddress(String id) {
    state = state.copyWith(selectedAddressId: id);
  }

  void addAddress({
    required String label,
    required String addressLine1,
    required String addressLine2,
    bool isDefault = false,
  }) {
    final newId = DateTime.now().millisecondsSinceEpoch.toString();
    final updatedList = [
      for (final addr in state.addresses)
        isDefault ? addr.copyWith(isDefault: false) : addr,
      AddressModel(
        id: newId,
        label: label.trim(),
        addressLine1: addressLine1.trim(),
        addressLine2: addressLine2.trim(),
        isDefault: isDefault,
      ),
    ];
    state = state.copyWith(addresses: updatedList, selectedAddressId: newId);
  }

  void updateAddress({
    required String id,
    required String label,
    required String addressLine1,
    required String addressLine2,
    bool isDefault = false,
  }) {
    final updatedList = [
      for (final addr in state.addresses)
        if (addr.id == id)
          addr.copyWith(
            label: label.trim(),
            addressLine1: addressLine1.trim(),
            addressLine2: addressLine2.trim(),
            isDefault: isDefault,
          )
        else
          isDefault ? addr.copyWith(isDefault: false) : addr,
    ];
    state = state.copyWith(addresses: updatedList);
  }
}

final addressProvider = NotifierProvider<AddressNotifier, AddressState>(
  AddressNotifier.new,
);
