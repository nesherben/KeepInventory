import 'package:flutter/material.dart';

import 'app_side_rail.dart';
import 'drawer_swipe.dart';

/// Pantalla sencilla de la app: título, menú lateral y contenido.
class MainScaffold extends StatefulWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  const MainScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
  });

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return DrawerSwipe(
      scaffoldKey: _scaffoldKey,
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          title: Text(widget.title),
          elevation: 0,
          actions: widget.actions,
        ),
        drawer: appDrawer(context),
        body: widget.body,
        floatingActionButton: widget.floatingActionButton,
      ),
    );
  }
}
