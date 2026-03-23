enum SubscriptionCategory {
  entertainment,
  streaming,
  productivity,
  fitness,
  health,
  music,
  gaming,
  news,
  software,
  cloud,
  education,
  utility,
  work,
  other,
}

extension SubscriptionCategoryExtension on SubscriptionCategory {
  String get name {
    switch (this) {
      case SubscriptionCategory.entertainment:
        return 'Entertainment';
      case SubscriptionCategory.streaming:
        return 'Streaming';
      case SubscriptionCategory.productivity:
        return 'Productivity';
      case SubscriptionCategory.fitness:
        return 'Fitness';
      case SubscriptionCategory.health:
        return 'Health';
      case SubscriptionCategory.music:
        return 'Music';
      case SubscriptionCategory.gaming:
        return 'Gaming';
      case SubscriptionCategory.news:
        return 'News';
      case SubscriptionCategory.software:
        return 'Software';
      case SubscriptionCategory.cloud:
        return 'Cloud';
      case SubscriptionCategory.education:
        return 'Education';
      case SubscriptionCategory.utility:
        return 'Utility';
      case SubscriptionCategory.work:
        return 'Work';
      case SubscriptionCategory.other:
        return 'Other';
    }
  }
}
