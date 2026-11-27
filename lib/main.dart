
import 'package:flamingo/data/database/app_database.dart';
import 'package:flutter/material.dart';
import 'app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
   
  await AppDatabase.instance.database;
  runApp(const FlamingoApp());
}
