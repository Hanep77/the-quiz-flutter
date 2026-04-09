import 'package:flutter/material.dart';
import '../models/quiz.dart';
import '../services/quiz_service.dart';

enum QuizStatus { initial, loading, success, error }

class QuizProvider extends ChangeNotifier {
  QuizStatus _status = QuizStatus.initial;
  List<Quiz> _quizzes = [];
  Quiz? _selectedQuiz;
  String? _errorMessage;
  Map<String, dynamic>? _submitResult;

  QuizStatus get status => _status;
  List<Quiz> get quizzes => _quizzes;
  Quiz? get selectedQuiz => _selectedQuiz;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get submitResult => _submitResult;

  final _quizService = QuizService();

  Future<void> fetchQuizzes() async {
    _status = QuizStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _quizzes = await _quizService.getQuizzes();
      _status = QuizStatus.success;
    } catch (e) {
      _errorMessage = e.toString();
      _status = QuizStatus.error;
    }
    notifyListeners();
  }

  Future<void> fetchQuiz(int id) async {
    _status = QuizStatus.loading;
    notifyListeners();
    try {
      _selectedQuiz = await _quizService.getQuiz(id);
      _status = QuizStatus.success;
    } catch (e) {
      _errorMessage = e.toString();
      _status = QuizStatus.error;
    }
    notifyListeners();
  }

  Future<bool> createQuiz(Map<String, dynamic> payload) async {
    _status = QuizStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      final quiz = await _quizService.createQuiz(payload);
      _quizzes.insert(0, quiz);
      _status = QuizStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _status = QuizStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateQuiz(int id, Map<String, dynamic> payload) async {
    _status = QuizStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await _quizService.updateQuiz(id, payload);
      final idx = _quizzes.indexWhere((q) => q.id == id);
      if (idx != -1) _quizzes[idx] = updated;
      _selectedQuiz = updated;
      _status = QuizStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _status = QuizStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteQuiz(int id) async {
    _status = QuizStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      await _quizService.deleteQuiz(id);
      _quizzes.removeWhere((q) => q.id == id);
      _status = QuizStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _status = QuizStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> submitQuiz(int quizId, Map<int, int> answers) async {
    _status = QuizStatus.loading;
    notifyListeners();
    final result = await _quizService.submitQuiz(quizId, answers);
    if (result['success']) {
      _submitResult = result;
      _status = QuizStatus.success;
      notifyListeners();
      return true;
    }
    _errorMessage = result['message'];
    _status = QuizStatus.error;
    notifyListeners();
    return false;
  }
}
