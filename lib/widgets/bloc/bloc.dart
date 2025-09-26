import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kanban_project/models/column.dart';
import 'package:kanban_project/models/item.dart';
import 'package:kanban_project/services/api_service.dart';

part 'events.dart';
part 'state.dart';

class KanbanBloc extends Bloc<KanbanEvent, KanbanState> {
  KanbanBloc() : super(KanbanState([])) {
    on<LoadColumns>(_onLoadColumns);
    on<ItemMoved>(_onItemMoved);
    on<ColumnMoved>(_onColumnMoved);
    on<ItemMovedWithinColumn>(_onItemMovedWithinColumn);
  }

  void _onLoadColumns(LoadColumns event, Emitter<KanbanState> emit) async {
    final data = await ApiService().getMoIndicators();
    final rows = data.data?.rows ?? [];

    final Map<int, List<KanbanItem>> itemsByParentId = {};
    for (final row in rows) {
      final parentId = row.parentId;
      if (!itemsByParentId.containsKey(parentId)) {
        itemsByParentId[parentId ?? 0] = [];
      }
      itemsByParentId[parentId]!.add(
        KanbanItem(
          id: row.indicatorToMoId ?? 0,
          pid: parentId ?? 0,
          title: row.name ?? 'Без названия',
          order: row.order ?? 0,
        ),
      );
    }

    final columns = itemsByParentId.entries.map((entry) {
      final items = entry.value..sort((a, b) => a.order.compareTo(b.order));
      return KanbanColumn(
        id: entry.key,
        title: 'Колонка ${entry.key}',
        items: items,
      );
    }).toList();

    columns.sort((a, b) => a.id.compareTo(b.id));

    emit(KanbanState(columns));
  }

  void _moveItem({
    required int itemId,
    required int fromColumnId,
    required int toColumnId,
    required int? targetIndex,
    required Emitter<KanbanState> emit,
  }) {
    final columns = List<KanbanColumn>.from(state.columns);

    KanbanItem? movedItem;
    KanbanColumn? fromColumn;
    int? oldItemIndex;

    for (final column in columns) {
      final itemIndex = column.items.indexWhere((item) => item.id == itemId);
      if (itemIndex != -1) {
        movedItem = column.items[itemIndex];
        fromColumn = column;
        oldItemIndex = itemIndex;
        break;
      }
    }

    if (movedItem == null || fromColumn == null) return;

    final toColumnIndex = columns.indexWhere((c) => c.id == toColumnId);
    if (toColumnIndex == -1) return;

    final toColumn = columns[toColumnIndex];

    final updatedFromItems = List<KanbanItem>.from(fromColumn.items)
      ..removeWhere((item) => item.id == itemId);

    final updatedFromColumn = KanbanColumn(
      id: fromColumn.id,
      title: fromColumn.title,
      items: updatedFromItems,
    );

    final updatedToItems = List<KanbanItem>.from(toColumn.items);
    final insertedItem = movedItem.copyWith(pid: toColumnId);

    int finalIndex;
    if (targetIndex != null && targetIndex <= updatedToItems.length) {
      finalIndex = targetIndex;
    } else {
      finalIndex = updatedToItems.length;
    }

    if (fromColumnId == toColumnId && oldItemIndex! < finalIndex) {
      finalIndex--;
    }

    updatedToItems.remove(insertedItem);
    updatedToItems.insert(finalIndex, insertedItem);

    final updatedToColumn = KanbanColumn(
      id: toColumn.id,
      title: toColumn.title,
      items: updatedToItems,
    );

    columns[columns.indexWhere((c) => c.id == fromColumnId)] =
        updatedFromColumn;
    columns[toColumnIndex] = updatedToColumn;

    emit(KanbanState(columns));

    ApiService().saveIndicatorInstanceField(toColumnId, finalIndex, itemId);
  }

  void _onItemMoved(ItemMoved event, Emitter<KanbanState> emit) {
    _moveItem(
      itemId: event.itemId,
      fromColumnId: event.fromColumnId,
      toColumnId: event.toColumnId,
      targetIndex: event.targetIndex,
      emit: emit,
    );
  }

  void _onColumnMoved(ColumnMoved event, Emitter<KanbanState> emit) {
    final columns = List<KanbanColumn>.from(state.columns);
    final columnIndex = columns.indexWhere((c) => c.id == event.columnId);

    if (columnIndex != -1) {
      final column = columns.removeAt(columnIndex);
      columns.insert(event.newIndex, column);
      emit(KanbanState(columns));
    }
  }

  void _onItemMovedWithinColumn(
      ItemMovedWithinColumn event, Emitter<KanbanState> emit) {
    _moveItem(
      itemId: event.itemId,
      fromColumnId: event.columnId,
      toColumnId: event.columnId,
      targetIndex: event.newIndex,
      emit: emit,
    );
  }
}
