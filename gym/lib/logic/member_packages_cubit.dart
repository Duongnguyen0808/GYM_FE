import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/member_self_repository.dart';
import '../data/models/subscription_response.dart';

class MemberPackagesState extends Equatable {
  final bool loading;
  final List<SubscriptionResponse> packages;
  final String? error;
  const MemberPackagesState({this.loading = false, this.packages = const [], this.error});
  MemberPackagesState copyWith({bool? loading, List<SubscriptionResponse>? packages, String? error}) =>
      MemberPackagesState(loading: loading ?? this.loading, packages: packages ?? this.packages, error: error);
  @override
  List<Object?> get props => [loading, packages, error];
}

class MemberPackagesCubit extends Cubit<MemberPackagesState> {
  final MemberSelfRepository repo;
  MemberPackagesCubit(this.repo) : super(const MemberPackagesState());
  Future<void> load() async {
    if (isClosed) return;
    emit(state.copyWith(loading: true, error: null));
    try {
      final list = await repo.getMyPackages();
      if (isClosed) return;
      emit(MemberPackagesState(loading: false, packages: list));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}