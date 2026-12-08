import 'package:flutter/material.dart';

/// Avisa de la pestaña que ocupa más de media pantalla: al deslizar cambia a
/// mitad del recorrido, no al terminar la animación como `TabController.index`.
void listenShownTab(TabController controller, ValueChanged<int> onChanged) {
  var shown = controller.index;
  controller.animation!.addListener(() {
    final tab = controller.animation!.value.round();
    if (tab == shown) return;
    shown = tab;
    onChanged(tab);
  });
}
