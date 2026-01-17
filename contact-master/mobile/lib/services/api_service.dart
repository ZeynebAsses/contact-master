import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/person.dart';

class ApiService {
  static const String baseUrl = "http://localhost:8000";

  static Future<List<Person>> getPersons() async {
    final res = await http.get(Uri.parse("$baseUrl/personnes"));
    final List data = jsonDecode(res.body);
    return data.map((e) => Person.fromJson(e)).toList();
  }

  static Future<void> addPerson(Person person) async {
    final res = await http.post(
      Uri.parse("$baseUrl/personnes"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(person.toJson()),
    );

    if (res.statusCode != 200) {
      throw Exception(jsonDecode(res.body)['detail']);
    }
  }

  static Future<void> deletePerson(int id) async {
    await http.delete(Uri.parse("$baseUrl/personnes/$id"));
  }
}
