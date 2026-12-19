import 'dart:convert';
import 'dart:io';

import '../models/app_data.dart';

class StorageException implements Exception {
  StorageException(this.message);

  final String message;

  @override
  String toString() => 'StorageException: $message';
}

class DataRepository {
  DataRepository([this.path = 'data.json']);

  final String path;

  Future<AppData> load() async {
    final file = File(path);
    if (!await file.exists()) return AppData();
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Коренем JSON має бути об’єкт.');
      }
      return AppData.fromJson(decoded);
    } on FileSystemException catch (error) {
      throw StorageException('Не вдалося прочитати $path: ${error.message}');
    } on FormatException catch (error) {
      throw StorageException(
          'Файл $path має некоректний JSON: ${error.message}');
    }
  }

  Future<void> save(AppData data) async {
    try {
      final content = const JsonEncoder.withIndent('  ').convert(data.toJson());
      await File(path).writeAsString(content);
    } on FileSystemException catch (error) {
      throw StorageException('Не вдалося зберегти $path: ${error.message}');
    }
  }
}
