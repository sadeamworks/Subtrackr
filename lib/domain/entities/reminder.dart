import 'package:equatable/equatable.dart';

enum ReminderFrequency {
  oneWeek,
  threeDays,
  oneDay,
  custom,
}

class Reminder extends Equatable {
  final ReminderFrequency frequency;
  final DateTime reminderDate;
  final bool isTrialReminder;
  final String subscriptionId;

  const Reminder({
    required this.frequency,
    required this.reminderDate,
    required this.isTrialReminder,
    required this.subscriptionId,
  });

  @override
  List<Object?> get props => [
        frequency,
        reminderDate,
        isTrialReminder,
        subscriptionId,
      ];
}
