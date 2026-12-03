import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatter.dart';
import '../../domain/saving_goal.dart';
import '../providers/goal_provider.dart';

class GoalFormPage extends StatefulWidget {
  const GoalFormPage({super.key});

  @override
  State<GoalFormPage> createState() => _GoalFormPageState();
}

class _GoalFormPageState extends State<GoalFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();

  int _weeks = 52;
  SavingMode _mode = SavingMode.flat;

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final target = int.parse(
      _targetController.text.replaceAll('.', ''),
    );

    await context.read<GoalProvider>().addGoal(
      name: _nameController.text.trim(),
      targetAmount: target,
      durationWeeks: _weeks,
      mode: _mode,
    );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Target Tabungan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama target',
                hintText: 'Contoh: Beli HP baru',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Nama target wajib diisi'
                      : null,
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _targetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Target uang (Rupiah)',
                hintText: 'Contoh: 5000000',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final amount = int.tryParse(
                  (value ?? '').replaceAll('.', ''),
                );

                if (amount == null || amount <= 0) {
                  return 'Masukkan nominal yang valid';
                }

                return null;
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Durasi: $_weeks minggu',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Slider(
              value: _weeks.toDouble(),
              min: 1,
              max: 520,
              divisions: 519,
              label: '$_weeks minggu',
              onChanged: (value) {
                setState(() => _weeks = value.round());
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Metode menabung',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            RadioListTile<SavingMode>(
              title: const Text('Nominal tetap'),
              subtitle: const Text(
                'Jumlah tabungan setiap minggu sama',
              ),
              value: SavingMode.flat,
              groupValue: _mode,
              onChanged: (value) {
                setState(() => _mode = value!);
              },
            ),
            RadioListTile<SavingMode>(
              title: const Text('Nominal meningkat'),
              subtitle: const Text(
                'Jumlah tabungan meningkat setiap minggu',
              ),
              value: SavingMode.challenge,
              groupValue: _mode,
              onChanged: (value) {
                setState(() => _mode = value!);
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submit,
              child: const Text('Simpan Target'),
            ),
          ],
        ),
      ),
    );
  }
}
