import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/quiz.dart';
import '../providers/quiz_provider.dart';

class QuizSubmitScreen extends StatefulWidget {
  const QuizSubmitScreen({super.key});
  @override
  State<QuizSubmitScreen> createState() => _QuizSubmitScreenState();
}

class _QuizSubmitScreenState extends State<QuizSubmitScreen> {
  // question_id -> option_id (int, bukan String)
  final Map<int, int> _answers = {};

  @override
  Widget build(BuildContext context) {
    final quiz = ModalRoute.of(context)?.settings.arguments as Quiz?;
    if (quiz == null) return const Scaffold(body: Center(child: Text('Quiz tidak ditemukan')));

    return Scaffold(
      appBar: AppBar(
        title: Text(quiz.title),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Consumer<QuizProvider>(
        builder: (context, quizProv, _) {
          if (quizProv.status == QuizStatus.loading) {
            return const Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Mengirim jawaban...'),
              ],
            ));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: quiz.questions.length,
                  itemBuilder: (context, i) {
                    final q = quiz.questions[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${i + 1}. ${q.text}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            const SizedBox(height: 10),
                            // Iterasi options dengan id sebagai value
                            ...q.options.map((opt) => RadioListTile<int>(
                              title: Text(opt.text),
                              value: opt.id,           // kirim option.id
                              groupValue: _answers[q.id],
                              activeColor: Colors.deepPurple,
                              contentPadding: EdgeInsets.zero,
                              onChanged: (val) => setState(() => _answers[q.id] = val!),
                            )),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _answers.length == quiz.questions.length
                        ? () => _submit(quiz)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text('Kirim Jawaban (${_answers.length}/${quiz.questions.length})'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _submit(Quiz quiz) async {
    final quizProv = context.read<QuizProvider>();
    final ok = await quizProv.submitQuiz(quiz.id, _answers);
    if (ok && mounted) {
      final result = quizProv.submitResult!;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('Quiz Selesai! 🎉'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${result['score']} / ${result['total']}',
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.deepPurple),
              ),
              const SizedBox(height: 8),
              Text(
                _getScoreMessage(result['score'], result['total']),
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);  // tutup dialog
                Navigator.pop(context);  // kembali ke detail
                Navigator.pop(context);  // kembali ke list
              },
              child: const Text('Kembali ke Daftar'),
            ),
          ],
        ),
      );
    }
  }

  String _getScoreMessage(int score, int total) {
    final pct = score / total;
    if (pct == 1.0) return 'Sempurna! Semua benar 🌟';
    if (pct >= 0.8) return 'Bagus sekali!';
    if (pct >= 0.6) return 'Cukup baik, terus berlatih!';
    return 'Jangan menyerah, coba lagi!';
  }
}
