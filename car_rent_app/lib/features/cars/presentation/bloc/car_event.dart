import 'package:equatable/equatable.dart';

abstract class CarEvent extends Equatable {
  const CarEvent();

  @override
  List<Object?> get props => [];
}

class CarsRequested extends CarEvent {
  const CarsRequested();
}

class CarSearchChanged extends CarEvent {
  final String query;

  const CarSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class CarTransmissionChanged extends CarEvent {
  final String transmission;

  const CarTransmissionChanged(this.transmission);

  @override
  List<Object?> get props => [transmission];
}

class CarAvailabilityChanged extends CarEvent {
  final bool? isAvailable;

  const CarAvailabilityChanged(this.isAvailable);

  @override
  List<Object?> get props => [isAvailable];
}
class CarSortChanged extends CarEvent {
  final String sortOption;

  const CarSortChanged(this.sortOption);

  @override
  List<Object?> get props => [sortOption];
}
