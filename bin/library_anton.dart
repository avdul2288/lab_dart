import 'dart:io';

import 'package:library_anton/library_anton.dart';

const _menu = '''
1. Показати всі книги
2. Додати книгу вручну
3. Знайти книгу в Open Library і додати
4. Видалити книгу
5. Пошук у моїй бібліотеці
6. Фільтр за статусом читання
7. Сортування
8. Читачі та їхні книги
9. Змінити статус книги
0. Вихід''';

Future<void> main() async {
  final repository = DataRepository();
  final api = BookApi();
  final data = await _load(repository);
  var running = true;

  while (running) {
    _out();
    _out('=== Домашня бібліотека ===');
    _out(_menu);
    switch (_ask('Оберіть пункт: ')) {
      case '1':
        _showBooks(data.books, 'Усі книги');
      case '2':
        await _addManually(data, repository);
      case '3':
        await _addFromApi(data, repository, api);
      case '4':
        await _removeBook(data, repository);
      case '5':
        _search(data);
      case '6':
        _filter(data);
      case '7':
        _sort(data);
      case '8':
        await _readersMenu(data, repository);
      case '9':
        await _changeStatus(data, repository);
      case '0' || null:
        running = false;
      default:
        _out('Невідомий пункт. Введіть число від 0 до 9.');
    }
  }
  api.close();
  _out('До побачення! Дані збережено у data.json.');
}

void _out([String text = '']) => stdout.writeln(text);

String? _ask(String prompt) {
  stdout.write(prompt);
  return stdin.readLineSync()?.trim();
}

int? _askInt(String prompt, {int? min, int? max}) {
  final value = int.tryParse(_ask(prompt) ?? '');
  if (value == null) {
    _out('Потрібно ввести ціле число.');
    return null;
  }
  if ((min != null && value < min) || (max != null && value > max)) {
    _out('Значення має бути в межах ${min ?? '−∞'}..${max ?? '∞'}.');
    return null;
  }
  return value;
}

Future<AppData> _load(DataRepository repository) async {
  try {
    final data = await repository.load();
    _out(
        'Завантажено: книг — ${data.books.length}, читачів — ${data.readers.length}.');
    return data;
  } on StorageException catch (error) {
    _out(error.message);
    _out('Починаємо з порожньої бібліотеки.');
    return AppData();
  }
}

Future<void> _save(DataRepository repository, AppData data) async {
  try {
    await repository.save(data);
  } on StorageException catch (error) {
    _out(error.message);
  }
}

void _showBooks(Iterable<Book> books, String title) {
  final list = books.toList();
  _out();
  _out('$title (${list.length}):');
  if (list.isEmpty) {
    _out('  Список порожній.');
    return;
  }
  for (final book in list) {
    _out('  $book');
  }
}

BookStatus? _chooseStatus() {
  for (final status in BookStatus.values) {
    _out('  ${status.index + 1}. ${status.label}');
  }
  final number =
      _askInt('Статус (номер): ', min: 1, max: BookStatus.values.length);
  return number == null ? null : BookStatus.values[number - 1];
}

Future<void> _addManually(AppData data, DataRepository repository) async {
  final id = _ask('ID книги (наприклад, local-1): ');
  final title = _ask('Назва: ');
  final author = _ask('Автор: ');
  final year = _askInt('Рік видання (0, якщо невідомо): ', min: 0);
  final subject = _ask('Жанр або тема (необов’язково): ') ?? '';
  if (id == null ||
      id.isEmpty ||
      title == null ||
      title.isEmpty ||
      author == null ||
      author.isEmpty ||
      year == null) {
    _out('ID, назва, автор і рік мають бути коректно заповнені.');
    return;
  }
  final status = _chooseStatus();
  if (status == null) return;
  final added = data.addBook(Book(
    id: id,
    title: title,
    author: author,
    year: year,
    status: status,
    subject: subject,
  ));
  if (!added) {
    _out('Книга з ID "$id" уже існує.');
    return;
  }
  await _save(repository, data);
  _out('Книгу додано.');
}

