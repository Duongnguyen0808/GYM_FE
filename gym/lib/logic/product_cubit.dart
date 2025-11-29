import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/product_repository.dart';
import '../data/models/product_response.dart';

class ProductState extends Equatable {
  final List<ProductResponse> products;
  final bool loading;
  final String? error;

  const ProductState({
    this.products = const [],
    this.loading = false,
    this.error,
  });

  ProductState copyWith({
    List<ProductResponse>? products,
    bool? loading,
    String? error,
  }) {
    return ProductState(
      products: products ?? this.products,
      loading: loading ?? this.loading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [products, loading, error];
}

class ProductCubit extends Cubit<ProductState> {
  final ProductRepository _repository;

  ProductCubit(this._repository) : super(const ProductState());

  Future<void> load() async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final products = await _repository.getActiveProducts();
      emit(state.copyWith(products: products, loading: false));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}

