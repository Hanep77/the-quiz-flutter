import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/quiz.dart';
import '../providers/quiz_provider.dart';

class QuizFormScreen extends StatefulWidget {
  const QuizFormScreen({super.key});
  @override
  State<QuizFormScreen> createState() => _QuizFormScreenState();
}

class _QuizFormScreenState extends State<QuizFormScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  Quiz? _editQuiz; // null = mode create, ada isi = mode edit
  bool _initialized = false;

  // List pertanyaan yang sedang dibuat/diedit
  final List<_QuestionForm> _questions = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is Quiz) {
        _editQuiz = arg;
        _titleCtrl.text = arg.title;
        _descCtrl.text = arg.description ?? '';
        // Isi form dari data quiz yang ada
        for (final q in arg.questions) {
          _questions.add(_QuestionForm(
            textCtrl: TextEditingController(text: q.text),
            options: q.options
                .map((o) => _OptionForm(
                      textCtrl: TextEditingController(text: o.text),
                      isCorrect: o.isCorrect,
                    ))
                .toList(),
          ));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _editQuiz != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Quiz' : 'Buat Quiz Baru'),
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
                Text('Menyimpan quiz...'),
              ],
            ));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info quiz
                const Text('Informasi Quiz',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                TextField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Judul Quiz',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi (opsional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),

                // Daftar pertanyaan
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Pertanyaan (${_questions.length})',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    TextButton.icon(
                      onPressed: _addQuestion,
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                ..._questions.asMap().entries.map((entry) =>
                    _buildQuestionCard(entry.key, entry.value)),

                if (_questions.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Belum ada pertanyaan.\nTambahkan minimal 1 pertanyaan.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey)),
                    ),
                  ),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _questions.isEmpty ? null : () => _save(quizProv),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(isEdit ? 'Simpan Perubahan' : 'Buat Quiz'),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuestionCard(int qIndex, _QuestionForm qForm) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Soal ${qIndex + 1}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  onPressed: () => setState(() => _questions.removeAt(qIndex)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: qForm.textCtrl,
              decoration: const InputDecoration(
                labelText: 'Teks pertanyaan',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Pilihan jawaban
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Pilihan Jawaban',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                TextButton.icon(
                  onPressed: () => setState(() => qForm.options
                      .add(_OptionForm(textCtrl: TextEditingController()))),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Tambah', style: TextStyle(fontSize: 13)),
                ),
              ],
            ),

            ...qForm.options.asMap().entries.map((entry) =>
                _buildOptionRow(qIndex, entry.key, entry.value, qForm)),

            if (qForm.options.isEmpty)
              const Text('  Tambahkan minimal 2 pilihan jawaban.',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionRow(
      int qIndex, int oIndex, _OptionForm oForm, _QuestionForm qForm) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          // Radio untuk tandai jawaban benar
          Radio<int>(
            value: oIndex,
            groupValue: qForm.correctIndex,
            activeColor: Colors.green,
            onChanged: (val) => setState(() {
              for (var o in qForm.options) o.isCorrect = false;
              qForm.options[oIndex].isCorrect = true;
            }),
          ),
          Expanded(
            child: TextField(
              controller: oForm.textCtrl,
              decoration: InputDecoration(
                hintText: 'Pilihan ${oIndex + 1}',
                border: const OutlineInputBorder(),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                suffixIcon: oForm.isCorrect
                    ? const Icon(Icons.check_circle, color: Colors.green, size: 18)
                    : null,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: Colors.grey),
            onPressed: () => setState(() => qForm.options.removeAt(oIndex)),
          ),
        ],
      ),
    );
  }

  void _addQuestion() {
    setState(() => _questions.add(_QuestionForm(
          textCtrl: TextEditingController(),
          options: [
            _OptionForm(textCtrl: TextEditingController()),
            _OptionForm(textCtrl: TextEditingController()),
          ],
        )));
  }

  Future<void> _save(QuizProvider quizProv) async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Judul tidak boleh kosong')));
      return;
    }

    // Validasi setiap soal
    for (int i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      if (q.textCtrl.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Teks soal ${i + 1} tidak boleh kosong')));
        return;
      }
      if (q.options.length < 2) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Soal ${i + 1} harus punya minimal 2 pilihan')));
        return;
      }
      if (!q.options.any((o) => o.isCorrect)) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Soal ${i + 1} harus punya 1 jawaban benar')));
        return;
      }
    }

    // Build payload sesuai format Laravel
    final payload = {
      'title': _titleCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'questions': _questions
          .map((q) => {
                'text': q.textCtrl.text.trim(),
                'options': q.options
                    .map((o) => {
                          'text': o.textCtrl.text.trim(),
                          'is_correct': o.isCorrect,
                        })
                    .toList(),
              })
          .toList(),
    };

    bool ok;
    if (_editQuiz != null) {
      ok = await quizProv.updateQuiz(_editQuiz!.id, payload);
    } else {
      ok = await quizProv.createQuiz(payload);
    }

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_editQuiz != null
              ? 'Quiz berhasil diperbarui!'
              : 'Quiz berhasil dibuat!')));
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(quizProv.errorMessage ?? 'Terjadi kesalahan')));
    }
  }
}

// Helper class untuk state form pertanyaan
class _QuestionForm {
  final TextEditingController textCtrl;
  final List<_OptionForm> options;

  _QuestionForm({required this.textCtrl, required this.options});

  int get correctIndex => options.indexWhere((o) => o.isCorrect);
}

// Helper class untuk state form opsi jawaban
class _OptionForm {
  final TextEditingController textCtrl;
  bool isCorrect;

  _OptionForm({required this.textCtrl, this.isCorrect = false});
}
