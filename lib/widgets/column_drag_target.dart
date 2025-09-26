import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kanban_project/models/column.dart';
import 'package:kanban_project/models/item.dart';
import 'package:kanban_project/widgets/bloc/bloc.dart';
import 'package:kanban_project/widgets/kanban_item.dart';
import 'package:kanban_project/widgets/placeholder.dart';

class ColumnDragTarget extends StatefulWidget {
  final KanbanColumn column;
  final bool enableDrag;
  final Function(int?) onHoverIndexChanged;
  final Function(bool) onDraggingStateChanged;
  final int? hoverIndex;
  final bool isDragging;

  const ColumnDragTarget({
    super.key,
    required this.column,
    required this.enableDrag,
    required this.onHoverIndexChanged,
    required this.onDraggingStateChanged,
    required this.hoverIndex,
    required this.isDragging,
  });

  @override
  State<ColumnDragTarget> createState() => _ColumnDragTargetState();
}

class _ColumnDragTargetState extends State<ColumnDragTarget> {
  @override
  Widget build(BuildContext context) {
    return DragTarget<KanbanItem>(
      builder: (context, candidateData, rejectedData) {
        final bool isActive = candidateData.isNotEmpty;

        return Stack(
          children: [
            ListView(
              shrinkWrap: true,
              children: [
                for (int index = 0;
                    index <= widget.column.items.length;
                    index++)
                  _buildItemWithIndicator(
                    context: context,
                    index: index,
                    isActive: isActive,
                  ),
              ],
            ),
          ],
        );
      },
      onWillAcceptWithDetails: (details) {
        widget.onDraggingStateChanged(true);
        _updateHoverIndex(details.offset);
        return true;
      },
      onMove: (details) {
        _updateHoverIndex(details.offset);
      },
      onLeave: (data) {
        widget.onDraggingStateChanged(false);
        widget.onHoverIndexChanged(null);
      },
      onAcceptWithDetails: (details) {
        final item = details.data;
        widget.onDraggingStateChanged(false);
        widget.onHoverIndexChanged(null);

        if (item.pid != widget.column.id) {
          context.read<KanbanBloc>().add(ItemMoved(
                fromColumnId: item.pid,
                toColumnId: widget.column.id,
                itemId: item.id,
                targetIndex: widget.hoverIndex,
              ));
        } else {
          context.read<KanbanBloc>().add(ItemMovedWithinColumn(
                columnId: widget.column.id,
                itemId: item.id,
                newIndex: widget.hoverIndex ?? widget.column.items.length,
              ));
        }
      },
    );
  }

  void _updateHoverIndex(Offset globalOffset) {
    final RenderBox box = context.findRenderObject() as RenderBox;
    final localOffset = box.globalToLocal(globalOffset);

    final itemHeight = 60.0;
    double cumulativeHeight = 0.0;
    int newIndex = 0;

    if (localOffset.dy < cumulativeHeight + itemHeight / 2) {
      newIndex = 0;
    } else {
      cumulativeHeight += itemHeight;

      for (int i = 0; i < widget.column.items.length; i++) {
        if (localOffset.dy >= cumulativeHeight - itemHeight / 2 &&
            localOffset.dy < cumulativeHeight + itemHeight / 2) {
          newIndex = i + 1;
          break;
        }
        cumulativeHeight += itemHeight;
      }

      if (newIndex == 0 &&
          localOffset.dy >= cumulativeHeight - itemHeight / 2) {
        newIndex = widget.column.items.length;
      }
    }

    if (widget.hoverIndex != newIndex) {
      widget.onHoverIndexChanged(newIndex);
    }
  }

  Widget _buildItemWithIndicator({
    required BuildContext context,
    required int index,
    required bool isActive,
  }) {
    final bool showIndicator = isActive && widget.hoverIndex == index;

    return Column(
      children: [
        if (showIndicator)
          PlaceholderIndicator(
            text: "Ваш элемент будет помещен сюда",
          ),
        if (index < widget.column.items.length)
          KanbanItemWidget(
            key: Key(
                '${widget.column.id}_${widget.column.items[index].id}_$index'),
            item: widget.column.items[index],
            columnId: widget.column.id.toString(),
            index: index,
            enableDrag: widget.enableDrag,
          ),
      ],
    );
  }
}
