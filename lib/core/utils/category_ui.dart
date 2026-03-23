import 'package:flutter/material.dart';
import '../../domain/entities/category.dart';

class CategoryUI {
  static IconData icon(SubscriptionCategory category) {
    switch (category) {
      case SubscriptionCategory.streaming:
        return Icons.live_tv_rounded;
      case SubscriptionCategory.music:
        return Icons.headphones_rounded;
      case SubscriptionCategory.cloud:
        return Icons.cloud_rounded;
      case SubscriptionCategory.gaming:
        return Icons.sports_esports_rounded;
      case SubscriptionCategory.fitness:
        return Icons.fitness_center_rounded;
      case SubscriptionCategory.productivity:
        return Icons.rocket_launch_rounded;
      case SubscriptionCategory.news:
        return Icons.feed_rounded;
      case SubscriptionCategory.software:
        return Icons.terminal_rounded;
      case SubscriptionCategory.education:
        return Icons.school_rounded;
      case SubscriptionCategory.entertainment:
        return Icons.movie_filter_rounded;
      case SubscriptionCategory.health:
        return Icons.favorite_rounded;
      case SubscriptionCategory.utility:
        return Icons.electrical_services_rounded;
      case SubscriptionCategory.work:
        return Icons.business_center_rounded;
      case SubscriptionCategory.other:
        return Icons.widgets_rounded;
    }
  }

  static Color color(SubscriptionCategory category) {
    switch (category) {
      case SubscriptionCategory.streaming:
        return const Color(0xFFE53935); // red
      case SubscriptionCategory.music:
        return const Color(0xFF1DB954); // spotify green
      case SubscriptionCategory.cloud:
        return const Color(0xFF2196F3); // blue
      case SubscriptionCategory.gaming:
        return const Color(0xFF7C4DFF); // purple
      case SubscriptionCategory.fitness:
        return const Color(0xFFFF6D00); // orange
      case SubscriptionCategory.productivity:
        return const Color(0xFF00BCD4); // cyan
      case SubscriptionCategory.news:
        return const Color(0xFF795548); // brown
      case SubscriptionCategory.software:
        return const Color(0xFF607D8B); // blue grey
      case SubscriptionCategory.education:
        return const Color(0xFF4CAF50); // green
      case SubscriptionCategory.entertainment:
        return const Color(0xFFE91E63); // pink
      case SubscriptionCategory.health:
        return const Color(0xFFFF5252); // light red
      case SubscriptionCategory.utility:
        return const Color(0xFF9E9E9E); // grey
      case SubscriptionCategory.work:
        return const Color(0xFF3F51B5); // indigo
      case SubscriptionCategory.other:
        return const Color(0xFF78909C); // blue grey light
    }
  }
}
