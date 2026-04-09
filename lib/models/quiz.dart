class Option {
  final int id;
  final String text;
  final bool isCorrect;

  Option({required this.id, required this.text, required this.isCorrect});

  factory Option.fromJson(Map<String, dynamic> json) => Option(
        id: json['id'],
        text: json['text'],
        isCorrect: json['is_correct'] ?? false,
      );
}

class Question {
  final int id;
  final String text;
  final List<Option> options;

  Question({required this.id, required this.text, required this.options});

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        id: json['id'],
        text: json['text'],
        options: json['options'] != null
            ? List<Option>.from(json['options'].map((o) => Option.fromJson(o)))
            : [],
      );

  Map<String, dynamic> toJson() => {
        'text': text,
        'options': options.map((o) => {'text': o.text, 'is_correct': o.isCorrect}).toList(),
      };
}

class Quiz {
  final int id;
  final String title;
  final String? description;
  final int? createdBy;  // ← tambahan untuk cek kepemilikan
  final List<Question> questions;

  Quiz({
    required this.id,
    required this.title,
    this.description,
    this.createdBy,
    this.questions = const [],
  });

  factory Quiz.fromJson(Map<String, dynamic> json) => Quiz(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        createdBy: json['created_by'],
        questions: json['questions'] != null
            ? List<Question>.from(json['questions'].map((q) => Question.fromJson(q)))
            : [],
      );
}
