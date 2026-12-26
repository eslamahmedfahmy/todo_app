import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:todo_app/shared/cubit/cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  tearDownAll(() async {
    final file = File('todo.db');
    if (file.existsSync()) await file.delete();
  });

  test('a title with quotes is stored as written', () async {
    final cubit = AppCubit();
    cubit.createDataBase();
    for (var i = 0; i < 100 && !cubit.isDatabaseReady; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(cubit.isDatabaseReady, isTrue);

    await cubit.insertToDataBase(
      title: 'Ali\'s "quote"',
      time: '10:00',
      date: 'Dec 26',
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(cubit.newTasks.map((task) => task['title']), contains('Ali\'s "quote"'));
  });
}
