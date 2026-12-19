import 'book.dart';
import 'book_status.dart';
import 'reader.dart';
import 'storable.dart';

class AppData implements Storable {
  AppData({List<Book>? books, List<Reader>? readers})
      : books = books ?? <Book>[],
        readers = readers ?? <Reader>[];

  final List<Book> books;
  final List<Reader> readers;

  factory AppData.fromJson(Map<String, dynamic> json) {
    List<T> parse<T>(Object? value, T Function(Map<String, dynamic>) factory) {
      if (value is! List) return <T>[];
      return value
          .whereType<Map>()
          .map((entry) => factory(Map<String, dynamic>.from(entry)))
          .toList();
    }

    return AppData(
      books: parse(json['books'], Book.fromJson),
      readers: parse(json['readers'], Reader.fromJson),
    );
  }

  bool addBook(Book book) {
    if (findBook(book.id) != null) return false;
    books.add(book);
    return true;
  }

  Book? findBook(String id) {
    for (final book in books) {
      if (book.id == id) return book;
    }
    return null;
  }

  bool removeBook(String id) {
    final before = books.length;
    books.removeWhere((book) => book.id == id);
    final removed = books.length != before;
    if (removed) {
      for (final reader in readers) {
        reader.bookIds.remove(id);
      }
    }
    return removed;
  }

  bool changeStatus(String id, BookStatus status) {
    final index = books.indexWhere((book) => book.id == id);
    if (index < 0) return false;
    books[index] = books[index].copyWith(status: status);
    return true;
  }

  Reader? findReader(String id) {
    for (final reader in readers) {
      if (reader.id == id) return reader;
    }
    return null;
  }

  bool addReader(Reader reader) {
    if (findReader(reader.id) != null) return false;
    readers.add(reader);
    return true;
  }

  @override
  Map<String, dynamic> toJson() => {
        'books': books.map((book) => book.toJson()).toList(),
        'readers': readers.map((reader) => reader.toJson()).toList(),
      };
}
