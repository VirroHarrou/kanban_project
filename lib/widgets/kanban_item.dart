import 'package:flutter/material.dart';
import 'package:kanban_project/models/item.dart';

class KanbanItemWidget extends StatelessWidget {
  final KanbanItem item;
  final String columnId;
  final int index;
  final bool enableDrag;

  const KanbanItemWidget({
    super.key,
    required this.item,
    required this.columnId,
    required this.index,
    required this.enableDrag,
  });

  @override
  Widget build(BuildContext context) {
    if (!enableDrag) {
      return _ItemContent(item: item);
    }

    return LongPressDraggable<KanbanItem>(
      data: item,
      feedback: Material(
        elevation: 4,
        child: Container(
          width: 280,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.deepPurple[900],
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Text(item.title),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _ItemContent(item: item),
      ),
      child: _ItemContent(item: item),
    );
  }
}

class _ItemContent extends StatelessWidget {
  final KanbanItem item;

  const _ItemContent({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.deepPurple[900],
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Text(item.title),
    );
  }
}
