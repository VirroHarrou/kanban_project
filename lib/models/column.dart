import 'package:kanban_project/models/item.dart';

class KanbanColumn {
  final int id;
  final String title;
  final List<KanbanItem> items;

  KanbanColumn({required this.id, required this.title, required this.items});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KanbanColumn &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
