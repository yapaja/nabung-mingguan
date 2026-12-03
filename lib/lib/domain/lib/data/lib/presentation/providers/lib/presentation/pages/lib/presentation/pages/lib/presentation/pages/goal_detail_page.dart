import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatter.dart';
import '../../domain/saving_goal.dart';
import '../providers/goal_provider.dart';
import '../widgets/reminder_card.dart';

class GoalDetailPage extends StatelessWidget {
  final String goalId;

  const GoalDetailPage({
    super.key,
    required this.goalId,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, provider, child) {
        final goal = provider.byId(goalId);

        if (goal == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(
              child: Text('Target tabungan tidak ditemukan'),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(goal.name),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total tabungan'),
                      const SizedBox(height: 8),
                      Text(
                        formatRupiah(goal.totalSaved),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Target: ${formatRupiah(goal.targetAmount)}',
                      ),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: goal.progress,
                        minHeight: 10,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${(goal.progress * 100).toStringAsFixed(1)}% tercapai',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              ReminderCard(goal: goal),

              const SizedBox(height: 20),
              const Text(
                'Daftar Tabungan Mingguan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              ...List.generate(goal.durationWeeks, (index) {
                final week = index + 1;
                final paidDate = goal.paidWeeks[week];
                final isPaid = paidDate != null;

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          isPaid ? Colors.green : Colors.grey.shade200,
                      child: Icon(
                        isPaid ? Icons.check : Icons.savings,
                        color: isPaid ? Colors.white : Colors.black54,
                      ),
                    ),
                    title: Text('Minggu ke-$week'),
                    subtitle: Text(
                      '${formatRupiah(goal.amountForWeek(week))}'
                      '${isPaid ? '\nDibayar: ${formatTanggal(paidDate)}' : ''}',
                    ),
                    trailing: Icon(
                      isPaid ? Icons.check_circle : Icons.add_circle_outline,
                      color: isPaid ? Colors.green : null,
                    ),
                    onTap: () async {
                      if (!isPaid) {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Konfirmasi tabungan'),
                            content: Text(
                              'Tandai setoran minggu ke-$week '
                              'sebesar ${formatRupiah(goal.amountForWeek(week))} '
                              'sudah dibayar?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('Batal'),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: const Text('Sudah Nabung'),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true && context.mounted) {
                          await context
                              .read<GoalProvider>()
                              .markPaid(goalId, week);
                        }
                      } else {
                        final undo = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Setoran sudah dibayar'),
                            content: const Text(
                              'Batalkan tanda setoran minggu ini?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('Tutup'),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: const Text('Batalkan setoran'),
                              ),
                            ],
                          ),
                        );

                        if (undo == true && context.mounted) {
                          await context
                              .read<GoalProvider>()
                              .undoPaid(goalId, week);
                        }
                      }
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
