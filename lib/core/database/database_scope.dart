import 'package:material_ui/material_ui.dart';

import 'pocket_database.dart';

class DatabaseScope extends InheritedWidget {
  const DatabaseScope({
    super.key,
    required this.database,
    required super.child,
  });

  final PocketDatabase database;

  static PocketDatabase of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DatabaseScope>()!.database;

  @override
  bool updateShouldNotify(DatabaseScope oldWidget) =>
      database != oldWidget.database;
}
