enum BookStatus {
  planned('Заплановано'),
  reading('Читаю'),
  completed('Прочитано');

  const BookStatus(this.label);

  final String label;

  static BookStatus fromName(Object? value) => BookStatus.values.firstWhere(
        (status) => status.name == value,
        orElse: () => BookStatus.planned,
      );
}
