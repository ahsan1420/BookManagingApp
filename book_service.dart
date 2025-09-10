import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';
import 'api_client.dart';

class BookService {
  final ApiClient _client;
  BookService(this._client);

  Future<List<Book>> fetchBooks() async {
    final http.Response res = await _client.get('/api/books', auth: true);
    if (res.statusCode == 200) {
      final List<dynamic> list = jsonDecode(res.body) as List<dynamic>;
      return list.map((e) => Book.fromJson(e as Map<String, dynamic>)).toList();
    }
    return <Book>[];
  }

  Future<Book?> createBook(Book book) async {
    final http.Response res = await _client.post('/api/books', book.toJson(), auth: true);
    if (res.statusCode == 201) {
      return Book.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }
    return null;
  }

  Future<Book?> updateBook(Book book) async {
    final http.Response res = await _client.put('/api/books/${book.id}', book.toJson(), auth: true);
    if (res.statusCode == 200) {
      return Book.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    }
    return null;
  }

  Future<bool> deleteBook(String id) async {
    final http.Response res = await _client.delete('/api/books/$id', auth: true);
    return res.statusCode == 200;
  }
}


