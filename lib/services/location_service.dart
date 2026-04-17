import '../core/constants/api_endpoints.dart';
import '../models/location.dart';
import 'api_client.dart';

/// Location Service - PHP LocationController ile eşleşir
class LocationService {
  final ApiClient _api = ApiClient.instance;

  // ===========================================
  // GET COUNTRIES - GET /locations/countries
  // ===========================================
  
  Future<List<Country>> getCountries() async {
    try {
      final response = await _api.get(ApiEndpoints.locationCountries);

      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((json) => Country.fromJson(json as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      // Error
    }
    return [];
  }

  // ===========================================
  // GET CITIES - GET /locations/countries/{id}/cities
  // ===========================================
  
  Future<List<City>> getCities(int countryId) async {
    try {
      final response = await _api.get(ApiEndpoints.locationCities(countryId));

      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((json) => City.fromJson(json as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      // Error
    }
    return [];
  }

  // ===========================================
  // GET DISTRICTS - GET /locations/cities/{id}/districts
  // ===========================================
  
  Future<List<District>> getDistricts(int cityId) async {
    try {
      final response = await _api.get(ApiEndpoints.locationDistricts(cityId));

      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((json) => District.fromJson(json as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      // Error
    }
    return [];
  }
}
