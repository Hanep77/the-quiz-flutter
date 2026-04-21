import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/quiz_provider.dart';
import '../theme/neo_theme.dart';

class QuizDetailScreen extends StatefulWidget {
  const QuizDetailScreen({super.key});
  @override
  State<QuizDetailScreen> createState() => _QuizDetailScreenState();
}

class _QuizDetailScreenState extends State<QuizDetailScreen> {
  int? _quizId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = ModalRoute.of(context)?.settings.arguments as int?;
    if (id != null && id != _quizId) {
      _quizId = id;
      Future.microtask(() => context.read<QuizProvider>().fetchQuiz(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: NeoColors.background,
      appBar: neoAppBar('DETAIL QUIZ'),
      body: Consumer<QuizProvider>(
        builder: (context, quizProv, _) {
          if (quizProv.status == QuizStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (quizProv.status == QuizStatus.error) {
            return Center(child: Text(quizProv.errorMessage ?? 'Error'));
          }
          final quiz = quizProv.selectedQuiz;
          if (quiz == null) return const Center(child: Text('Quiz tidak ditemukan'));

          final isOwner = currentUser != null && quiz.createdBy == currentUser.id;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NeoBox(
                  color: NeoColors.secondary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(quiz.title,
                              style: const TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.w900)),
                        ),
                        if (isOwner)
                          NeoBox(
                            color: NeoColors.primary,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            shadowOffset: 2,
                            child: const Text('MILIK SAYA',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold)),
                          ),
                      ]),
                      if (quiz.description != null) ...[
                        const SizedBox(height: 6),
                        Text(quiz.description!,
                            style: const TextStyle(color: NeoColors.textMuted)),
                      ],
                      const SizedBox(height: 10),
                      NeoBox(
                        color: NeoColors.surface,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        shadowOffset: 2,
                        child: Text('${quiz.questions.length} SOAL',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                NeoButton(
                  label: 'MULAI QUIZ',
                  icon: Icons.play_arrow_rounded,
                  color: NeoColors.success,
                  textColor: NeoColors.black,
                  onPressed: () =>
                      Navigator.pushNamed(context, '/submit', arguments: quiz),
                ),

                if (isOwner) ...[
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: NeoButton(
                        label: 'EDIT',
                        icon: Icons.edit,
                        color: NeoColors.primary,
                        onPressed: () => Navigator.pushNamed(
                            context, '/quiz/edit',
                            arguments: quiz),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: NeoButton(
                        label: 'HAPUS',
                        icon: Icons.delete,
                        color: NeoColors.accent,
                        onPressed: () =>
                            _confirmDelete(context, quizProv, quiz.id),
                      ),
                    ),
                  ]),
                ],

                if (quiz.questions.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text('PREVIEW SOAL',
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          letterSpacing: 1)),
                  const SizedBox(height: 10),
                  ...quiz.questions.asMap().entries.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: NeoBox(
                          color: NeoColors.surface,
                          shadowOffset: 3,
                          child: Text('${e.key + 1}. ${e.value.text}',
                              style: const TextStyle(fontWeight: FontWeight.w500)),
                        ),
                      )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, QuizProvider quizProv, int quizId) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: NeoColors.black, width: 2.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🗑️', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 8),
            const Text('HAPUS QUIZ?',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            const SizedBox(height: 8),
            const Text('Tindakan ini tidak bisa dibatalkan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: NeoColors.textMuted)),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: NeoButton(
                  label: 'BATAL',
                  color: NeoColors.surface,
                  textColor: NeoColors.textDark,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NeoButton(
                  label: 'HAPUS',
                  color: NeoColors.accent,
                  onPressed: () async {
                    Navigator.pop(context);
                    final ok = await quizProv.deleteQuiz(quizId);
                    if (ok && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Quiz berhasil dihapus')));
                      Navigator.pop(context);
                    }
                  },
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
