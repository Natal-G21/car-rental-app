import 'package:car_rent_app/features/cars/domain/entities/car.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_cars.dart';
// import '../../domain/entities/car.dart';
import 'car_event.dart';
import 'car_state.dart';

class CarBloc extends Bloc<CarEvent, CarState> {
  final GetCars getCars;

  CarBloc({required this.getCars}) : super(const CarInitial()) {
    on<CarsRequested>(_onCarsRequested);
    on<CarSearchChanged>(_onSearchChanged);
    on<CarTransmissionChanged>(_onTransmissionChanged);
    on<CarAvailabilityChanged>(_onAvailabilityChanged);
    on<CarSortChanged>(_onSortChanged);
  }

  Future<void> _onCarsRequested(
    CarsRequested event,
    Emitter<CarState> emit,
  ) async {
    emit(const CarLoading());

    try {
      final cars = await getCars();

      emit(CarLoaded(allCars: cars, filteredCars: cars));
    } catch (_) {
      emit(const CarFailure('Unable to load cars. Please try again.'));
    }
  }

  void _onSearchChanged(CarSearchChanged event, Emitter<CarState> emit) {
    _applyFilters(emit, searchQuery: event.query);
  }

  void _onTransmissionChanged(
    CarTransmissionChanged event,
    Emitter<CarState> emit,
  ) {
    _applyFilters(emit, transmissionFilter: event.transmission);
  }

  void _onAvailabilityChanged(
    CarAvailabilityChanged event,
    Emitter<CarState> emit,
  ) {
    _applyFilters(
      emit,
      availabilityFilter: event.isAvailable,
      updateAvailability: true,
    );
  }

  void _applyFilters(
    Emitter<CarState> emit, {
    String? searchQuery,
    String? transmissionFilter,
    bool? availabilityFilter,
    bool updateAvailability = false,
    String? sortOption,
  }) {
    if (state is! CarLoaded) return;

    final currentState = state as CarLoaded;

    final query = searchQuery ?? currentState.searchQuery;
    final transmission = transmissionFilter ?? currentState.transmissionFilter;

    final availability = updateAvailability
        ? availabilityFilter
        : currentState.availabilityFilter;
    final currentSortOption = sortOption ?? currentState.sortOption;

    final filteredCars = currentState.allCars.where((car) {
      final matchesSearch =
          car.name.toLowerCase().contains(query.toLowerCase()) ||
          car.brand.toLowerCase().contains(query.toLowerCase());

      final matchesTransmission =
          transmission == 'All' ||
          car.transmission.toLowerCase() == transmission.toLowerCase();

      final matchesAvailability =
          availability == null || car.isAvailable == availability;

      return matchesSearch && matchesTransmission && matchesAvailability;
    }).toList();

    final sortedCars = List<Car>.from(filteredCars);

    switch (currentSortOption) {
      case 'price_low':
        sortedCars.sort((a, b) => a.pricePerDay.compareTo(b.pricePerDay));
        break;

      case 'price_high':
        sortedCars.sort((a, b) => b.pricePerDay.compareTo(a.pricePerDay));
        break;

      case 'year_new':
        sortedCars.sort((a, b) => b.year.compareTo(a.year));
        break;

      case 'year_old':
        sortedCars.sort((a, b) => a.year.compareTo(b.year));
        break;
    }

    emit(
      CarLoaded(
        allCars: currentState.allCars,
        filteredCars: sortedCars,
        searchQuery: query,
        transmissionFilter: transmission,
        availabilityFilter: availability,
        sortOption: currentSortOption,
      ),
    );
  }

  void _onSortChanged(CarSortChanged event, Emitter<CarState> emit) {
    _applyFilters(emit, sortOption: event.sortOption);
  }
}
