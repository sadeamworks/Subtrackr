import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PriceChange {
  final String subscriptionId;
  final String serviceName;
  final double oldPrice;
  final double newPrice;
  final DateTime changedAt;

  PriceChange({
    required this.subscriptionId,
    required this.serviceName,
    required this.oldPrice,
    required this.newPrice,
    required this.changedAt,
  });

  double get changeAmount => newPrice - oldPrice;
  double get changePercent => oldPrice > 0 ? ((newPrice - oldPrice) / oldPrice * 100) : 0;
  bool get isIncrease => newPrice > oldPrice;

  Map<String, dynamic> toJson() => {
    'subscriptionId': subscriptionId,
    'serviceName': serviceName,
    'oldPrice': oldPrice,
    'newPrice': newPrice,
    'changedAt': changedAt.toIso8601String(),
  };

  factory PriceChange.fromJson(Map<String, dynamic> json) => PriceChange(
    subscriptionId: json['subscriptionId'] as String,
    serviceName: json['serviceName'] as String,
    oldPrice: (json['oldPrice'] as num).toDouble(),
    newPrice: (json['newPrice'] as num).toDouble(),
    changedAt: DateTime.parse(json['changedAt'] as String),
  );
}

class PriceHistoryService {
  static const _priceHistoryKey = 'price_history';
  static const _lastKnownPricePrefix = 'last_price_';

  Future<void> recordPrice(String subscriptionId, String serviceName, double currentPrice) async {
    final prefs = await SharedPreferences.getInstance();
    final lastPriceKey = '$_lastKnownPricePrefix$subscriptionId';
    final lastPrice = prefs.getDouble(lastPriceKey);

    if (lastPrice != null && lastPrice != currentPrice) {
      // Price changed — record it
      final change = PriceChange(
        subscriptionId: subscriptionId,
        serviceName: serviceName,
        oldPrice: lastPrice,
        newPrice: currentPrice,
        changedAt: DateTime.now(),
      );
      await _addPriceChange(prefs, change);
    }

    await prefs.setDouble(lastPriceKey, currentPrice);
  }

  Future<void> _addPriceChange(SharedPreferences prefs, PriceChange change) async {
    final history = await getPriceHistory();
    history.insert(0, change);

    // Keep last 50 changes max
    final trimmed = history.take(50).toList();
    final encoded = jsonEncode(trimmed.map((c) => c.toJson()).toList());
    await prefs.setString(_priceHistoryKey, encoded);
  }

  Future<List<PriceChange>> getPriceHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_priceHistoryKey);
    if (raw == null) return [];

    final list = jsonDecode(raw) as List;
    return list.map((e) => PriceChange.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<PriceChange>> getRecentChanges({int days = 90}) async {
    final history = await getPriceHistory();
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return history.where((c) => c.changedAt.isAfter(cutoff)).toList();
  }

  Future<void> initializePrice(String subscriptionId, double price) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_lastKnownPricePrefix$subscriptionId';
    if (!prefs.containsKey(key)) {
      await prefs.setDouble(key, price);
    }
  }
}
