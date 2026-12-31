import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileState {
  final String fullName;
  final String mobileNumber;
  final String email;

  ProfileState({
    this.fullName = 'Askbootstrap',
    this.mobileNumber = '1234567890',
    this.email = 'iamosahan@gmail.com',
  });

  ProfileState copyWith({
    String? fullName,
    String? mobileNumber,
    String? email,
  }) {
    return ProfileState(
      fullName: fullName ?? this.fullName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      email: email ?? this.email,
    );
  }
}

class ProfileNotifier extends Notifier<ProfileState> {
  @override
  ProfileState build() {
    return ProfileState();
  }

  void updateProfile({
    required String fullName,
    required String mobileNumber,
    required String email,
  }) {
    state = state.copyWith(
      fullName: fullName.trim().isNotEmpty ? fullName.trim() : state.fullName,
      mobileNumber: mobileNumber.trim(),
      email: email.trim().isNotEmpty ? email.trim() : state.email,
    );
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, ProfileState>(
  ProfileNotifier.new,
);
