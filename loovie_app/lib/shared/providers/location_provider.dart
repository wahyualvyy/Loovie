import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loovie_app/core/models/user_location.dart';
import 'package:loovie_app/core/repositories/location_repository.dart';
import 'package:loovie_app/shared/providers/auth_provider.dart';

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return LocationRepository(apiClient);
});

final sharedLocationsProvider = FutureProvider<List<UserLocation>>((ref) async {
  final repo = ref.watch(locationRepositoryProvider);
  return repo.getSharedLocations();
});

final userLocationProvider =
    FutureProvider.family<UserLocation, int>((ref, userId) async {
  final repo = ref.watch(locationRepositoryProvider);
  return repo.getUserLocation(userId);
});

final locationStateProvider =
    StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  final repo = ref.watch(locationRepositoryProvider);
  return LocationNotifier(repo);
});

class LocationState {
  final bool isLoading;
  final String? error;
  final bool isSharing;
  final UserLocation? currentLocation;

  LocationState({
    this.isLoading = false,
    this.error,
    this.isSharing = false,
    this.currentLocation,
  });

  LocationState copyWith({
    bool? isLoading,
    String? error,
    bool? isSharing,
    UserLocation? currentLocation,
  }) {
    return LocationState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isSharing: isSharing ?? this.isSharing,
      currentLocation: currentLocation ?? this.currentLocation,
    );
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  final LocationRepository _repo;

  LocationNotifier(this._repo) : super(LocationState());

  Future<void> updateLocation({
    required double latitude,
    required double longitude,
    String? address,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final location = await _repo.updateLocation(
        latitude: latitude,
        longitude: longitude,
        address: address,
      );
      state = state.copyWith(isLoading: false, currentLocation: location);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> toggleLocationSharing({required bool isSharing}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final location = await _repo.toggleLocationSharing(isSharing: isSharing);
      state = state.copyWith(
        isLoading: false,
        currentLocation: location,
        isSharing: isSharing,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

