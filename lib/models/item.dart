class KanbanItem {
  final int id;
  final int pid;
  final String title;
  final int order;

  KanbanItem({
    required this.id,
    required this.pid,
    required this.title,
    required this.order,
  });

  KanbanItem copyWith({int? pid, int? order}) => KanbanItem(
        id: id,
        pid: pid ?? this.pid,
        title: title,
        order: order ?? this.order,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KanbanItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
