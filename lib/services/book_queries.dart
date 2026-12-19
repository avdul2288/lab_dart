import '../models/book.dart';
import '../models/book_status.dart';

enum SortField { title, author, year, status }

List<Book> searchBooks(Iterable<Book> books, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return <Book>[];
  return books
      .where(
        (book) =>
            book.title.toLowerCase().contains(needle) ||
            book.author.toLowerCase().contains(needle) ||
            book.subject.toLowerCase().contains(needle),
      )
      .toList();
}

List<Book> filterByStatus(Iterable<Book> books, BookStatus status) =>
    books.where((book) => book.status == status).toList();

List<Book> sortBooks(
  Iterable<Book> books,
  SortField field, {
  bool ascending = true,
}) {
  final result = books.toList();
  result.sort((left, right) {
    final comparison = switch (field) {
      SortField.title =>
        left.title.toLowerCase().compareTo(right.title.toLowerCase()),
      SortField.author =>
        left.author.toLowerCase().compareTo(right.author.toLowerCase()),
      SortField.year => left.year.compareTo(right.year),
      SortField.status => left.status.index.compareTo(right.status.index),
    };
    return ascending ? comparison : -comparison;
  });
  return result;
}
