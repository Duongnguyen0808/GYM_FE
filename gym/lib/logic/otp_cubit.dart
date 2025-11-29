import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gym/data/auth_repository.dart';

class OtpState extends Equatable {
  final bool loading;
  final bool verified;
  final String? message;
  final String? error;
  const OtpState({
    this.loading = false,
    this.verified = false,
    this.message,
    this.error,
  });

  OtpState copyWith({
    bool? loading,
    bool? verified,
    String? message,
    String? error,
  }) => OtpState(
    loading: loading ?? this.loading,
    verified: verified ?? this.verified,
    message: message ?? this.message,
    error: error,
  );

  @override
  List<Object?> get props => [loading, verified, message, error];
}

class OtpCubit extends Cubit<OtpState> {
  final AuthRepository repo;
  OtpCubit(this.repo) : super(const OtpState());

  Future<void> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    emit(state.copyWith(loading: true, verified: false, error: null));
    try {
      final msg = await repo.verifyOtp(phoneNumber: phoneNumber, otp: otp);
      emit(OtpState(loading: false, verified: true, message: msg));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}
