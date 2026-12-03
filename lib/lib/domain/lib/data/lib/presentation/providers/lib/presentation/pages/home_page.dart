import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatter.dart';
import '../../domain/saving_goal.dart';
import '../providers/goal_provider.dart';
import 'goal_form_page.dart';
import 'goal_detail_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nabung Mingguan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: Consumer<GoalProvider>(
        builder: (context, provider, child) {
          final goals = provider.goals;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SummaryCard(provider: provider),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Target Tabungan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('${goals.length} target'),
                ],
              ),
              const SizedBox(height: 12),
              if (goals.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Belum ada target tabungan.\nYuk, mulai menabung!',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                ...goals.map(
                  (goal) => _GoalTile(goal: goal),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const GoalFormPage(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Target Baru'),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final GoalProvider provider;

  const _SummaryCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.green.shade700,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Total Tabungan Aktif',
              style: TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              formatRupiah(provider.totalSavedActive),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: provider.overallProgress,
              backgroundColor: Colors.white24,
              color: Colors.white,
            ),
            const SizedBox(height: 8),
            Text(
              '${(provider.overallProgress * 100).toStringAsFixed(1)}% tercapai',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  final SavingGoal goal;

  const _GoalTile({required this.goal});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(
          goal.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Text(formatRupiah(goal.totalSaved) +
                ' / ' +
                formatRupiah(goal.targetAmount)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: goal.progress),
            const SizedBox(height: 6),
            Text('${(goal.progress * 100).toStringAsFixed(1)}%'),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GoalDetailPage(goalId: goal.id),
            ),
          );
        },
      ),
    );
  }
}
