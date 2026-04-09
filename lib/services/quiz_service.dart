import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import '../models/quiz.dart';

class QuizService {
  Future<List<Quiz>> getQuizzes() async {
    final response = await http.get(
      Uri.parse('${ApiService.baseUrl}/quizzes'),
      headers: await ApiService.getHeaders(auth: true),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final list = data['data'] as List;
      return list.map((q) => Quiz.fromJson(q)).toList();
    }
    throw Exception('Gagal memuat quiz');
  }

  Future<Quiz> getQuiz(int id) async {
    final response = await http.get(
      Uri.parse('${ApiService.baseUrl}/quizzes/$id'),
      headers: await ApiService.getHeaders(auth: true),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Quiz.fromJson(data['data']);
    }
    throw Exception('Gagal memuat detail quiz');
  }

  Future<Quiz> createQuiz(Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse('${ApiService.baseUrl}/quizzes'),
      headers: await ApiService.getHeaders(auth: true),
      body: jsonEncode(payload),
    );
    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Quiz.fromJson(data['data']);
    }
    final data = jsonDecode(response.body);
    throw Exception(data['message'] ?? 'Gagal membuat quiz');
  }

  Future<Quiz> updateQuiz(int id, Map<String, dynamic> payload) async {
    final response = await http.put(
      Uri.parse('${ApiService.baseUrl}/quizzes/$id'),
      headers: await ApiService.getHeaders(auth: true),
      body: jsonEncode(payload),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Quiz.fromJson(data['data']);
    }
    final data = jsonDecode(response.body);
    throw Exception(data['message'] ?? 'Gagal mengupdate quiz');
  }

  Future<void> deleteQuiz(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiService.baseUrl}/quizzes/$id'),
      headers: await ApiService.getHeaders(auth: true),
    );
    if (response.statusCode != 204) {
      throw Exception('Gagal menghapus quiz');
    }
  }

  Future<Map<String, dynamic>> submitQuiz(int quizId, Map<int, int> answers) async {
    final response = await http.post(
      Uri.parse('${ApiService.baseUrl}/quizzes/$quizId/submit'),
      headers: await ApiService.getHeaders(auth: true),
      body: jsonEncode({
        'answers': answers.map((qId, oId) => MapEntry(qId.toString(), oId)),
      }),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return {
        'success': true,
        'score': data['score'],
        'total': data['total'],
        'result_id': data['result_id'],
      };
    }
    return {'success': false, 'message': data['message'] ?? 'Submit gagal'};
  }
}
