import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite/sqflite.dart';
import 'package:todo_app/modules/archive_tasks/archive_tasks_screen.dart';
import 'package:todo_app/modules/done_tasks/done_tasks_screen.dart';
import 'package:todo_app/modules/new_tasks/new_tasks_screen.dart';
import 'package:todo_app/shared/cubit/states.dart';

class AppCubit extends Cubit<AppStates>{
  AppCubit():super(AppInitialState());
  static AppCubit get(BuildContext context)=>BlocProvider.of(context);
  List<Map> newTasks=[];
  List<Map> doneTasks=[];
  List<Map> archivedTasks=[];

  int currentIndex = 0;
  List<Widget> screens = [
    NewTasks(),
    DoneTasks(),
    ArchiveTasks(),
  ];
  List<String> title = [
    'New Tasks',
    'Done Tasks',
    'Archive Tasks',
  ];
  bool isBottomShow = false;

  void changeIndex(int index){
    currentIndex=index;
    emit(AppChangeBottomNavBare());
  }

  void changeBottomShow({
    required bool isShow,
  }){
    isBottomShow=isShow;
    emit(AppChangeBottomSheetState());
  }



  late Database database;

  /// False until the database has finished opening, so a fast tap on the
  /// floating button cannot hit an uninitialised handle.
  bool isDatabaseReady = false;

  void createDataBase() {
    openDatabase(
      'todo.db',
      version: 1,
      onCreate: (database, version) {
        debugPrint('Database is created');
        database.execute(
            'CREATE TABLE tasks (id INTEGER PRIMARY KEY,title TEXt,date TEXT,time TEXT, status TEXT)')
            .then((value) {
          debugPrint('table is created');
        }).catchError((er) {
          debugPrint('Error when Creating Table ${er.toString()}');
        });
      },
      onOpen: (database) {
        getDataFromDatabase(database);
        debugPrint('Database is opened');
      },
    ).then((value) {
      database = value;
      isDatabaseReady = true;
      emit(AppCreateDatabaseState());
    });
  }

  Future<void> insertToDataBase({
    required String title,
    required String time,
    required String date,
  }) async {
    if (!isDatabaseReady) return;
    // Bound values, not string interpolation: a title with a quote in it used
    // to break the INSERT (and any title could rewrite the statement).
    await database.transaction((txn) async {
      await txn.insert('tasks', {
        'title': title,
        'date': date,
        'time': time,
        'status': 'new',
      });
    });
    emit(AppInsertDatabaseState());
    getDataFromDatabase(database);
  }

  void getDataFromDatabase(Database database){
    newTasks=[];
    doneTasks=[];
    archivedTasks=[];
    emit(AppGetDatabaseLoadingState());
    database.rawQuery('SELECT * FROM tasks').then((value){
      for (final element in value) {
        if(element['status']=='new'){
          newTasks.add(element);
        }else if(element['status']=='done'){
          doneTasks.add(element);
        }else{
          archivedTasks.add(element);
        }
      }
      emit(AppGetDatabaseState());
    }).catchError((er) {
      debugPrint('Error in Get From Database ${er.toString()}');
    });
  }

  void updateDate({
    required String status,
    required int id,
  })
  {
    database.rawUpdate('UPDATE tasks SET status = ? WHERE id = ?',
      [status,id],
    ).then((value){
      getDataFromDatabase(database);
    });

  }

  void deleteData({
    required int id,
  }){
    database.rawDelete('DELETE FROM tasks WHERE id = ?',[id]).then((value){
      getDataFromDatabase(database);

    });
  }

}