import '../entities/subscription.dart';
import '../repositories/subscription_repository.dart';

class UpdateSubscription {
  final SubscriptionRepository repository;

  UpdateSubscription(this.repository);

  Future<Subscription> call(Subscription subscription) async {
    return await repository.updateSubscription(subscription);
  }
}
