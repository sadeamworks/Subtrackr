import 'package:equatable/equatable.dart';

class PaymentMethod extends Equatable {
  final String type; // 'card', 'paypal', 'apple', 'google', etc.
  final String? lastFourDigits;
  final String? displayName;

  const PaymentMethod({
    required this.type,
    this.lastFourDigits,
    this.displayName,
  });

  @override
  List<Object?> get props => [type, lastFourDigits, displayName];

  String get displayString {
    if (displayName != null) return displayName!;
    if (lastFourDigits != null) {
      return '${type.toUpperCase()} •••• $lastFourDigits';
    }
    return type.toUpperCase();
  }
}
