import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/catalog_repository.dart';
import '../data/models/package_response.dart';

class CatalogState extends Equatable {
  final bool loading;
  final List<PackageResponse> packages;
  final String? error;
  const CatalogState({this.loading = false, this.packages = const [], this.error});
  CatalogState copyWith({bool? loading, List<PackageResponse>? packages, String? error}) =>
      CatalogState(loading: loading ?? this.loading, packages: packages ?? this.packages, error: error);
  @override
  List<Object?> get props => [loading, packages, error];
}

class CatalogCubit extends Cubit<CatalogState> {
  final CatalogRepository repo;
  CatalogCubit(this.repo) : super(const CatalogState());
  Future<void> load() async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final list = await repo.getActivePackages();
      emit(CatalogState(loading: false, packages: list));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}