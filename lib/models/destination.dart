import 'package:cloud_firestore/cloud_firestore.dart';

class Destination {
  final String id;

  // Basic listing fields
  final String name;
  final String country;
  final String imageUrl;
  final double rating;
  final String level;
  final String description;
  final List<String> tags;

  // Detail page fields
  final String costLevel;
  final String currency;
  final String localCuisine;
  final String culturalInsights;
  final double safetyRating;
  final String weather;

  const Destination({
    required this.id,
    required this.name,
    required this.country,
    required this.imageUrl,
    required this.rating,
    required this.description,
    this.level = '',
    this.tags = const [],
    this.costLevel = '',
    this.currency = '',
    this.localCuisine = '',
    this.culturalInsights = '',
    this.safetyRating = 0,
    this.weather = '',
  });

  /// ---------------------------
  /// Firestore → Destination
  /// ---------------------------
  factory Destination.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    return Destination(
      id: id,
      name: data['name'] ?? '',
      country: data['country'] ?? '',
      imageUrl: data['image_url'] ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      level: data['level'] ?? '',
      description: data['description'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
      costLevel: data['cost_level'] ?? '',
      currency: data['currency'] ?? '',
      localCuisine: data['local_cuisine'] ?? '',
      culturalInsights: data['cultural_insights'] ?? '',
      safetyRating: (data['safety_rating'] as num?)?.toDouble() ?? 0,
      weather: data['weather'] ?? '',
    );
  }

  /// ---------------------------
  /// Destination → Firestore
  /// ---------------------------
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'country': country,
      'image_url': imageUrl,
      'rating': rating,
      'level': level,
      'description': description,
      'tags': tags,
      'cost_level': costLevel,
      'currency': currency,
      'local_cuisine': localCuisine,
      'cultural_insights': culturalInsights,
      'safety_rating': safetyRating,
      'weather': weather,
      'updated_at': Timestamp.now(),
    };
  }
}
