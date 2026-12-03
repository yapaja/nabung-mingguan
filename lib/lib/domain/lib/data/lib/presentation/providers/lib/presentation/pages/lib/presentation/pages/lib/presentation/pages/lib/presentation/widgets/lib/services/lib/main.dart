import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/constants.dart';
import 'data/goal_repository.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/providers/goal_provider.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID');

  await Hive.initFlutter();
  await Hive.openBox<String>(goalsBoxName);

  await NotificationService.init();

  final repository = GoalRepository();

  // Memulihkan pengingat yang tersimpan.
  for (final goal in repository.getAll()) {
    final reminder = goal.reminder;

    if (reminder != null) {
      await NotificationService.schedule(
        goal.id,
        goal.name,
        reminder,
      );
    }
  }

  final provider = GoalProvider(repository);

  runApp(
    ChangeNotifierProvider.value(
      value: provider,
      child: const NabungApp(),
    ),
  );
}

class NabungApp extends StatelessWidget {
  const NabungApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Nabung Mingguan',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
        ),
      ),
      locale: const Locale('id', 'ID'),
      supportedLocales: const [
        Locale('id', 'ID'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const HomePage(),
    );
  }
}
