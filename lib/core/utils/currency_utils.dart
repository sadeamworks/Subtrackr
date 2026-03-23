import 'package:intl/intl.dart';

class CurrencyUtils {
  // Cache symbols to avoid repeated lookups
  static final Map<String, String> _symbolCache = {};
  static final Map<String, int> _decimalCache = {};

  static String formatCurrency(double amount, String currencyCode) {
    final symbol = _getCurrencySymbol(currencyCode);
    final decimals = _getDecimalDigits(currencyCode);
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: decimals,
    );
    return formatter.format(amount);
  }

  static int _getDecimalDigits(String currencyCode) {
    if (_decimalCache.containsKey(currencyCode)) {
      return _decimalCache[currencyCode]!;
    }
    // Zero-decimal currencies
    const zeroDecimal = {
      'JPY', 'KRW', 'VND', 'IDR', 'CLP', 'ISK', 'HUF',
      'XOF', 'XAF', 'UGX', 'RWF',
    };
    // Three-decimal currencies
    const threeDecimal = {'BHD', 'KWD', 'OMR', 'JOD'};

    int digits;
    if (zeroDecimal.contains(currencyCode)) {
      digits = 0;
    } else if (threeDecimal.contains(currencyCode)) {
      digits = 3;
    } else {
      digits = 2;
    }
    _decimalCache[currencyCode] = digits;
    return digits;
  }

  static String _getCurrencySymbol(String currencyCode) {
    if (_symbolCache.containsKey(currencyCode)) {
      return _symbolCache[currencyCode]!;
    }

    // Well-known symbols for common currencies
    const knownSymbols = <String, String>{
      'USD': '\$',
      'EUR': '€',
      'GBP': '£',
      'JPY': '¥',
      'CNY': '¥',
      'KRW': '₩',
      'INR': '₹',
      'RUB': '₽',
      'TRY': '₺',
      'THB': '฿',
      'PLN': 'zł',
      'ILS': '₪',
      'NGN': '₦',
      'PHP': '₱',
      'PKR': '₨',
      'LKR': '₨',
      'NPR': '₨',
      'IDR': 'Rp',
      'MYR': 'RM',
      'VND': '₫',
      'UAH': '₴',
      'BRL': 'R\$',
      'ZAR': 'R',
      'CHF': 'CHF',
      'SEK': 'kr',
      'NOK': 'kr',
      'DKK': 'kr',
      'ISK': 'kr',
      'CZK': 'Kč',
      'HUF': 'Ft',
      'RON': 'lei',
      'BGN': 'лв',
      'HRK': 'kn',
      'CAD': 'C\$',
      'AUD': 'A\$',
      'NZD': 'NZ\$',
      'HKD': 'HK\$',
      'SGD': 'S\$',
      'TWD': 'NT\$',
      'MXN': 'MX\$',
      'ARS': 'AR\$',
      'CLP': 'CL\$',
      'COP': 'CO\$',
      'PEN': 'S/',
      'UYU': '\$U',
      'JMD': 'J\$',
      'TTD': 'TT\$',
      'AED': 'د.إ',
      'SAR': '﷼',
      'QAR': 'QR',
      'KWD': 'KD',
      'BHD': 'BD',
      'OMR': 'OMR',
      'JOD': 'JD',
      'EGP': 'E£',
      'MAD': 'MAD',
      'TND': 'DT',
      'KES': 'KSh',
      'GHS': 'GH₵',
      'XOF': 'CFA',
      'XAF': 'FCFA',
      'BDT': '৳',
    };

    final symbol = knownSymbols[currencyCode] ?? currencyCode;
    _symbolCache[currencyCode] = symbol;
    return symbol;
  }

  /// Returns the currency name for display in pickers
  static String getCurrencyName(String currencyCode) {
    const names = <String, String>{
      'USD': 'US Dollar',
      'EUR': 'Euro',
      'GBP': 'British Pound',
      'JPY': 'Japanese Yen',
      'CHF': 'Swiss Franc',
      'CAD': 'Canadian Dollar',
      'MXN': 'Mexican Peso',
      'AUD': 'Australian Dollar',
      'NZD': 'New Zealand Dollar',
      'SEK': 'Swedish Krona',
      'NOK': 'Norwegian Krone',
      'DKK': 'Danish Krone',
      'PLN': 'Polish Złoty',
      'CZK': 'Czech Koruna',
      'HUF': 'Hungarian Forint',
      'RON': 'Romanian Leu',
      'BGN': 'Bulgarian Lev',
      'HRK': 'Croatian Kuna',
      'ISK': 'Icelandic Króna',
      'RUB': 'Russian Ruble',
      'UAH': 'Ukrainian Hryvnia',
      'TRY': 'Turkish Lira',
      'CNY': 'Chinese Yuan',
      'HKD': 'Hong Kong Dollar',
      'TWD': 'Taiwan Dollar',
      'KRW': 'South Korean Won',
      'SGD': 'Singapore Dollar',
      'MYR': 'Malaysian Ringgit',
      'THB': 'Thai Baht',
      'IDR': 'Indonesian Rupiah',
      'PHP': 'Philippine Peso',
      'VND': 'Vietnamese Dong',
      'INR': 'Indian Rupee',
      'PKR': 'Pakistani Rupee',
      'BDT': 'Bangladeshi Taka',
      'LKR': 'Sri Lankan Rupee',
      'NPR': 'Nepalese Rupee',
      'AED': 'UAE Dirham',
      'SAR': 'Saudi Riyal',
      'QAR': 'Qatari Riyal',
      'KWD': 'Kuwaiti Dinar',
      'BHD': 'Bahraini Dinar',
      'OMR': 'Omani Rial',
      'JOD': 'Jordanian Dinar',
      'ILS': 'Israeli Shekel',
      'EGP': 'Egyptian Pound',
      'ZAR': 'South African Rand',
      'NGN': 'Nigerian Naira',
      'KES': 'Kenyan Shilling',
      'GHS': 'Ghanaian Cedi',
      'MAD': 'Moroccan Dirham',
      'TND': 'Tunisian Dinar',
      'XOF': 'West African CFA',
      'XAF': 'Central African CFA',
      'BRL': 'Brazilian Real',
      'ARS': 'Argentine Peso',
      'CLP': 'Chilean Peso',
      'COP': 'Colombian Peso',
      'PEN': 'Peruvian Sol',
      'UYU': 'Uruguayan Peso',
      'JMD': 'Jamaican Dollar',
      'TTD': 'Trinidad Dollar',
    };
    return names[currencyCode] ?? currencyCode;
  }

  static double convertCurrency(
    double amount,
    String fromCurrency,
    String toCurrency,
  ) {
    if (fromCurrency == toCurrency) return amount;
    return amount; // Placeholder — integrate conversion API in future
  }
}
