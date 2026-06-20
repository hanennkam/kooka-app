// lib/models/quiz_question.dart

class QuizQuestion {
  final String subject;
  final String text;
  final List<String> options;
  final int correctAnswerIndex;
  final int difficulty;
  final String hint;

  const QuizQuestion({
    required this.subject,
    required this.text,
    required this.options,
    required this.correctAnswerIndex,
    required this.difficulty,
    required this.hint,
  });

  Map<String, dynamic> toJson() => {
        'subject': subject,
        'text': text,
        'options': options,
        'correctAnswerIndex': correctAnswerIndex,
        'difficulty': difficulty,
        'hint': hint,
      };

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        subject: json['subject'] as String,
        text: json['text'] as String,
        options: List<String>.from(json['options'] as List),
        correctAnswerIndex: json['correctAnswerIndex'] as int,
        difficulty: json['difficulty'] as int,
        hint: json['hint'] as String,
      );
}

class QuizSet {
  final String title;
  final String subjectLabel;
  final List<QuizQuestion> questions;

  const QuizSet({
    required this.title,
    required this.subjectLabel,
    required this.questions,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'subjectLabel': subjectLabel,
        'questions': questions.map((q) => q.toJson()).toList(),
      };
}