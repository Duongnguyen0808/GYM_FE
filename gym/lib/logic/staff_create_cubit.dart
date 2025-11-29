import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/staff_admin_repository.dart';

class StaffCreateState extends Equatable {
  final bool loading;
  final String? message;
  final String? error;
  const StaffCreateState({this.loading = false, this.message, this.error});
  StaffCreateState copyWith({bool? loading, String? message, String? error}) =>
      StaffCreateState(loading: loading ?? this.loading, message: message, error: error);
  @override
  List<Object?> get props => [loading, message, error];
}

class StaffCreateCubit extends Cubit<StaffCreateState> {
  final StaffAdminRepository repo;
  StaffCreateCubit(this.repo) : super(const StaffCreateState());

  Future<void> create({
    required String fullName,
    required String phoneNumber,
    String? email,
    required String password,
    required String role,
  }) async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final msg = await repo.createStaffOrPt(
        fullName: fullName,
        phoneNumber: phoneNumber,
        email: email,
        password: password,
        role: role,
      );
      emit(StaffCreateState(loading: false, message: msg));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}