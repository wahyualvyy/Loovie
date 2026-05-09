import 'package:loovie_app/core/models/user_location.dart';
import 'package:loovie_app/core/network/api_client.dart';

class LocationRepository {
  final ApiClient _apiClient;

  LocationRepository(this._apiClient);

  /// Get all shared locations (for map view)
  Future<List<UserLocation>> getSharedLocations() async {
    final response = await _apiClient.dio.get('/locations/shared');
    final data = response.data['data'] as List?;
    return (data ?? []).map((item) => UserLocation.fromJson(item)).toList();
  }

  /// Get user's own location
  Future<UserLocation> getUserLocation(int userId) async {
    final response = await _apiClient.dio.get('/locations/$userId');
    return UserLocation.fromJson(response.data['data'] ?? response.data);
  }

  /// Update user's location
  Future<UserLocation> updateLocation({
    required double latitude,
    required double longitude,
    String? address,
  }) async {
    final response = await _apiClient.dio.post(
      '/locations/update',
      data: {
        'latitude': latitude,
        'longitude': longitude,
        if (address != null) 'address': address,
      },
    );
    return UserLocation.fromJson(response.data['data'] ?? response.data);
  }

  /// Enable/disable location sharing
  Future<UserLocation> toggleLocationSharing({required bool isSharing}) async {
    final response = await _apiClient.dio.post(
      '/locations/toggle-sharing',
      data: {
        'is_sharing': isSharing,
      },
    );
    return UserLocation.fromJson(response.data['data'] ?? response.data);
  }

  /// Get location history for a user
  Future<List<UserLocation>> getLocationHistory({
    required int userId,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    final response = await _apiClient.dio.get(
      '/locations/$userId/history',
      queryParameters: {
        'from_date': fromDate.toIso8601String(),
        'to_date': toDate.toIso8601String(),
      },
    );
    final data = response.data['data'] as List?;
    return (data ?? []).map((item) => UserLocation.fromJson(item)).toList();
  }
}

