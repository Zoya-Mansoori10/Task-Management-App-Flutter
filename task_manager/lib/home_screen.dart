import 'package:flutter/material.dart';
// import 'package:flutter/foundation.dart';
import 'package:task_manager/login_screen.dart';
import 'package:task_manager/model/task_model.dart';
import 'package:task_manager/services/auth_services.dart';
import 'package:task_manager/services/database_sevices.dart';
import 'package:task_manager/widgets/completed_widget.dart';
import 'package:task_manager/widgets/pending_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
int _buttonIndex = 0;
final _widgets =[
  // pending Task Widget
PendingWidget(),
// Completed Task Widget
CompletedWidget(),
];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 140, 159, 180),
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 89, 104, 121),
        foregroundColor: Colors.white,
        title: Text("Task Manager"),
        actions: [
          IconButton(onPressed: ()async{
            await AuthServices().signOut();
            Navigator.pushReplacement(context,
             MaterialPageRoute(builder: (context) => LoginScreen()));
          }, 
          icon: Icon(Icons.exit_to_app),)
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: (){
                    setState(() {
                      _buttonIndex = 0;
                    });
                  },
                  child: Container(
                    height: 50,
                    width: MediaQuery.of(context).size.width / 2.2,
                    decoration: BoxDecoration(
                      color: _buttonIndex == 0 ? Colors.indigo : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        "Pending",
                        style: TextStyle(
                          fontSize: _buttonIndex == 0 ? 16 : 14,
                          fontWeight: FontWeight.w500,
                          color:
                          _buttonIndex == 0 ? Colors.white : Colors.black38, 
                        ),
                      ),
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: (){
                    setState(() {
                      _buttonIndex = 1;
                    });
                  },
                  child: Container(
                    height: 50,
                    width: MediaQuery.of(context).size.width / 2.2,
                    decoration: BoxDecoration(
                      color: _buttonIndex == 1 ? Colors.indigo : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        "Completed",
                        style: TextStyle(
                          fontSize: _buttonIndex == 1 ? 16 : 14,
                          fontWeight: FontWeight.w500,
                          color:
                          _buttonIndex == 1 ? Colors.white : Colors.black38, 
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
            SizedBox(height: 30),
            _widgets[_buttonIndex],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
      child: Icon(Icons.add),
        onPressed: (){
           _showTaskDialog(context);
        },), 
    );
  }

void _showTaskDialog(BuildContext context, {Task? task}){
  final TextEditingController _titleController = TextEditingController(text: task?.title);
  final TextEditingController _descriptionController = TextEditingController(text: task?.description);
  final DatabaseSevice _databaseService = DatabaseSevice();

  showDialog(
    context: context, 
  builder: (context){
    return AlertDialog(
      backgroundColor: Colors.white,
      title: Text(task == null ? "Add Task" : "Edit Task",
      style: TextStyle(
        fontWeight: FontWeight.w500,
      ),
      ),
      content: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width,
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10),
          TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
                ),
            ],
          )
        ),
      ),
      actions: [
        TextButton(onPressed: (){
          Navigator.pop(context);
        }, child: Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
          onPressed: () async{
            if ( task == null){
              await _databaseService.addTodoTask(_titleController.text, _descriptionController.text);
            }else{
              await _databaseService.updateTask(task.id, _titleController.text, _descriptionController.text);
            }
            Navigator.pop(context);
          }, child: Text(task == null ? "Add" : "Update"),),
      ],
    );
  },
  ); 
}

}