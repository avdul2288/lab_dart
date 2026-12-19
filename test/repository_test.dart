import 'dart:io';

import 'package:library_anton/library_anton.dart';
import 'package:test/test.dart';

void main() {
  late Directory directory;
  late DataRepository repository;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('library_anton_test_');
    repository =
        DataRepository('${directory.path}${Platform.pathSeparator}data.json');
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('відсутній файл повертає порожні дані', () async {
    final data = await repository.load();
    expect(data.books, isEmpty);
    expect(data.readers, isEmpty);
  });

  test('зберігає і відновлює книги та читачів', () async {
    final data = AppData(
      books: [
        const Book(
            id: 'b1',
            title: 'Dart',
            author: 'A',
            year: 2024,
            status: BookStatus.planned)
      ],
      readers: [
        Reader(id: 'r1', name: 'Антон', bookIds: ['b1'])
      ],
    );
    await repository.save(data);
    final restored = await repository.load();
    expect(restored.books.single.title, 'Dart');
    expect(restored.readers.single.bookIds, ['b1']);
  });

  test('некоректний JSON перетворюється на StorageException', () async {
    await File(repository.path).writeAsString('{broken');
    expect(repository.load(), throwsA(isA<StorageException>()));
  });
}
