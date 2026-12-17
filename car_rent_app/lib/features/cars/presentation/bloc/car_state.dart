
import 'package:equatable/equatable.dart';

import '../../domain/entities/car.dart';

class CarState extends Equatable {
  final List<Car> allCars;
  final List<Car> filteredCars;
  final String searchQuery;
  final String transmissionFilter;
  final bool? availabilityFilter;
  final String sortOption;
  

  const CarState({
    this.allCars = const [],
    this.filteredCars = const [],
    this.searchQuery = '',
    this.transmissionFilter = 'All',
    this.availabilityFilter,
    this.sortOption = 'price_low',
  });

  @override
  List<Object?> get props => [
        allCars,
        filteredCars,
        searchQuery,
        transmissionFilter,
        availabilityFilter,
        sortOption,
      ];
}

class CarInitial extends CarState {
  const CarInitial();
}

class CarLoading extends CarState {
  const CarLoading();
}

class CarLoaded extends CarState {
  const CarLoaded({
    required super.allCars,
    required super.filteredCars,
    super.searchQuery,
    super.transmissionFilter,
    super.availabilityFilter,
    super.sortOption,
  });
}

class CarFailure extends CarState {
  final String message;

  const CarFailure(this.message);

  @override
  List<Object?> get props => [message];
}
