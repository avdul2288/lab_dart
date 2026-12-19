import 'storable.dart';

class Reader implements Storable {
  Reader({required this.id, required this.name, List<String>? bookIds})
      : bookIds = bookIds ?? <String>[];

  final String id;
  final String name;
  final List<String> bookIds;

  factory Reader.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final rawIds = json['bookIds'];
    if (id is! String || name is! String || rawIds is! List) {
      throw FormatException('Некоректні дані читача: $json');
    }
    return Reader(
      id: id,
      name: name,
      bookIds: rawIds.whereType<String>().toList(),
    );
  }

  bool addBook(String bookId) {
    if (bookIds.contains(bookId)) return false;
    bookIds.add(bookId);
    return true;
  }

  @override
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'bookIds': bookIds};

  @override
  String toString() => '$name (книг: ${bookIds.length})';
}
