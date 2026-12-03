import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/saving_goal.dart';
import '../../services/notification_service.dart';
import '../providers/goal_provider.dart';

class ReminderCard extends StatelessWidget {
  final SavingGoal goal;

  const ReminderCard({
    super.key,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final reminder = goal.reminder;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pengingat Menabung',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Pengingat mingguan'),
              value: reminder != null,
              onChanged: (enabled) async {
                final provider = context.read<GoalProvider>();

                if (enabled) {
                  final permission =
                      await NotificationService.requestPermission();

                  if (!context.mounted || !permission) return;

                  const setting = ReminderSetting(
                    weekday: DateTime.friday,
                    hour: 19,
                    minute: 0,
                  );

                  await provider.setReminder(goal.id, setting);

                  await NotificationService.schedule(
                    goal.id,
                    goal.name,
                    setting,
                  );
                } else {
                  await provider.setReminder(goal.id, null);
                  await NotificationService.cancel(goal.id);
                }
              },
            ),
            if (reminder != null) ...[
              const Divider(),
              DropdownButtonFormField<int>(
                value: reminder.weekday,
                decoration: const InputDecoration(
                  labelText: 'Hari pengingat',
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Senin')),
                  DropdownMenuItem(value: 2, child: Text('Selasa')),
                  DropdownMenuItem(value: 3, child: Text('Rabu')),
                  DropdownMenuItem(value: 4, child: Text('Kamis')),
                  DropdownMenuItem(value: 5, child: Text('Jumat')),
                  DropdownMenuItem(value: 6, child: Text('Sabtu')),
                  DropdownMenuItem(value: 7, child: Text('Minggu')),
                ],
                onChanged: (value) async {
                  if (value == null) return;

                  final setting = ReminderSetting(
                    weekday: value,
                    hour: reminder.hour,
                    minute: reminder.minute,
                  );

                  await _save(context, setting);
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.access_time),
                label: Text(
                  'Jam ${reminder.hour.toString().padLeft(2, '0')}:'
                  '${reminder.minute.toString().padLeft(2, '0')}',
                ),
                onPressed: () async {
                  final selected = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                      hour: reminder.hour,
                      minute: reminder.minute,
                    ),
                  );

                  if (selected == null || !context.mounted) return;

                  final setting = ReminderSetting(
                    weekday: reminder.weekday,
                    hour: selected.hour,
                    minute: selected.minute,
                  );

                  await _save(context, setting);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _save(
    BuildContext context,
    ReminderSetting setting,
  ) async {
    await context.read<GoalProvider>().setReminder(
          goal.id,
          setting,
        );

    await NotificationService.schedule(
      goal.id,
      goal.name,
      setting,
    );
  }
}
