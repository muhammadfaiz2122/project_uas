import 'dart:convert';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';

void main() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  final dbPath = await getDatabasesPath();
  final path = join(dbPath, 'makeup_store.db');
  
  final db = await openDatabase(
    path,
    version: 2,
  );
  
  try {
    final List<Map<String, dynamic>> maps = await db.query('local_products');
    print('Local products count: ${maps.length}');
    for (var map in maps) {
      print('Product: ${map['title']}');
    }
  } catch (e) {
    print('Error: $e');
  }
}
