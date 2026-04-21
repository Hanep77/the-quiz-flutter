import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/quiz_provider.dart';
import '../theme/neo_theme.dart';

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
      backgroundColor: NeoColors.background,
      appBar: neoAppBar('QUIZ APP', actions: [
        IconButton(
          icon: const Icon(Icons.logout, color: NeoColors.black),
          onPressed: () async {
            await context.read<AuthProvider>().logout();
            if (mounted) Navigator.pushReplacementNamed(context, '/');
          },
        ),
      ]),
      floatingActionButton: GestureDetector(
        onTap: () => Navigator.pushNamed(context, '/quiz/create'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: NeoColors.primary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: NeoColors.black, width: 2.5),
            boxShadow: const [
              BoxShadow(color: NeoColors.black, offset: Offset(4, 4), blurRadius: 0)
            ],
          ),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.add, color: Colors.white),
            SizedBox(width: 8),
            Text('BUAT QUIZ',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ]),
        ),
      ),
      body: Consumer<QuizProvider>(
        builder: (context, quizProv, _) {
          if (quizProv.status == QuizStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (quizProv.status == QuizStatus.error) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  NeoBox(
                    color: NeoColors.accent.withOpacity(0.1),
                    child: Column(children: [
                      const Text('😵', style: TextStyle(fontSize: 48)),
                      const SizedBox(height: 8),
                      Text(quizProv.errorMessage ?? 'Terjadi kesalahan',
                          textAlign: TextAlign.center),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  NeoButton(
                    label: 'COBA LAGI',
                    color: NeoColors.accent,
                    onPressed: () => quizProv.fetchQuizzes(),
                  ),
                ]),
              ),
            );
          }
          if (quizProv.quizzes.isEmpty) {
            return Center(
              child: NeoBox(
                color: NeoColors.secondary,
                child: const Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('📭', style: TextStyle(fontSize: 48)),
                  SizedBox(height: 8),
                  Text('Belum ada quiz.\nBuat yang pertama!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ]),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => quizProv.fetchQuizzes(),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: quizProv.quizzes.length,
              itemBuilder: (context, i) {
                final quiz = quizProv.quizzes[i];
                final isOwner =
                    currentUser != null && quiz.createdBy == currentUser.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: NeoBox(
                    color: isOwner ? const Color(0xFFEDE7FF) : NeoColors.surface,
                    onTap: () =>
                        Navigator.pushNamed(context, '/quiz', arguments: quiz.id),
                    child: Row(children: [
                      // Nomor
                      NeoBox(
                        color: isOwner ? NeoColors.primary : NeoColors.secondary,
                        padding: const EdgeInsets.all(12),
                        shadowOffset: 2,
                        child: Text('${i + 1}',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isOwner ? Colors.white : NeoColors.black)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(quiz.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 15)),
                            if (quiz.description != null)
                              Text(quiz.description!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: NeoColors.textMuted, fontSize: 12)),
                          ],
                        ),
                      ),
                      if (isOwner)
                        NeoBox(
                          color: NeoColors.primary,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          shadowOffset: 2,
                          borderRadius: 4,
                          child: const Text('SAYA',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold)),
                        ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 18),
                    ]),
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
