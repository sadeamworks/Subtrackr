import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/subscription.dart';
import '../models/subscription_model.dart';

abstract class SubscriptionRemoteDataSource {
  Future<List<Subscription>> getSubscriptions();
  Future<Subscription> getSubscriptionById(String id);
  Future<Subscription> addSubscription(Subscription subscription);
  Future<Subscription> updateSubscription(Subscription subscription);
  Future<void> deleteSubscription(String id);
}

class SubscriptionRemoteDataSourceImpl implements SubscriptionRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  SubscriptionRemoteDataSourceImpl({
    required this.firestore,
    required this.auth,
  });

  String get _userId => auth.currentUser?.uid ?? '';

  CollectionReference get _subscriptionsCollection =>
      firestore.collection('users').doc(_userId).collection('subscriptions');

  @override
  Future<List<Subscription>> getSubscriptions() async {
    final snapshot = await _subscriptionsCollection.get();
    return snapshot.docs
        .map((doc) => SubscriptionModel.fromFirestore(doc))
        .toList();
  }

  @override
  Future<Subscription> getSubscriptionById(String id) async {
    final doc = await _subscriptionsCollection.doc(id).get();
    if (!doc.exists) {
      throw Exception('Subscription not found');
    }
    return SubscriptionModel.fromFirestore(doc);
  }

  @override
  Future<Subscription> addSubscription(Subscription subscription) async {
    final model = SubscriptionModel.fromEntity(subscription);
    await _subscriptionsCollection
        .doc(subscription.id)
        .set(model.toFirestore());
    return subscription;
  }

  @override
  Future<Subscription> updateSubscription(Subscription subscription) async {
    final model = SubscriptionModel.fromEntity(subscription);
    await _subscriptionsCollection
        .doc(subscription.id)
        .update(model.toFirestore());
    return subscription;
  }

  @override
  Future<void> deleteSubscription(String id) async {
    await _subscriptionsCollection.doc(id).delete();
  }
}
