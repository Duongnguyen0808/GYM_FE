import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/profile_repository.dart';
import '../data/models/user_response.dart';

class ProfileState extends Equatable {
  final bool loading;
  final UserResponse? user;
  final String? error;
  const ProfileState({this.loading = false, this.user, this.error});
  ProfileState copyWith({bool? loading, UserResponse? user, String? error}) =>
      ProfileState(loading: loading ?? this.loading, user: user ?? this.user, error: error);
  @override
  List<Object?> get props => [loading, user, error];
}

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository repo;
  ProfileCubit(this.repo) : super(const ProfileState());
  Future<void> loadProfile() async {
    if (isClosed) return;
    emit(state.copyWith(loading: true, error: null));
    try {
      final u = await repo.getMyProfile();
      if (isClosed) return;
      emit(ProfileState(loading: false, user: u));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}