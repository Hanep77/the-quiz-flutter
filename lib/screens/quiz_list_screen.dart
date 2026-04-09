import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/quiz_provider.dart';

class QuizListScreen extends StatefulWidget {
  const QuizListScreen({super.key});
  @override
  State<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<QuizProvider>().fetchQuizzes());
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Quiz'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (mounted) Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/quiz/create'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Buat Quiz'),
      ),
      body: Consumer<QuizProvider>(
        builder: (context, quizProv, _) {
          if (quizProv.status == QuizStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (quizProv.status == QuizStatus.error) {
            return Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 8),
                Text(quizProv.errorMessage ?? 'Terjadi kesalahan'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => quizProv.fetchQuizzes(),
                  child: const Text('Coba Lagi'),
                ),
              ]),
            );
          }
          if (quizProv.quizzes.isEmpty) {
            return const Center(child: Text('Belum ada quiz. Buat yang pertama!'));
          }
          return RefreshIndicator(
            onRefresh: () => quizProv.fetchQuizzes(),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
              itemCount: quizProv.quizzes.length,
              itemBuilder: (context, i) {
                final quiz = quizProv.quizzes[i];
                final isOwner = currentUser != null && quiz.createdBy == currentUser.id;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(
                      backgroundColor: isOwner ? Colors.deepPurple : Colors.grey,
                      child: Text('${i + 1}',
                          style: const TextStyle(color: Colors.white)),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(quiz.title,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        // Badge "Milik Saya" jika quiz kepunyaan user
                        if (isOwner)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.deepPurple.shade200),
                            ),
                            child: Text('Milik saya',
                                style: TextStyle(
                                    fontSize: 11, color: Colors.deepPurple.shade700)),
                          ),
                      ],
                    ),
                    subtitle: quiz.description != null
                        ? Text(quiz.description!)
                        : null,
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () =>
                        Navigator.pushNamed(context, '/quiz', arguments: quiz.id),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
