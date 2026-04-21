import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/quiz.dart';
import '../providers/quiz_provider.dart';
import '../theme/neo_theme.dart';

class QuizFormScreen extends StatefulWidget {
  const QuizFormScreen({super.key});
  @override
  State<QuizFormScreen> createState() => _QuizFormScreenState();
}

class _QuizFormScreenState extends State<QuizFormScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  Quiz? _editQuiz;
  bool _initialized = false;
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
        _descCtrl.text  = arg.description ?? '';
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
      backgroundColor: NeoColors.background,
      appBar: neoAppBar(isEdit ? 'EDIT QUIZ' : 'BUAT QUIZ BARU'),
      body: Consumer<QuizProvider>(
        builder: (context, quizProv, _) {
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
                    Text('MENYIMPAN QUIZ...',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info quiz
                NeoBox(
                  color: NeoColors.secondary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('INFO QUIZ',
                          style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              letterSpacing: 1)),
                      const SizedBox(height: 14),
                      NeoTextField(
                          controller: _titleCtrl, label: 'JUDUL QUIZ'),
                      const SizedBox(height: 12),
                      NeoTextField(
                        controller: _descCtrl,
                        label: 'DESKRIPSI (OPSIONAL)',
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Header pertanyaan
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('PERTANYAAN (${_questions.length})',
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            letterSpacing: 1)),
                    NeoButton(
                      label: '+ TAMBAH SOAL',
                      color: NeoColors.success,
                      textColor: NeoColors.black,
                      width: 150,
                      onPressed: _addQuestion,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (_questions.isEmpty)
                  NeoBox(
                    color: NeoColors.surface,
                    child: const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Column(children: [
                          Text('📝', style: TextStyle(fontSize: 36)),
                          SizedBox(height: 8),
                          Text('Belum ada soal.\nTambahkan minimal 1 soal.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: NeoColors.textMuted)),
                        ]),
                      ),
                    ),
                  ),

                ..._questions.asMap().entries.map(
                    (e) => _buildQuestionCard(e.key, e.value)),

                const SizedBox(height: 20),
                NeoButton(
                  label: isEdit ? 'SIMPAN PERUBAHAN' : 'BUAT QUIZ',
                  icon: isEdit ? Icons.save_rounded : Icons.rocket_launch,
                  color: NeoColors.primary,
                  onPressed: _questions.isEmpty ? null : () => _save(quizProv),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: NeoBox(
        color: NeoColors.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header soal
            Row(children: [
              NeoBox(
                color: NeoColors.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                shadowOffset: 2,
                borderRadius: 4,
                child: Text('SOAL ${qIndex + 1}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() => _questions.removeAt(qIndex)),
                child: NeoBox(
                  color: NeoColors.accent,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  shadowOffset: 2,
                  borderRadius: 4,
                  child: const Text('HAPUS',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
            const SizedBox(height: 12),

            NeoTextField(
                controller: qForm.textCtrl, label: 'TEKS PERTANYAAN'),
            const SizedBox(height: 14),

            // Header pilihan
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('PILIHAN JAWABAN',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5)),
                GestureDetector(
                  onTap: () => setState(() => qForm.options
                      .add(_OptionForm(textCtrl: TextEditingController()))),
                  child: const Text('+ Tambah',
                      style: TextStyle(
                          color: NeoColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (qForm.options.isEmpty)
              const Text('  Tambahkan minimal 2 pilihan.',
                  style:
                      TextStyle(color: NeoColors.textMuted, fontSize: 12)),

            ...qForm.options
                .asMap()
                .entries
                .map((e) => _buildOptionRow(qIndex, e.key, e.value, qForm)),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionRow(
      int qIndex, int oIndex, _OptionForm oForm, _QuestionForm qForm) {
    final isCorrect = oForm.isCorrect;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        // Tombol tandai benar
        GestureDetector(
          onTap: () => setState(() {
            for (var o in qForm.options) o.isCorrect = false;
            oForm.isCorrect = true;
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCorrect ? NeoColors.success : NeoColors.surface,
              border: Border.all(color: NeoColors.black, width: 2),
              boxShadow: isCorrect
                  ? const [
                      BoxShadow(
                          color: NeoColors.black,
                          offset: Offset(2, 2),
                          blurRadius: 0)
                    ]
                  : [],
            ),
            child: isCorrect
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
        ),
        const SizedBox(width: 10),

        // Input teks
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: isCorrect
                  ? NeoColors.success.withOpacity(0.1)
                  : NeoColors.surface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: NeoColors.black,
                width: isCorrect ? 2.5 : 1.5,
              ),
              boxShadow: isCorrect
                  ? const [
                      BoxShadow(
                          color: NeoColors.black,
                          offset: Offset(2, 2),
                          blurRadius: 0)
                    ]
                  : [],
            ),
            child: TextField(
              controller: oForm.textCtrl,
              decoration: InputDecoration(
                hintText: 'Pilihan ${oIndex + 1}',
                hintStyle:
                    const TextStyle(color: NeoColors.textMuted, fontSize: 13),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                suffixIcon: isCorrect
                    ? const Icon(Icons.check_circle,
                        color: NeoColors.success, size: 18)
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),

        // Tombol hapus opsi
        GestureDetector(
          onTap: () => setState(() => qForm.options.removeAt(oIndex)),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: NeoColors.surface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: NeoColors.black, width: 1.5),
            ),
            child: const Icon(Icons.close, size: 16, color: NeoColors.accent),
          ),
        ),
      ]),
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
    // Scroll ke bawah supaya soal baru kelihatan
    Future.delayed(const Duration(milliseconds: 100), () {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _save(QuizProvider quizProv) async {
    // Validasi judul
    if (_titleCtrl.text.trim().isEmpty) {
      _showSnack('Judul quiz tidak boleh kosong');
      return;
    }
    // Validasi tiap soal
    for (int i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      if (q.textCtrl.text.trim().isEmpty) {
        _showSnack('Teks soal ${i + 1} tidak boleh kosong');
        return;
      }
      if (q.options.length < 2) {
        _showSnack('Soal ${i + 1} harus punya minimal 2 pilihan');
        return;
      }
      if (q.options.any((o) => o.textCtrl.text.trim().isEmpty)) {
        _showSnack('Semua teks pilihan soal ${i + 1} harus diisi');
        return;
      }
      if (!q.options.any((o) => o.isCorrect)) {
        _showSnack('Soal ${i + 1} harus punya 1 jawaban benar (klik lingkaran)');
        return;
      }
    }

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

    final ok = _editQuiz != null
        ? await quizProv.updateQuiz(_editQuiz!.id, payload)
        : await quizProv.createQuiz(payload);

    if (ok && mounted) {
      _showSnack(_editQuiz != null
          ? '✓ Quiz berhasil diperbarui!'
          : '✓ Quiz berhasil dibuat!');
      Navigator.pop(context);
    } else if (mounted) {
      _showSnack(quizProv.errorMessage ?? 'Terjadi kesalahan');
    }
  }

  void _showSnack(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg)));
}

class _QuestionForm {
  final TextEditingController textCtrl;
  final List<_OptionForm> options;
  _QuestionForm({required this.textCtrl, required this.options});
  int get correctIndex => options.indexWhere((o) => o.isCorrect);
}

class _OptionForm {
  final TextEditingController textCtrl;
  bool isCorrect;
  _OptionForm({required this.textCtrl, this.isCorrect = false});
}
