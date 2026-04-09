import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/quiz_provider.dart';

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
      appBar: AppBar(
        title: const Text('Detail Quiz'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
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
                Text(quiz.title,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                if (quiz.description != null) ...[
                  const SizedBox(height: 8),
                  Text(quiz.description!,
                      style: const TextStyle(color: Colors.grey)),
                ],
                const SizedBox(height: 8),
                Text('${quiz.questions.length} soal',
                    style: const TextStyle(color: Colors.deepPurple)),
                const SizedBox(height: 24),

                // Tombol mulai quiz
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Mulai Quiz'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () =>
                        Navigator.pushNamed(context, '/submit', arguments: quiz),
                  ),
                ),

                // Tombol edit & hapus hanya jika pemilik
                if (isOwner) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.edit),
                          label: const Text('Edit Quiz'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.deepPurple,
                            side: const BorderSide(color: Colors.deepPurple),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => Navigator.pushNamed(
                              context, '/quiz/edit',
                              arguments: quiz),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.delete),
                          label: const Text('Hapus'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => _confirmDelete(context, quizProv, quiz.id),
                        ),
                      ),
                    ],
                  ),
                ],

                // Preview soal
                if (quiz.questions.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text('Preview Soal',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  ...quiz.questions.asMap().entries.map((entry) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text('${entry.key + 1}. ${entry.value.text}'),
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
      builder: (_) => AlertDialog(
        title: const Text('Hapus Quiz'),
        content: const Text('Yakin ingin menghapus quiz ini? Tindakan ini tidak bisa dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final ok = await quizProv.deleteQuiz(quizId);
              if (ok && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Quiz berhasil dihapus')));
                Navigator.pop(context); // kembali ke list
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
