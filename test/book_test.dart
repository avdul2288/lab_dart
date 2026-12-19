import 'package:library_anton/library_anton.dart';
import 'package:test/test.dart';

const _book = Book(
  id: 'local-1',
  title: 'Dart in Action',
  author: 'Chris Buckett',
  year: 2013,
  status: BookStatus.reading,
  subject: 'programming',
);

void main() {
  group('Book', () {
    test('toJson повертає правильну мапу', () {
      expect(_book.toJson(), {
        'id': 'local-1',
        'title': 'Dart in Action',
        'author': 'Chris Buckett',
        'year': 2013,
        'status': 'reading',
        'subject': 'programming',
      });
    });

    test('fromJson відновлює всі поля', () {
      final restored = Book.fromJson(_book.toJson());
      expect(restored.title, _book.title);
      expect(restored.status, BookStatus.reading);
      expect(restored.subject, 'programming');
    });

    test('fromApi читає відповідь Open Library', () {
      final book = Book.fromApi({
        'key': '/works/OL1W',
        'title': 'The Dart Book',
        'author_name': ['Ada Lovelace'],
        'first_publish_year': 2024,
        'subject': ['Computers'],
      });
      expect(book.id, '/works/OL1W');
      expect(book.author, 'Ada Lovelace');
      expect(book.status, BookStatus.planned);
    });

    test('fromJson кидає FormatException для неповних даних', () {
      expect(
          () => Book.fromJson({'title': 'Only title'}), throwsFormatException);
    });

    test('copyWith змінює лише статус', () {
      final completed = _book.copyWith(status: BookStatus.completed);
      expect(completed.status, BookStatus.completed);
      expect(completed.title, _book.title);
    });
  });

  group('Reader and AppData', () {
    test('читач не додає одну книгу двічі', () {
      final reader = Reader(id: 'r1', name: 'Антон');
      expect(reader.addBook('local-1'), isTrue);
      expect(reader.addBook('local-1'), isFalse);
    });

    test('видалення книги прибирає її у читачів', () {
      final reader = Reader(id: 'r1', name: 'Антон', bookIds: ['local-1']);
      final data = AppData(books: [_book], readers: [reader]);
      expect(data.removeBook('local-1'), isTrue);
      expect(data.books, isEmpty);
      expect(reader.bookIds, isEmpty);
    });

    test('зміна статусу замінює книгу у бібліотеці', () {
      final data = AppData(books: [_book]);
      expect(data.changeStatus('local-1', BookStatus.completed), isTrue);
      expect(data.books.single.status, BookStatus.completed);
    });
  });
}
