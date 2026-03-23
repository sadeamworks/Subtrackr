import '../entities/subscription.dart';
import '../repositories/subscription_repository.dart';

class AddSubscription {
  final SubscriptionRepository repository;

  AddSubscription(this.repository);

  Future<Subscription> call(Subscription subscription) async {
    return await repository.addSubscription(subscription);
  }
}
