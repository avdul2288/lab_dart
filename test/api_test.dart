import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:library_anton/library_anton.dart';
import 'package:test/test.dart';

void main() {
  final successBody = jsonEncode({
    'docs': [
      {
        'key': '/works/OL1W',
        'title': 'Dart Programming',
        'author_name': ['Alice'],
        'first_publish_year': 2024,
        'subject': ['Computers'],
      },
    ],
  });

  test('сервіс розбирає відповідь Open Library і формує правильний URL',
      () async {
    final api = BookApi(client: MockClient((request) async {
      expect(request.url.host, 'openlibrary.org');
      expect(request.url.queryParameters['q'], 'dart');
      expect(request.url.queryParameters['limit'], '3');
      return http.Response(successBody, 200);
    }));
    final books = await api.search('dart', limit: 3);
    expect(books.single.title, 'Dart Programming');
    api.close();
  });

  test('статус 404 породжує BookApiException', () async {
    final api =
        BookApi(client: MockClient((_) async => http.Response('missing', 404)));
    expect(api.search('dart'), throwsA(isA<BookApiException>()));
    api.close();
  });

  test('некоректний JSON породжує BookApiException', () async {
    final api = BookApi(
        client: MockClient((_) async => http.Response('not json', 200)));
    expect(api.search('dart'), throwsA(isA<BookApiException>()));
    api.close();
  });

  test('порожній запит не виконує мережеве звернення', () async {
    final api =
        BookApi(client: MockClient((_) async => throw StateError('network')));
    expect(api.search(' '), throwsA(isA<BookApiException>()));
    api.close();
  });
}
