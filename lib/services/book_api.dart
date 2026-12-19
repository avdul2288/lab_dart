import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/book.dart';

class BookApiException implements Exception {
  BookApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      'BookApiException${statusCode == null ? '' : ' ($statusCode)'}: $message';
}

class BookApi {
  BookApi({http.Client? client, this.timeout = const Duration(seconds: 10)})
      : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  Future<List<Book>> search(String query, {int limit = 10}) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      throw BookApiException('Потрібно вказати назву або автора книги.');
    }
    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': cleanQuery,
      'limit': '$limit',
      'fields': 'key,title,author_name,first_publish_year,subject',
    });
    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) {
        throw BookApiException(
          'Сервер Open Library повернув помилку.',
          statusCode: response.statusCode,
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['docs'] is! List) {
        throw BookApiException('Open Library надіслав неочікуваний JSON.');
      }
      final books = <Book>[];
      for (final item in decoded['docs'] as List) {
        if (item is! Map) continue;
        try {
          books.add(Book.fromApi(Map<String, dynamic>.from(item)));
        } on FormatException {
          // One incomplete API record must not discard all search results.
        }
      }
      return books;
    } on TimeoutException {
      throw BookApiException('Час очікування Open Library минув.');
    } on http.ClientException catch (error) {
      throw BookApiException(
          'Немає з’єднання з Open Library: ${error.message}');
    } on FormatException catch (error) {
      throw BookApiException('Не вдалося прочитати JSON: ${error.message}');
    }
  }

  void close() => _client.close();
}
