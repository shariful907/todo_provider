import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Model/todo_model.dart';

class TodoProvider extends ChangeNotifier{

  final List<Todo_Model> _todoList =[];

  List<Todo_Model> get allTodoList => _todoList;


  ///Create Function
  void addTodoList (Todo_Model todoModel){
    _todoList.add(todoModel);
    saveTodos();
    notifyListeners();
  }


  void removeTodoList(Todo_Model todoModel){
    final index = _todoList.indexOf(todoModel);
    _todoList.removeAt(index);
    saveTodos();
    notifyListeners();
  }


  ///check uncheck /status change
   void todoStatusChange(Todo_Model todoModel){
    final index = _todoList.indexOf(todoModel);
    _todoList[index].toggleCompleted();
    saveTodos();
    notifyListeners();
   }


   ///Save Function
  Future<void> saveTodos()async{
    final prefs = await SharedPreferences.getInstance();

    List<Map<String, dynamic>> data =
    _todoList.map((e) => {
      "title": e.title,
      "isCompleted": e.isCompleted,
    }).toList();

    prefs.setString("todos", jsonEncode(data));
  }


  ///LoadFunction
  Future<void> loadTodos ()async{
    final prefs = await SharedPreferences.getInstance();

    final String? data = prefs.getString("todos");

    if(data != null){
      List decode = jsonDecode(data);

      _todoList.clear();

      _todoList.addAll(decode.map((e){
        return Todo_Model(
            title: e["title"],
            isCompleted: e["isCompleted"],
        );
      }).toList());
      notifyListeners();
    }
  }

}


