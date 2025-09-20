import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MapsService {
  static const String _apiKey = 'AIzaSyC78eKMUnw5RgBbZdOxKS2L4lgnDFW0uOY';
  static const String _placesBaseUrl = 'https://maps.googleapis.com/maps/api/place';

  /// Get current location with permission handling
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied, we cannot request permissions.');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// Search for extracurricular opportunities near a location
  Future<List<Map<String, dynamic>>> searchECOpportunitiesNearby({
    required double latitude,
    required double longitude,
    int radius = 10000, // 10km radius
    List<String> types = const [
      'school',
      'university',
      'library',
      'gym',
      'park',
      'community_center',
      'museum',
      'art_gallery',
    ],
  }) async {
    try {
      final List<Map<String, dynamic>> allResults = [];

      // Search for different types of places
      for (String type in types) {
        final url = Uri.parse(
          '$_placesBaseUrl/nearbysearch/json?location=$latitude,$longitude&radius=$radius&type=$type&key=$_apiKey'
        );

        final response = await http.get(url);
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final List<dynamic> results = data['results'] ?? [];

          for (var place in results) {
            final ecOpportunity = _mapPlaceToECOpportunity(place, type);
            if (ecOpportunity != null) {
              allResults.add(ecOpportunity);
            }
          }
        }
      }

      // Sort by rating and limit results
      allResults.sort((a, b) => (b['rating'] ?? 0.0).compareTo(a['rating'] ?? 0.0));
      return allResults.take(20).toList();
    } catch (e) {
      // Return mock data for development
      return _getMockECOpportunities(latitude, longitude);
    }
  }

  /// Search for specific places using text query
  Future<List<Map<String, dynamic>>> searchPlaces({
    required String query,
    required double latitude,
    required double longitude,
    int radius = 15000,
  }) async {
    try {
      final url = Uri.parse(
        '$_placesBaseUrl/textsearch/json?query=$query&location=$latitude,$longitude&radius=$radius&key=$_apiKey'
      );

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> results = data['results'] ?? [];

        return results.take(10).map((place) {
          return {
            'name': place['name'] ?? 'Unknown Place',
            'address': place['formatted_address'] ?? 'No address',
            'rating': place['rating']?.toDouble() ?? 0.0,
            'types': List<String>.from(place['types'] ?? []),
            'location': {
              'lat': place['geometry']['location']['lat'],
              'lng': place['geometry']['location']['lng'],
            },
            'place_id': place['place_id'],
            'photo_reference': place['photos']?.isNotEmpty == true 
                ? place['photos'][0]['photo_reference'] 
                : null,
          };
        }).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Map a Google Places result to an EC opportunity
  Map<String, dynamic>? _mapPlaceToECOpportunity(Map<String, dynamic> place, String searchType) {
    final name = place['name'] as String?;
    if (name == null || name.isEmpty) return null;

    // Determine EC category based on place type and name
    String category = _determineECCategory(place['types'] ?? [], name, searchType);
    String description = _generateECDescription(category, name, place);

    return {
      'id': place['place_id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      'name': name,
      'category': category,
      'description': description,
      'location': {
        'name': place['vicinity'] ?? place['formatted_address'] ?? 'Unknown location',
        'lat': place['geometry']['location']['lat'],
        'lng': place['geometry']['location']['lng'],
      },
      'rating': place['rating']?.toDouble() ?? 0.0,
      'user_ratings_total': place['user_ratings_total'] ?? 0,
      'photo_reference': place['photos']?.isNotEmpty == true 
          ? place['photos'][0]['photo_reference'] 
          : null,
      'opening_hours': place['opening_hours']?['open_now'],
      'price_level': place['price_level'],
      'types': List<String>.from(place['types'] ?? []),
    };
  }

  /// Determine EC category from place data
  String _determineECCategory(List<dynamic> types, String name, String searchType) {
    final typeSet = types.map((t) => t.toString().toLowerCase()).toSet();
    final nameLower = name.toLowerCase();

    if (typeSet.contains('school') || typeSet.contains('university') || typeSet.contains('secondary_school')) {
      return 'Academic Programs';
    } else if (typeSet.contains('gym') || typeSet.contains('stadium') || nameLower.contains('sport') || nameLower.contains('fitness')) {
      return 'Sports & Fitness';
    } else if (typeSet.contains('library') || nameLower.contains('library')) {
      return 'Academic Support';
    } else if (typeSet.contains('museum') || typeSet.contains('art_gallery') || nameLower.contains('art') || nameLower.contains('museum')) {
      return 'Arts & Culture';
    } else if (typeSet.contains('park') || nameLower.contains('park') || nameLower.contains('garden')) {
      return 'Community Service';
    } else if (typeSet.contains('community_center') || nameLower.contains('community') || nameLower.contains('volunteer')) {
      return 'Community Service';
    } else {
      return 'Other Opportunities';
    }
  }

  /// Generate description for EC opportunity
  String _generateECDescription(String category, String name, Map<String, dynamic> place) {
    final rating = place['rating']?.toDouble() ?? 0.0;
    final ratingText = rating > 0 ? ' (${rating.toStringAsFixed(1)}★)' : '';

    switch (category) {
      case 'Academic Programs':
        return 'Academic programs and educational opportunities at $name$ratingText. Perfect for skill development and academic enhancement.';
      case 'Sports & Fitness':
        return 'Sports and fitness activities at $name$ratingText. Great for physical development and team building skills.';
      case 'Academic Support':
        return 'Study and research opportunities at $name$ratingText. Ideal for academic support and learning enhancement.';
      case 'Arts & Culture':
        return 'Arts and cultural programs at $name$ratingText. Excellent for creative expression and cultural awareness.';
      case 'Community Service':
        return 'Community service and volunteer opportunities at $name$ratingText. Perfect for building leadership and civic engagement.';
      default:
        return 'Educational and developmental opportunities at $name$ratingText.';
    }
  }

  /// Get photo URL from photo reference
  String? getPhotoUrl(String? photoReference, {int maxWidth = 400}) {
    if (photoReference == null) return null;
    return '$_placesBaseUrl/photo?maxwidth=$maxWidth&photo_reference=$photoReference&key=$_apiKey';
  }

  /// Mock EC opportunities for development/testing
  List<Map<String, dynamic>> _getMockECOpportunities(double latitude, double longitude) {
    return [
      {
        'id': 'mock_1',
        'name': 'Central Community Library',
        'category': 'Academic Support',
        'description': 'Study groups, tutoring, and research resources. Perfect for academic enhancement.',
        'location': {
          'name': 'Downtown Area',
          'lat': latitude + 0.01,
          'lng': longitude + 0.01,
        },
        'rating': 4.5,
        'user_ratings_total': 124,
        'photo_reference': null,
        'opening_hours': true,
        'price_level': null,
        'types': ['library', 'establishment'],
      },
      {
        'id': 'mock_2',
        'name': 'Youth Sports Complex',
        'category': 'Sports & Fitness',
        'description': 'Basketball, tennis, and fitness programs. Great for physical development and teamwork.',
        'location': {
          'name': 'Sports District',
          'lat': latitude - 0.008,
          'lng': longitude + 0.015,
        },
        'rating': 4.2,
        'user_ratings_total': 89,
        'photo_reference': null,
        'opening_hours': true,
        'price_level': 2,
        'types': ['gym', 'establishment'],
      },
      {
        'id': 'mock_3',
        'name': 'Art Center & Gallery',
        'category': 'Arts & Culture',
        'description': 'Art classes, exhibitions, and creative workshops. Excellent for artistic development.',
        'location': {
          'name': 'Arts District',
          'lat': latitude + 0.012,
          'lng': longitude - 0.007,
        },
        'rating': 4.7,
        'user_ratings_total': 56,
        'photo_reference': null,
        'opening_hours': false,
        'price_level': 1,
        'types': ['art_gallery', 'establishment'],
      },
      {
        'id': 'mock_4',
        'name': 'Volunteer Community Center',
        'category': 'Community Service',
        'description': 'Community service opportunities and volunteer programs. Perfect for leadership development.',
        'location': {
          'name': 'Community District',
          'lat': latitude - 0.005,
          'lng': longitude - 0.012,
        },
        'rating': 4.3,
        'user_ratings_total': 78,
        'photo_reference': null,
        'opening_hours': true,
        'price_level': null,
        'types': ['community_center', 'establishment'],
      },
    ];
  }
}
