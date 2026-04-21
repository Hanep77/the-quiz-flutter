import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/quiz.dart';
import '../providers/quiz_provider.dart';
import '../theme/neo_theme.dart';

class QuizSubmitScreen extends StatefulWidget {
  const QuizSubmitScreen({super.key});
  @override
  State<QuizSubmitScreen> createState() => _QuizSubmitScreenState();
}

class _QuizSubmitScreenState extends State<QuizSubmitScreen> {
  final Map<int, int> _answers = {};

  @override
  Widget build(BuildContext context) {
    final quiz = ModalRoute.of(context)?.settings.arguments as Quiz?;
    if (quiz == null) {
      return Scaffold(
        backgroundColor: NeoColors.background,
        appBar: neoAppBar('QUIZ'),
        body: const Center(child: Text('Quiz tidak ditemukan')),
      );
    }

    return Scaffold(
      backgroundColor: NeoColors.background,
      appBar: neoAppBar(quiz.title.toUpperCase()),
      body: Consumer<QuizProvider>(
        builder: (context, quizProv, _) {
          // Loading state
          if (quizProv.status == QuizStatus.loading) {
            return Center(
              child: NeoBox(
                color: NeoColors.secondary,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                        strokeWidth: 3, color: NeoColors.black),
                    SizedBox(height: 16),
                    Text('MENGIRIM JAWABAN...',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              // Progress bar
              _buildProgressBar(quiz),

              // Daftar soal
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  itemCount: quiz.questions.length,
                  itemBuilder: (context, i) =>
                      _buildQuestionCard(quiz.questions[i], i),
                ),
              ),

              // Tombol submit
              _buildSubmitBar(context, quiz, quizProv),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProgressBar(Quiz quiz) {
    final answered = _answers.length;
    final total    = quiz.questions.length;
    final progress = total == 0 ? 0.0 : answered / total;

    return Container(
      color: NeoColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('PROGRESS',
                  style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 1)),
              Text('$answered / $total dijawab',
                  style: const TextStyle(
                      fontSize: 12, color: NeoColors.textMuted)),
            ],
          ),
          const SizedBox(height: 6),
          // Neo-style progress bar
          Container(
            height: 14,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: NeoColors.black, width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: NeoColors.surface,
                valueColor: AlwaysStoppedAnimation<Color>(
                  progress == 1.0 ? NeoColors.success : NeoColors.primary,
                ),
                minHeight: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(Question q, int index) {
    final isAnswered = _answers.containsKey(q.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: NeoBox(
        color: isAnswered
            ? const Color(0xFFEDE7FF)
            : NeoColors.surface,
        shadowOffset: isAnswered ? 5 : 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nomor soal
            Row(children: [
              NeoBox(
                color: isAnswered ? NeoColors.primary : NeoColors.secondary,
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                shadowOffset: 2,
                borderRadius: 4,
                child: Text('SOAL ${index + 1}',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isAnswered
                            ? Colors.white
                            : NeoColors.black)),
              ),
              if (isAnswered) ...[
                const SizedBox(width: 8),
                const Icon(Icons.check_circle,
                    color: NeoColors.success, size: 18),
              ],
            ]),
            const SizedBox(height: 10),

            // Teks pertanyaan
            Text(q.text,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 12),

            // Pilihan jawaban
            ...q.options.map((opt) => _buildOptionTile(q.id, opt)),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile(int questionId, Option opt) {
    final isSelected = _answers[questionId] == opt.id;

    return GestureDetector(
      onTap: () => setState(() => _answers[questionId] = opt.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? NeoColors.primary : NeoColors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: NeoColors.black,
            width: isSelected ? 2.5 : 1.5,
          ),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                      color: NeoColors.black,
                      offset: Offset(3, 3),
                      blurRadius: 0)
                ]
              : [],
        ),
        child: Row(children: [
          // Custom radio
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? Colors.white : NeoColors.surface,
              border: Border.all(color: NeoColors.black, width: 2),
            ),
            child: isSelected
                ? Container(
                    margin: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: NeoColors.primary),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(opt.text,
                style: TextStyle(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected
                        ? Colors.white
                        : NeoColors.textDark)),
          ),
        ]),
      ),
    );
  }

  Widget _buildSubmitBar(
      BuildContext context, Quiz quiz, QuizProvider quizProv) {
    final allAnswered = _answers.length == quiz.questions.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: NeoColors.surface,
        border: Border(top: BorderSide(color: NeoColors.black, width: 2.5)),
      ),
      child: NeoButton(
        label: allAnswered
            ? 'KIRIM JAWABAN ✓'
            : 'JAWAB SEMUA SOAL (${_answers.length}/${quiz.questions.length})',
        color: allAnswered ? NeoColors.success : Colors.grey.shade300,
        textColor: allAnswered ? NeoColors.black : NeoColors.textMuted,
        onPressed: allAnswered ? () => _submit(context, quiz, quizProv) : null,
      ),
    );
  }

  Future<void> _submit(
      BuildContext context, Quiz quiz, QuizProvider quizProv) async {
    final ok = await quizProv.submitQuiz(quiz.id, _answers);
    if (ok && mounted) _showResultDialog(context, quizProv);
  }

  void _showResultDialog(BuildContext context, QuizProvider quizProv) {
    final result = quizProv.submitResult!;
    final score  = result['score'] as int;
    final total  = result['total'] as int;
    final pct    = score / total;

    // Warna dan emoji berdasarkan skor
    final Color boxColor;
    final String emoji;
    if (pct == 1.0)      { boxColor = NeoColors.success;  emoji = '🏆'; }
    else if (pct >= 0.8) { boxColor = NeoColors.success;  emoji = '🎉'; }
    else if (pct >= 0.6) { boxColor = NeoColors.secondary; emoji = '👍'; }
    else                 { boxColor = NeoColors.accent;    emoji = '💪'; }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: NeoColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: NeoColors.black, width: 2.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Score box
              NeoBox(
                color: boxColor,
                child: Column(children: [
                  Text(emoji, style: const TextStyle(fontSize: 52)),
                  const SizedBox(height: 8),
                  Text('$score / $total',
                      style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w900)),
                  Text(_getScoreLabel(pct),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                ]),
              ),
              const SizedBox(height: 16),

              // Score bar
              Container(
                height: 18,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: NeoColors.black, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: pct,
                    backgroundColor: NeoColors.surface,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(boxColor),
                    minHeight: 14,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text('${(pct * 100).toStringAsFixed(0)}% benar',
                  style: const TextStyle(color: NeoColors.textMuted)),
              const SizedBox(height: 20),

              NeoButton(
                label: 'KEMBALI KE DAFTAR',
                icon: Icons.home_rounded,
                color: NeoColors.primary,
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getScoreLabel(double pct) {
    if (pct == 1.0)      return 'SEMPURNA!';
    if (pct >= 0.8)      return 'BAGUS SEKALI!';
    if (pct >= 0.6)      return 'CUKUP BAIK!';
    return 'TERUS BERLATIH!';
  }
}
