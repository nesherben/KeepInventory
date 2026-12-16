import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Fila de columnas del mismo ancho que acaban a la misma altura: mide cada
/// una con su altura natural y vuelve a colocarlas todas con la de la más
/// alta. A diferencia de `IntrinsicHeight`, admite hijos con `LayoutBuilder`.
///
/// Cada hijo recibe primero una altura sin límite y luego una fija; para
/// repartir el hueco dentro de una columna, usa [StretchColumn].
class EqualHeightRow extends MultiChildRenderObjectWidget {
  const EqualHeightRow({super.key, required super.children, this.gap = 0});

  /// Separación entre columnas.
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderEqualHeightRow(gap);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderEqualHeightRow renderObject,
  ) {
    renderObject.gap = gap;
  }
}

class _EqualHeightParentData extends ContainerBoxParentData<RenderBox> {}

class RenderEqualHeightRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EqualHeightParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EqualHeightParentData> {
  RenderEqualHeightRow(this._gap);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EqualHeightParentData) {
      child.parentData = _EqualHeightParentData();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final count = childCount;
    if (count == 0) {
      size = constraints.constrain(Size(width, 0));
      return;
    }
    final childWidth = math.max(0.0, (width - _gap * (count - 1)) / count);

    // 1.ª pasada: altura natural de cada columna
    var height = 0.0;
    var child = firstChild;
    while (child != null) {
      child.layout(
        BoxConstraints.tightFor(width: childWidth),
        parentUsesSize: true,
      );
      height = math.max(height, child.size.height);
      child = childAfter(child);
    }

    // 2.ª pasada: todas con la altura de la más alta
    var x = 0.0;
    child = firstChild;
    while (child != null) {
      child.layout(
        BoxConstraints.tightFor(width: childWidth, height: height),
        parentUsesSize: true,
      );
      (child.parentData! as _EqualHeightParentData).offset = Offset(x, 0);
      x += childWidth + _gap;
      child = childAfter(child);
    }
    size = constraints.constrain(Size(width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Columna para [EqualHeightRow]: con su altura natural se apila sin más;
/// con una altura fija mayor, el hijo [grow] crece para llenarla o, si no hay,
/// el hueco se reparte entre los bloques para que el último acabe abajo.
class StretchColumn extends StatelessWidget {
  const StretchColumn({super.key, required this.children, this.grow});

  final List<Widget> children;

  /// Índice del hijo que crece; null = repartir el hueco entre ellos.
  final int? grow;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (!box.hasBoundedHeight) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: grow == null && children.length > 1
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++)
            i == grow ? Expanded(child: children[i]) : children[i],
        ],
      );
    },
  );
}
