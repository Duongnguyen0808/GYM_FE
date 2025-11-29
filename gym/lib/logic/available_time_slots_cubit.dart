import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/catalog_repository.dart';
import '../data/models/available_time_slot.dart';

class AvailableTimeSlotsState extends Equatable {
  final bool loading;
  final List<AvailableTimeSlot> slots;
  final String? error;

  const AvailableTimeSlotsState({
    this.loading = false,
    this.slots = const [],
    this.error,
  });

  AvailableTimeSlotsState copyWith({
    bool? loading,
    List<AvailableTimeSlot>? slots,
    String? error,
  }) {
    return AvailableTimeSlotsState(
      loading: loading ?? this.loading,
      slots: slots ?? this.slots,
      error: error,
    );
  }

  @override
  List<Object?> get props => [loading, slots, error];
}

class AvailableTimeSlotsCubit extends Cubit<AvailableTimeSlotsState> {
  final CatalogRepository repo;

  AvailableTimeSlotsCubit(this.repo) : super(const AvailableTimeSlotsState());

  Future<void> loadAvailableTimeSlots(int packageId) async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final slots = await repo.getAvailableTimeSlots(packageId);
      emit(state.copyWith(loading: false, slots: slots));
    } catch (e) {
      emit(state.copyWith(
        loading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}


