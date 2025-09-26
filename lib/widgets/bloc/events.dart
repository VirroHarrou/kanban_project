part of "bloc.dart";

abstract class KanbanEvent {}

class LoadColumns extends KanbanEvent {}

class ItemMoved extends KanbanEvent {
  final int fromColumnId;
  final int toColumnId;
  final int itemId;
  final int? targetIndex;

  ItemMoved({
    required this.fromColumnId,
    required this.toColumnId,
    required this.itemId,
    this.targetIndex,
  });
}

class ColumnMoved extends KanbanEvent {
  final int columnId;
  final int newIndex;

  ColumnMoved({required this.columnId, required this.newIndex});
}

class ItemMovedWithinColumn extends KanbanEvent {
  final int columnId;
  final int itemId;
  final int newIndex;

  ItemMovedWithinColumn({
    required this.columnId,
    required this.itemId,
    required this.newIndex,
  });
}
