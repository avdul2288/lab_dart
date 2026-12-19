import 'book_status.dart';
import 'storable.dart';

class Book implements Storable {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.year,
    required this.status,
    this.subject = '',
  });

  final String id;
  final String title;
  final String author;
  final int year;
  final BookStatus status;
  final String subject;

  Book copyWith({BookStatus? status}) => Book(
        id: id,
        title: title,
        author: author,
        year: year,
        status: status ?? this.status,
        subject: subject,
      );

  factory Book.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final author = json['author'];
    if (id is! String || title is! String || author is! String) {
      throw FormatException('Некоректні дані книги: $json');
    }
    return Book(
      id: id,
      title: title,
      author: author,
      year: int.tryParse('${json['year']}') ?? 0,
      status: BookStatus.fromName(json['status']),
      subject: json['subject'] as String? ?? '',
    );
  }

  factory Book.fromApi(Map<String, dynamic> json) {
    final key = json['key'];
    final title = json['title'];
    if (key is! String || title is! String || key.isEmpty || title.isEmpty) {
      throw FormatException('Open Library повернув неповні дані: $json');
    }
    final authors = json['author_name'];
    final author =
        authors is List && authors.isNotEmpty && authors.first is String
            ? authors.first as String
            : 'Автор не вказаний';
    final subjects = json['subject'];
    final subject =
        subjects is List && subjects.isNotEmpty && subjects.first is String
            ? subjects.first as String
            : '';
    return Book(
      id: key,
      title: title,
      author: author,
      year: int.tryParse('${json['first_publish_year']}') ?? 0,
      status: BookStatus.planned,
      subject: subject,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'year': year,
        'status': status.name,
        'subject': subject,
      };

  @override
  String toString() {
    final yearText = year == 0 ? 'рік не вказано' : '$year р.';
    final subjectText = subject.isEmpty ? '' : ' · $subject';
    return '[$id] $title — $author ($yearText) · ${status.label}$subjectText';
  }
}
