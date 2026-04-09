import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/quiz_provider.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/quiz_list_screen.dart';
import 'screens/quiz_detail_screen.dart';
import 'screens/quiz_submit_screen.dart';
import 'screens/quiz_form_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..checkAuth()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => Consumer<AuthProvider>(
              builder: (_, auth, __) =>
                  auth.isAuthenticated ? const QuizListScreen() : const LoginScreen(),
            ),
        '/register': (_) => const RegisterScreen(),
        '/home': (_) => const QuizListScreen(),
        '/quiz': (_) => const QuizDetailScreen(),
        '/submit': (_) => const QuizSubmitScreen(),
        '/quiz/create': (_) => const QuizFormScreen(),  // ← tambah
        '/quiz/edit': (_) => const QuizFormScreen(),    // ← tambah
      },
    );
  }
}
