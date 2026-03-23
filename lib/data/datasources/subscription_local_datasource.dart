import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/subscription.dart';
import '../models/subscription_model.dart';

abstract class SubscriptionLocalDataSource {
  Future<List<Subscription>> getSubscriptions();
  Future<Subscription?> getSubscriptionById(String id);
  Future<void> addSubscription(Subscription subscription);
  Future<void> updateSubscription(Subscription subscription);
  Future<void> deleteSubscription(String id);
  Future<void> clearAll();
}

class SubscriptionLocalDataSourceImpl implements SubscriptionLocalDataSource {
  final Box<String> box;

  SubscriptionLocalDataSourceImpl({required this.box});

  @override
  Future<List<Subscription>> getSubscriptions() async {
    final subscriptionsJson = box.values.toList();
    final results = <Subscription>[];
    for (final jsonStr in subscriptionsJson) {
      try {
        results.add(SubscriptionModel.fromJson(jsonDecode(jsonStr)));
      } catch (e) {
        debugPrint('Failed to deserialize subscription: $e');
        // Skip corrupted entries rather than crashing the whole app
      }
    }
    return results;
  }

  @override
  Future<Subscription?> getSubscriptionById(String id) async {
    final json = box.get(id);
    if (json == null) return null;
    try {
      return SubscriptionModel.fromJson(jsonDecode(json));
    } catch (e) {
      debugPrint('Failed to deserialize subscription $id: $e');
      return null;
    }
  }

  @override
  Future<void> addSubscription(Subscription subscription) async {
    final model = SubscriptionModel.fromEntity(subscription);
    await box.put(subscription.id, jsonEncode(model.toJson()));
  }

  @override
  Future<void> updateSubscription(Subscription subscription) async {
    final model = SubscriptionModel.fromEntity(subscription);
    await box.put(subscription.id, jsonEncode(model.toJson()));
  }

  @override
  Future<void> deleteSubscription(String id) async {
    await box.delete(id);
  }

  @override
  Future<void> clearAll() async {
    await box.clear();
  }
}
