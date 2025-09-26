import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kanban_project/widgets/bloc/bloc.dart';
import 'package:kanban_project/widgets/kanban_column.dart';

class KanbanBoard extends StatelessWidget {
  const KanbanBoard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => KanbanBloc()..add(LoadColumns()),
      child: Scaffold(
        backgroundColor: Color(0xff363636),
        appBar: AppBar(
          title: Text('Kanban Board'),
          backgroundColor: Color(0xFF3D3C3C),
        ),
        body: BlocBuilder<KanbanBloc, KanbanState>(
          builder: (context, state) {
            return SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: SizedBox(
                height: MediaQuery.of(context).size.height -
                    Scaffold.of(context).appBarMaxHeight! -
                    MediaQuery.of(context).padding.top,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < state.columns.length; i++)
                      KanbanColumnWidget(
                        key: Key(state.columns[i].id.toString()),
                        column: state.columns[i],
                        columnIndex: i,
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
