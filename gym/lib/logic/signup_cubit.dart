import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/auth_repository.dart';
import '../data/models/signup_response.dart';

class SignupState extends Equatable {
  final bool loading;
  final String? message;
  final String? otpForDemo;
  final String? error;
  const SignupState({this.loading = false, this.message, this.otpForDemo, this.error});
  SignupState copyWith({bool? loading, String? message, String? otpForDemo, String? error}) =>
      SignupState(
        loading: loading ?? this.loading,
        message: message ?? this.message,
        otpForDemo: otpForDemo ?? this.otpForDemo,
        error: error,
      );
  @override
  List<Object?> get props => [loading, message, otpForDemo, error];
}

class SignupCubit extends Cubit<SignupState> {
  final AuthRepository repo;
  SignupCubit(this.repo) : super(const SignupState());

  Future<void> signup({
    required String fullName,
    required String phoneNumber,
    required String password,
  }) async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final SignUpResponse res = await repo.signup(
        fullName: fullName,
        phoneNumber: phoneNumber,
        password: password,
      );
      emit(SignupState(loading: false, message: res.message, otpForDemo: res.otpForDemo));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> memberSignup({
    required String fullName,
    required String phoneNumber,
    required String password,
    required String birthDate,
    required String address,
  }) async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final SignUpResponse res = await repo.memberSignup(
        fullName: fullName,
        phoneNumber: phoneNumber,
        password: password,
        birthDate: birthDate,
        address: address,
      );
      emit(SignupState(loading: false, message: res.message, otpForDemo: res.otpForDemo));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}