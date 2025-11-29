import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/profile_actions_repository.dart';

class ChangePasswordState extends Equatable {
  final bool loading;
  final String? message;
  final String? error;
  const ChangePasswordState({this.loading = false, this.message, this.error});
  ChangePasswordState copyWith({bool? loading, String? message, String? error}) =>
      ChangePasswordState(loading: loading ?? this.loading, message: message ?? this.message, error: error);
  @override
  List<Object?> get props => [loading, message, error];
}

class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  final ProfileActionsRepository repo;
  ChangePasswordCubit(this.repo) : super(const ChangePasswordState());
  Future<void> submit({required String currentPassword, required String newPassword, required String confirmationPassword}) async {
    emit(state.copyWith(loading: true, error: null, message: null));
    try {
      final msg = await repo.changePassword(currentPassword: currentPassword, newPassword: newPassword, confirmationPassword: confirmationPassword);
      emit(ChangePasswordState(loading: false, message: msg));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}