Future<void> _addFromApi(
    AppData data, DataRepository repository, BookApi api) async {
  final query = _ask('Назва або автор для Open Library: ');
  if (query == null || query.isEmpty) {
    _out('Порожній запит.');
    return;
  }
  try {
    final found = await api.search(query, limit: 5);
    _showBooks(found, 'Результати Open Library');
    if (found.isEmpty) return;
    final number = _askInt(
        'Номер книги для додавання (1..${found.length}, 0 — скасувати): ',
        min: 0,
        max: found.length);
    if (number == null || number == 0) return;
    final book = found[number - 1];
    if (data.addBook(book)) {
      await _save(repository, data);
      _out('Додано: ${book.title}.');
    } else {
      _out('Ця книга вже є в бібліотеці.');
    }
  } on BookApiException catch (error) {
    _out('Не вдалося отримати дані: ${error.message}');
    _out('Можна продовжити працювати з локальною бібліотекою.');
  }
}

Future<void> _removeBook(AppData data, DataRepository repository) async {
  _showBooks(data.books, 'Книги для видалення');
  final id = _ask('ID книги: ');
  if (id == null || id.isEmpty) return;
  if (data.removeBook(id)) {
    await _save(repository, data);
    _out('Книгу видалено; її також прибрано зі списків читачів.');
  } else {
    _out('Книгу не знайдено.');
  }
}

void _search(AppData data) {
  final query = _ask('Фрагмент назви, автора або теми: ') ?? '';
  _showBooks(searchBooks(data.books, query), 'Результати пошуку');
}

void _filter(AppData data) {
  final status = _chooseStatus();
  if (status != null) {
    _showBooks(filterByStatus(data.books, status), status.label);
  }
}

void _sort(AppData data) {
  for (final field in SortField.values) {
    _out('  ${field.index + 1}. ${field.name}');
  }
  final fieldNumber = _askInt('Поле: ', min: 1, max: SortField.values.length);
  final direction =
      _askInt('Порядок: 1 — зростання, 2 — спадання: ', min: 1, max: 2);
  if (fieldNumber == null || direction == null) return;
  _showBooks(
    sortBooks(data.books, SortField.values[fieldNumber - 1],
        ascending: direction == 1),
    'Відсортований список',
  );
}

Future<void> _changeStatus(AppData data, DataRepository repository) async {
  _showBooks(data.books, 'Книги');
  final id = _ask('ID книги: ');
  if (id == null || id.isEmpty) return;
  final status = _chooseStatus();
  if (status == null) return;
  if (data.changeStatus(id, status)) {
    await _save(repository, data);
    _out('Статус оновлено: ${status.label}.');
  } else {
    _out('Книгу не знайдено.');
  }
}

Future<void> _readersMenu(AppData data, DataRepository repository) async {
  var back = false;
  while (!back) {
    _out();
    _out('--- Читачі ---');
    _out(
        '1. Показати читачів\n2. Додати читача\n3. Призначити книгу читачу\n0. Назад');
    switch (_ask('Оберіть пункт: ')) {
      case '1':
        _showReaders(data);
      case '2':
        await _addReader(data, repository);
      case '3':
        await _assignBook(data, repository);
      case '0' || null:
        back = true;
      default:
        _out('Невідомий пункт.');
    }
  }
}

void _showReaders(AppData data) {
  if (data.readers.isEmpty) {
    _out('Читачів ще немає.');
    return;
  }
  for (final reader in data.readers) {
    _out('  ${reader.id}: $reader');
    for (final bookId in reader.bookIds) {
      _out('    • ${data.findBook(bookId)?.title ?? 'видалена книга'}');
    }
  }
}

Future<void> _addReader(AppData data, DataRepository repository) async {
  final id = _ask('ID читача: ');
  final name = _ask('Ім’я читача: ');
  if (id == null || id.isEmpty || name == null || name.isEmpty) {
    _out('ID та ім’я обов’язкові.');
    return;
  }
  if (data.addReader(Reader(id: id, name: name))) {
    await _save(repository, data);
    _out('Читача додано.');
  } else {
    _out('Читач з таким ID уже є.');
  }
}

Future<void> _assignBook(AppData data, DataRepository repository) async {
  _showReaders(data);
  final reader = data.findReader(_ask('ID читача: ') ?? '');
  if (reader == null) {
    _out('Читача не знайдено.');
    return;
  }
  _showBooks(data.books, 'Доступні книги');
  final id = _ask('ID книги: ');
  if (id == null || data.findBook(id) == null) {
    _out('Книгу не знайдено.');
    return;
  }
  if (reader.addBook(id)) {
    await _save(repository, data);
    _out('Книгу призначено читачу ${reader.name}.');
  } else {
    _out('Ця книга вже є у читача.');
  }
}
