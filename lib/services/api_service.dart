import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/study_activity.dart';

class ApiService {
  static const String baseUrl =
      'https://6a3b9dffe4a07f202e1577ba.mockapi.io/studyactivities';

  static Future<List<StudyActivity>> fetchActivities() async {
    final response = await http.get(
      Uri.parse(baseUrl),
    );

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);

      return data
          .map(
            (e) => StudyActivity.fromJson(e),
          )
          .toList();
    }

    throw Exception(
      'Failed to load activities',
    );
  }

  static Future<void> createActivity({
    required String subject,
    required String title,
    required String duration,
    required String notes,
  }) async {
    await http.post(
      Uri.parse(baseUrl),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "subject": subject,
        "title": title,
        "duration": duration,
        "notes": notes,
        "completed": false,
      }),
    );
  }

  static Future<void> updateActivity({
    required String id,
    required bool completed,
  }) async {
    await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "completed": completed,
      }),
    );
  }

  static Future<void> deleteActivity(
    String id,
  ) async {
    await http.delete(
      Uri.parse('$baseUrl/$id'),
    );
  }
}
