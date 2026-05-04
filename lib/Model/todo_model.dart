class Todo_Model{

  ///variable
  String title;
  bool isCompleted;


  /// create Constructor
  Todo_Model ({required this.title, required this.isCompleted});


  ///Create Function (jeta diye todo change korbo)
   void toggleCompleted(){
     isCompleted = !isCompleted;

   }
}