import '../../domain/entities/subscription.dart';
import '../../domain/entities/category.dart';

class DealSuggestion {
  final String serviceName;
  final String description;
  final double? savings;
  final String? link;
  final String category;

  const DealSuggestion({
    required this.serviceName,
    required this.description,
    this.savings,
    this.link,
    required this.category,
  });
}

class DealService {
  // Static database of common subscription alternatives
  // In MVP, this is a simple lookup. Post-MVP: AI-powered or web scraping
  static final Map<String, List<DealSuggestion>> _dealDatabase = {
    'Netflix': [
      DealSuggestion(
        serviceName: 'Hulu',
        description: 'Similar content library, often cheaper plans available',
        category: 'streaming',
        link: 'https://www.hulu.com',
      ),
      DealSuggestion(
        serviceName: 'Disney+',
        description: 'Great for families, bundle deals available',
        category: 'streaming',
        link: 'https://www.disneyplus.com',
      ),
    ],
    'Spotify': [
      DealSuggestion(
        serviceName: 'Apple Music',
        description: 'Student discounts and family plans available',
        category: 'music',
        link: 'https://www.apple.com/apple-music',
      ),
      DealSuggestion(
        serviceName: 'YouTube Music',
        description: 'Included with YouTube Premium',
        category: 'music',
        link: 'https://music.youtube.com',
      ),
    ],
    'Adobe Creative Cloud': [
      DealSuggestion(
        serviceName: 'Affinity Suite',
        description: 'One-time purchase alternative',
        category: 'software',
        link: 'https://affinity.serif.com',
      ),
      DealSuggestion(
        serviceName: 'Canva Pro',
        description: 'More affordable for basic design needs',
        category: 'software',
        link: 'https://www.canva.com',
      ),
    ],
  };

  List<DealSuggestion> getSuggestionsForSubscription(Subscription subscription) {
    // Check exact match first
    if (_dealDatabase.containsKey(subscription.serviceName)) {
      return _dealDatabase[subscription.serviceName]!;
    }

    // Check category-based suggestions
    return _getCategorySuggestions(subscription.category);
  }

  List<DealSuggestion> _getCategorySuggestions(SubscriptionCategory category) {
    // Return generic suggestions based on category
    switch (category) {
      case SubscriptionCategory.streaming:
        return [
          DealSuggestion(
            serviceName: 'Bundle Services',
            description: 'Consider bundling multiple streaming services for savings',
            category: 'streaming',
          ),
        ];
      case SubscriptionCategory.productivity:
        return [
          DealSuggestion(
            serviceName: 'Free Alternatives',
            description: 'Check if free alternatives like Google Workspace meet your needs',
            category: 'productivity',
          ),
        ];
      default:
        return [];
    }
  }

  Future<void> trackDealClick(String dealName) async {
    // Track analytics for deal suggestions
    // In MVP: simple logging, Post-MVP: Firebase Analytics
  }
}
