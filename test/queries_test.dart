import 'package:library_anton/library_anton.dart';
import 'package:test/test.dart';

final _books = [
  const Book(
      id: '1',
      title: 'Clean Code',
      author: 'Robert Martin',
      year: 2008,
      status: BookStatus.completed,
      subject: 'Programming'),
  const Book(
      id: '2',
      title: 'Dart Apprentice',
      author: 'Kodeco Team',
      year: 2024,
      status: BookStatus.reading,
      subject: 'Programming'),
  const Book(
      id: '3',
      title: 'Solaris',
      author: 'Stanislaw Lem',
      year: 1961,
      status: BookStatus.planned,
      subject: 'Science fiction'),
];

void main() {
  test('пошук не залежить від регістру та шукає за автором', () {
    expect(searchBooks(_books, 'DART').single.id, '2');
    expect(searchBooks(_books, 'lem').single.title, 'Solaris');
  });

  test('порожній пошук не повертає всю бібліотеку', () {
    expect(searchBooks(_books, '  '), isEmpty);
  });

  test('фільтр залишає книги з вказаним статусом', () {
    expect(filterByStatus(_books, BookStatus.reading).single.id, '2');
  });

  test('сортування за роком не змінює вихідний список', () {
    final sorted = sortBooks(_books, SortField.year);
    expect(sorted.map((book) => book.id), ['3', '1', '2']);
    expect(_books.first.id, '1');
  });

  test('сортування за назвою за спаданням', () {
    final sorted = sortBooks(_books, SortField.title, ascending: false);
    expect(sorted.first.title, 'Solaris');
  });
}
