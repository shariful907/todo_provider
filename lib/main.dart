import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:msh_checkbox/msh_checkbox.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Model/todo_model.dart';
import 'provider/todo_provider.dart';


void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => TodoProvider())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  ///Date Time
  String currentTime = "";
  late Timer timer;
  
  String dayName = "";
  String restDate = "";
  String timeHour = "";

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _updateTime();

    timer = Timer.periodic(const Duration(seconds: 1),(timer){
      _updateTime();
    });

    Future.microtask((){
      context.read<TodoProvider>().loadTodos();
    });
  }


  void _updateTime(){
    final now =DateTime.now();

    

    setState(() {
      restDate = DateFormat('dd MMMM yyyy \n').format(now);
      dayName = DateFormat('EEEE\n').format(now);
      timeHour = DateFormat('hh:mm:ss a').format(now);

    });
  }

  @override
  void dispose(){
    timer.cancel();
    super.dispose();
  }

  ///TextController variable
  final _textController = TextEditingController(

  );

  ///Dialogbox function
  Future<void> _showDialog() async{
    return showDialog(
        context: context,
        builder: (context){
          return AlertDialog(
           title: Text("Add To Do List"),
            content: TextField(
              controller: _textController,
              decoration: InputDecoration(
                  hintText: "Write Text"
              ),
            ),
            
            actions: [
              TextButton(
                  onPressed: (){
                    Navigator.pop(context);
                  },
                  child: const Text("Cancel")
              ),
              TextButton(
                  onPressed: (){
                    if(_textController.text.isEmpty){
                      return;
                    }
                    context.read<TodoProvider>().addTodoList(new Todo_Model(title: _textController.text, isCompleted: false));
                    _textController.clear();
                    Navigator.pop(context);
                  },
                  child: const Text("Submit")
              )
            ],

          );
        });
  }



  @override
  Widget build(BuildContext context) {

    final provider = Provider.of<TodoProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Color(0xff622CA7),
                  borderRadius: BorderRadius.only(
                    bottomRight: Radius.circular(40),
                    bottomLeft: Radius.circular(40),
                  ),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        "To Do List",
                        style: TextStyle(
                          fontSize: 40,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      ///Date Time
                      SizedBox(height: 20,),
                      RichText(
                        textAlign: TextAlign.center,
                          text: TextSpan(
                            children:[

                              TextSpan(
                                text: restDate,
                                style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 20
                                )
                              ),

                              TextSpan(
                                  text: dayName,
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.yellow,
                                      fontWeight: FontWeight.bold
                                  ),
                              ),

                              TextSpan(
                                text: timeHour,
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white
                                )
                              )
                            ]
                        )
                      )

                    ],
                  ),
                ),
              ),
            ),
            Expanded(
                flex: 4,
                child: ListView.builder(
                  itemCount: provider.allTodoList.length,
                    itemBuilder: (context, itemIndex){
                      return ListTile(
                        onTap: (){
                          provider.todoStatusChange(provider.allTodoList[itemIndex]);
                        },
                        leading: MSHCheckbox(
                            size: 30,
                            value: provider.allTodoList[itemIndex].isCompleted,
                            colorConfig: MSHColorConfig.fromCheckedUncheckedDisabled(
                              checkedColor: Colors.blue,
                            ),
                          style: MSHCheckboxStyle.stroke,
                          onChanged: (selected){
                              provider.todoStatusChange(provider.allTodoList[itemIndex]);
                          },
                        ),

                        title: Text(provider.allTodoList[itemIndex].title,
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          decoration:
                            provider.allTodoList[itemIndex].isCompleted == true ?TextDecoration.lineThrough : null
                          ),
                        ),

                        trailing: IconButton(
                            onPressed: (){
                              provider.removeTodoList(
                                  provider.allTodoList[itemIndex]
                              );
                            },
                            icon: Icon(Icons.delete)
                        ),
                      );
                    }
                )
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xff622CA7),
          onPressed: (){
          _showDialog();
          },
        child: Icon(Icons.add,color: Colors.white,),
      ),
    );
  }
}
