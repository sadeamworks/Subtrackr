import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

final currencyProvider =
    NotifierProvider<CurrencyNotifier, String>(CurrencyNotifier.new);

class CurrencyNotifier extends Notifier<String> {
  @override
  String build() {
    _loadFromPrefs();
    return 'USD';
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(AppConstants.selectedCurrencyKey);
    if (stored != null && AppConstants.supportedCurrencies.contains(stored)) {
      state = stored;
    }
  }

  Future<void> setCurrency(String currency) async {
    state = currency;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.selectedCurrencyKey, currency);
  }
}
