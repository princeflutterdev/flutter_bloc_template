import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/home_repository.dart';
import '../../domain/item_model.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._homeRepository) : super(const HomeState()) {
    on<HomeItemsRequested>(_onItemsRequested);
    on<HomeItemsRefreshed>(_onItemsRefreshed);
    on<HomeItemToggled>(_onItemToggled);
  }

  final HomeRepository _homeRepository;

  Future<void> _onItemsRequested(
    HomeItemsRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(status: HomeStatus.loading, clearError: true));
    await _loadItems(emit);
  }

  Future<void> _onItemsRefreshed(
    HomeItemsRefreshed event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(clearError: true));
    await _loadItems(emit);
  }

  Future<void> _loadItems(Emitter<HomeState> emit) async {
    try {
      final items = await _homeRepository.fetchItems();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HomeStatus.loaded,
          items: items,
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: 'Failed to load items. Please try again.',
        ),
      );
    }
  }

  Future<void> _onItemToggled(
    HomeItemToggled event,
    Emitter<HomeState> emit,
  ) async {
    final previousItems = state.items;
    bool? newCompleted;
    final updatedItems = previousItems
        .map(
          (ItemModel item) {
            if (item.id == event.id) {
              newCompleted = !item.isCompleted;
              return item.copyWith(isCompleted: newCompleted);
            }
            return item;
          },
        )
        .toList(growable: false);

    if (newCompleted == null) {
      return;
    }

    emit(
      state.copyWith(
        status: HomeStatus.loaded,
        items: updatedItems,
        clearError: true,
      ),
    );

    try {
      await _homeRepository.toggleItem(
        event.id,
        isCompleted: newCompleted!,
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HomeStatus.loaded,
          items: previousItems,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: HomeStatus.loaded,
          items: previousItems,
          errorMessage: 'Could not update item. Please try again.',
        ),
      );
    }
  }
}
