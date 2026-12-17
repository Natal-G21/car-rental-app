import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../bloc/car_bloc.dart';
import '../bloc/car_event.dart';
import '../bloc/car_state.dart';
import 'package:go_router/go_router.dart';
import '../widgets/car_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => sl<AuthBloc>()),
        BlocProvider<CarBloc>(
          create: (_) => sl<CarBloc>()..add(const CarsRequested()),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Available Cars'),

          actions: [
            Builder(
              builder: (pageContext) {
                return IconButton(
                  onPressed: () {
                    pageContext.read<AuthBloc>().add(const LogoutRequested());
                  },
                  icon: const Icon(Icons.logout),
                  tooltip: 'Logout',
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<CarBloc, CarState>(
          builder: (context, state) {
            if (state is CarLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is CarFailure) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        context.read<CarBloc>().add(const CarsRequested());
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              );
            }

            if (state is CarLoaded) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search by car name or brand...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (value) {
                        context.read<CarBloc>().add(CarSearchChanged(value));
                      },
                    ),
                  ),

                  // Transmission filter
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: DropdownButtonFormField<String>(
                      initialValue: state.transmissionFilter,
                      decoration: const InputDecoration(
                        labelText: 'Transmission',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'All', child: Text('All')),
                        DropdownMenuItem(
                          value: 'Automatic',
                          child: Text('Automatic'),
                        ),
                        DropdownMenuItem(
                          value: 'Manual',
                          child: Text('Manual'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          context.read<CarBloc>().add(
                            CarTransmissionChanged(value),
                          );
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Availability filter
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: DropdownButtonFormField<String>(
                      initialValue: state.availabilityFilter == null
                          ? 'All'
                          : state.availabilityFilter!
                          ? 'Available'
                          : 'Unavailable',
                      decoration: const InputDecoration(
                        labelText: 'Availability',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'All', child: Text('All cars')),
                        DropdownMenuItem(
                          value: 'Available',
                          child: Text('Available only'),
                        ),
                        DropdownMenuItem(
                          value: 'Unavailable',
                          child: Text('Unavailable only'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          context.read<CarBloc>().add(
                            CarAvailabilityChanged(
                              value == 'All' ? null : value == 'Available',
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Sorting dropdown
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: DropdownButtonFormField<String>(
                      initialValue: state.sortOption,
                      decoration: const InputDecoration(
                        labelText: 'Sort cars by',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'price_low',
                          child: Text('Price: Low to High'),
                        ),
                        DropdownMenuItem(
                          value: 'price_high',
                          child: Text('Price: High to Low'),
                        ),
                        DropdownMenuItem(
                          value: 'year_new',
                          child: Text('Newest First'),
                        ),
                        DropdownMenuItem(
                          value: 'year_old',
                          child: Text('Oldest First'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          context.read<CarBloc>().add(CarSortChanged(value));
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  const SizedBox(height: 12),

                  Expanded(
                    child: state.filteredCars.isEmpty
                        ? const Center(child: Text('No matching cars found.'))
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: state.filteredCars.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final car = state.filteredCars[index];

                              return CarCard(
                                car: car,
                                onTap: () {
                                  context.push('/car-details', extra: car);
                                },
                              );
                            },
                          ),
                  ),
                ],
              );
            }

            return const Center(child: Text('Preparing your car list...'));
          },
        ),
      ),
    );
  }
}
