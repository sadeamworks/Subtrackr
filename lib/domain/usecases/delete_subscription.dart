import '../repositories/subscription_repository.dart';

class DeleteSubscription {
  final SubscriptionRepository repository;

  DeleteSubscription(this.repository);

  Future<void> call(String id) async {
    return await repository.deleteSubscription(id);
  }
}
