import 'package:flutter/material.dart';
import 'package:trina_grid/trina_grid.dart';
import 'package:trina_grid/src/ui/trina_column_index.dart';

import '../helper/platform_helper.dart';
import 'ui.dart';

class TrinaColumnIndexBody extends TrinaStatefulWidget {
  final TrinaGridStateManager stateManager;

  const TrinaColumnIndexBody(
      this.stateManager, {
        super.key,
      });

  @override
  TrinaColumnIndexBodyState createState() => TrinaColumnIndexBodyState();
}

class TrinaColumnIndexBodyState extends TrinaStateWithChange<TrinaColumnIndexBody> {
  List<TrinaColumn> _columns = [];

  List<TrinaRow> _rows = [];

  late final ScrollController _verticalScroll;

  // late final ScrollController _horizontalScroll;

  @override
  TrinaGridStateManager get stateManager => widget.stateManager;

  @override
  void initState() {
    super.initState();

    // Només s'afegeix al grup de scroll vertical per moure's amb el cos.
    // No s'ha de registrar com a bodyRowsVertical: aquest controlador ha de ser
    // el de TrinaBodyRows, que és el que fa servir el càlcul del scroll amb
    // teclat (moveScrollByRow) per saber l'alçada real visible.
    _verticalScroll = stateManager.scroll.vertical!.addAndGet();

    updateState(TrinaNotifierEventForceUpdate.instance);
  }

  @override
  void dispose() {
    _verticalScroll.dispose();

    // _horizontalScroll.dispose();

    super.dispose();
  }

  @override
  void updateState(TrinaNotifierEvent event) {
    forceUpdate();

    _columns = _getColumns();

    _rows = stateManager.refRows;
  }

  List<TrinaColumn> _getColumns() {
    return stateManager.showFrozenColumn == true
        ? stateManager.bodyColumns
        : stateManager.columns;
  }

  @override
  Widget build(BuildContext context) {
    final style = stateManager.style;

    return Column(
      children: [
        Expanded(child: _buildList(style)),
        // Mateixa franja que la barra de scroll horitzontal del cos (igual que
        // TrinaLeftFrozenRows). Totes les llistes del grup de scroll vertical
        // han de tenir el mateix maxScrollExtent; si no, en arribar al final
        // aquesta llista rebota i arrossega el cos amunt.
        if (stateManager.configuration.scrollbar.showHorizontal)
          SizedBox(
            height: stateManager.configuration.scrollbar.effectiveThickness,
          ),
      ],
    );
  }

  Widget _buildList(TrinaGridStyleConfig style) {
    return ListView.builder(
      controller: _verticalScroll,
      scrollDirection: Axis.vertical,
      physics: const ClampingScrollPhysics(),
      itemCount: _rows.length,
      itemExtent: stateManager.rowTotalHeight,
      itemBuilder: (ctx, i) {
        var index = "${i+1}";

        bool isRowFocused = false;
        var ccp = stateManager.currentCellPosition;
        Color? color;
        if (ccp != null && ccp.rowIdx == i){
          isRowFocused = true;
          color = style.activatedColor;
        }

        Widget widget = Center(
          child: Text(index, style: TextStyle(
            fontWeight: isRowFocused ? FontWeight.bold : FontWeight.normal,
          )),
        );


        var row = stateManager.refRows[i];

        if (row.syncState == TrinaRowSyncState.pending) {
          return Tooltip(
            message: row.syncOperation == TrinaRowSyncOperation.delete
                ? "Pendent d'esborrar"
                : "Pendent de guardar",
            child: Icon(
              row.syncOperation == TrinaRowSyncOperation.delete
                  ? Icons.delete_outline
                  : Icons.schedule,
              size: 16,
              color: Colors.grey,
            ),
          );
        }
        else if (row.syncState == TrinaRowSyncState.sending) {
          return const Center(
            child: SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        else if (row.syncState == TrinaRowSyncState.error) {
          return Tooltip(
            message: row.errorState.msgError,
            child: const Icon(Icons.error_outline, color: Colors.red,),
          );
        }
        else if (row.isLoading) {
          return const Center(
            child: Padding(
                padding: EdgeInsets.all(4.0),
                child: CircularProgressIndicator()
            ),
          );
        }
        else if (row.errorState.error) {
          return Tooltip(
            message: row.errorState.msgError,
            child: const Icon(Icons.error_outline, color: Colors.red,),
          );
        }
        else if (stateManager.createColumnIndex != null){
          var w = stateManager.createColumnIndex!(i, stateManager);
          if (w != null){
            widget = w;
          }
        }

        return DecoratedBox(
          decoration: BoxDecoration(
            color: null,
            border: style.enableCellBorderVertical ? BorderDirectional(
                end: BorderSide(
                  color: style.borderColor,
                  width: 1.0,
                ),
                bottom: BorderSide(
                  width: TrinaGridSettings.cellVerticalBorderWidth ,
                  color: style.borderColor,
                )
            ) : null,
          ),
          child: Container(
            color: color,
            child: widget,
          ),
        );
      },
    );
  }

}