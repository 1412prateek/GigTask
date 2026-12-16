import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gigtask/core/constants/app_constants.dart';
import 'package:gigtask/core/theme/app_theme.dart';
import 'package:gigtask/features/auth/presentation/pages/login_page.dart';
import 'package:gigtask/features/auth/presentation/providers/auth_providers.dart';
import 'package:gigtask/features/tasks/presentation/pages/home_page.dart';
import 'package:gigtask/firebase_options.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Hive.initFlutter();
  final tasksBox = await Hive.openBox<String>(AppConstants.tasksBoxName);

  runApp(
    ProviderScope(
      overrides: [hiveBoxProvider.overrideWithValue(tasksBox)],
      child: const GigTaskApp(),
    ),
  );
}

/// Root application widget configured with Material 3 light and dark themes.
class GigTaskApp extends StatelessWidget {
  const GigTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends ConsumerWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => const LoginPage(),
      data: (user) => user == null ? const LoginPage() : const HomePage(),
    );
  }
}
