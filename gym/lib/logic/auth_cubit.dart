import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/auth_repository.dart';

class AuthState extends Equatable {
  final bool loading;
  final String? token;
  final String? error;
  const AuthState({this.loading = false, this.token, this.error});
  AuthState copyWith({bool? loading, String? token, String? error}) =>
      AuthState(loading: loading ?? this.loading, token: token ?? this.token, error: error);
  @override
  List<Object?> get props => [loading, token, error];
}

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repo;
  AuthCubit(this.repo) : super(const AuthState());

  Future<void> signIn(String phone, String password) async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final res = await repo.signIn(phoneNumber: phone, password: password);
      emit(state.copyWith(loading: false, token: res.token));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> logout() async {
    await repo.clearToken();
    emit(const AuthState());
  }
}