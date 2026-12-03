enum SavingMode { flat, challenge }

class ReminderSetting {
  final int weekday;
  final int hour;
  final int minute;

  const ReminderSetting({
    required this.weekday,
    required this.hour,
    required this.minute,
  });

  Map<String, dynamic> toMap() => {
        'weekday': weekday,
        'hour': hour,
        'minute': minute,
      };

  factory ReminderSetting.fromMap(Map<String, dynamic> map) {
    return ReminderSetting(
      weekday: map['weekday'] as int,
      hour: map['hour'] as int,
      minute: map['minute'] as int,
    );
  }
}

class SavingGoal {
  final String id;
  final String name;
  final int targetAmount;
  final int durationWeeks;
  final SavingMode mode;
  final DateTime createdAt;
  final Map<int, DateTime> paidWeeks;
  final ReminderSetting? reminder;

  SavingGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.durationWeeks,
    required this.mode,
    required this.createdAt,
    Map<int, DateTime>? paidWeeks,
    this.reminder,
  }) : paidWeeks = paidWeeks ?? {};

  List<int> get weekAmounts {
    if (durationWeeks <= 0) return [];

    final amounts = <int>[];
    int total = 0;

    for (int week = 1; week <= durationWeeks; week++) {
      int amount;

      if (week == durationWeeks) {
        amount = targetAmount - total;
      } else if (mode == SavingMode.flat) {
        amount = (targetAmount ~/ durationWeeks ~/ 100) * 100;
      } else {
        final divisor =
            durationWeeks * (durationWeeks + 1) ~/ 2;
        amount = (targetAmount * week ~/ divisor);
      }

      amounts.add(amount);
      total += amount;
    }

    return amounts;
  }

  int amountForWeek(int week) {
    if (week < 1 || week > durationWeeks) {
      throw RangeError('Minggu tidak valid');
    }
    return weekAmounts[week - 1];
  }

  int get totalSaved {
    int total = 0;

    for (final entry in paidWeeks.entries) {
      if (entry.key >= 1 && entry.key <= durationWeeks) {
        total += amountForWeek(entry.key);
      }
    }

    return total;
  }

  double get progress {
    if (targetAmount <= 0) return 0;
    return (totalSaved / targetAmount).clamp(0.0, 1.0);
  }

  bool get isCompleted =>
      durationWeeks > 0 &&
      List.generate(durationWeeks, (i) => i + 1)
          .every(paidWeeks.containsKey);

  SavingGoal copyWith({
    String? name,
    int? targetAmount,
    int? durationWeeks,
    SavingMode? mode,
    Map<int, DateTime>? paidWeeks,
    ReminderSetting? reminder,
    bool clearReminder = false,
  }) {
    return SavingGoal(
      id: id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      durationWeeks: durationWeeks ?? this.durationWeeks,
      mode: mode ?? this.mode,
      createdAt: createdAt,
      paidWeeks: paidWeeks ?? this.paidWeeks,
      reminder: clearReminder ? null : reminder ?? this.reminder,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'targetAmount': targetAmount,
        'durationWeeks': durationWeeks,
        'mode': mode.name,
        'createdAt': createdAt.toIso8601String(),
        'paidWeeks': paidWeeks.map(
          (key, value) => MapEntry(
            key.toString(),
            value.toIso8601String(),
          ),
        ),
        'reminder': reminder?.toMap(),
      };

  factory SavingGoal.fromMap(Map<String, dynamic> map) {
    final rawPaid = map['paidWeeks'] as Map? ?? {};

    return SavingGoal(
      id: map['id'] as String,
      name: map['name'] as String,
      targetAmount: map['targetAmount'] as int,
      durationWeeks: map['durationWeeks'] as int,
      mode: SavingMode.values.firstWhere(
        (e) => e.name == map['mode'],
        orElse: () => SavingMode.flat,
      ),
      createdAt: DateTime.parse(map['createdAt'] as String),
      paidWeeks: rawPaid.map(
        (key, value) => MapEntry(
          int.parse(key.toString()),
          DateTime.parse(value.toString()),
        ),
      ).cast<int, DateTime>(),
      reminder: map['reminder'] == null
          ? null
          : ReminderSetting.fromMap(
              Map<String, dynamic>.from(map['reminder']),
            ),
    );
  }
}
