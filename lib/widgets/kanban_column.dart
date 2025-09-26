import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kanban_project/models/column.dart';
import 'package:kanban_project/widgets/bloc/bloc.dart';
import 'package:kanban_project/widgets/column_drag_target.dart';

class KanbanColumnWidget extends StatelessWidget {
  final KanbanColumn column;
  final int columnIndex;

  const KanbanColumnWidget({
    super.key,
    required this.column,
    required this.columnIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: LongPressDraggable<KanbanColumn>(
          data: column,
          feedback: Material(
            elevation: 8,
            child: Container(
              width: 300,
              height: 400,
              decoration: BoxDecoration(
                color: Color(0xFF666666),
                borderRadius: BorderRadius.circular(8),
              ),
              child: _ColumnContent(column: column, enableDrag: false),
            ),
          ),
          childWhenDragging: Opacity(
            opacity: 0.5,
            child: _ColumnContent(column: column, enableDrag: false),
          ),
          child: DragTarget<KanbanColumn>(
            builder: (context, candidateData, rejectedData) {
              return _ColumnContent(column: column, enableDrag: true);
            },
            onAcceptWithDetails: (draggedColumn) {
              if (draggedColumn.data.id != column.id) {
                final state = context.read<KanbanBloc>().state;
                final currentIndex =
                    state.columns.indexWhere((c) => c.id == column.id);
                context.read<KanbanBloc>().add(ColumnMoved(
                      columnId: draggedColumn.data.id,
                      newIndex: currentIndex,
                    ));
              }
            },
          ),
        ),
      ),
    );
  }
}

class _ColumnContent extends StatefulWidget {
  final KanbanColumn column;
  final bool enableDrag;

  const _ColumnContent({required this.column, required this.enableDrag});

  @override
  State<_ColumnContent> createState() => _ColumnContentState();
}

class _ColumnContentState extends State<_ColumnContent> {
  int? _hoverIndex;
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      constraints: BoxConstraints(
        minHeight: 400,
        maxHeight: MediaQuery.of(context).size.height - 16,
      ),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 8, 2, 36),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              widget.column.title,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ColumnDragTarget(
              column: widget.column,
              enableDrag: widget.enableDrag,
              onHoverIndexChanged: (index) {
                setState(() {
                  _hoverIndex = index;
                });
              },
              onDraggingStateChanged: (isDragging) {
                setState(() {
                  _isDragging = isDragging;
                });
              },
              hoverIndex: _hoverIndex,
              isDragging: _isDragging,
            ),
          ),
        ],
      ),
    );
  }
}
