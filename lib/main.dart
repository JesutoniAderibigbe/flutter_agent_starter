import 'package:agent_test/core/storage/preferences_service.dart';
import 'package:agent_test/core/theme/app_theme.dart';
import 'package:agent_test/features/sample/presentation/pages/sample_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferencesService = await PreferencesService.init();
  debugPrint('PreferencesService ready: ${preferencesService.runtimeType}');
  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'agent_test',
      debugShowCheckedModeBanner: false,      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const SamplePage(),
    );
  }
}
