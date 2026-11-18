// pagina con cursor
class ResultPage<T> {
  const ResultPage({required this.items, this.nextCursor});

  final List<T> items;
  final String? nextCursor;

  // hay mas paginas
  bool get hasMore => nextCursor != null;

  factory ResultPage.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromItem,
  ) {
    final items = json['items'] as List? ?? const [];
    return ResultPage(
      items: items.whereType<Map<String, dynamic>>().map(fromItem).toList(),
      nextCursor: json['nextCursor'] as String?,
    );
  }
}
