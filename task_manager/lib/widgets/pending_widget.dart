import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
// ignore: unnecessary_import
import 'package:flutter/foundation.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:task_manager/model/task_model.dart';
import 'package:task_manager/services/database_sevices.dart';

class PendingWidget extends StatefulWidget {
  const PendingWidget({super.key});

  @override
  State<PendingWidget> createState() => _PendingWidgetState();
}

class _PendingWidgetState extends State<PendingWidget> {
  User? user = FirebaseAuth.instance.currentUser;
  late String uid;

   final DatabaseSevice _databaseSevice = DatabaseSevice();

   @override
   void initState(){
    //todo: implement initstate
    super.initState();
    uid = FirebaseAuth.instance.currentUser!.uid;
   }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Task>>(
      stream: _databaseSevice.tasks,
      builder: (context, snapshot) {
        if(snapshot.hasData){
          List<Task> tasks = snapshot.data!;
          return ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(

            ),
            itemCount: tasks.length,
            itemBuilder: (context, index){
              Task task = tasks[index];
              final DateTime dt = task.timestamp.toDate();
              return Container(
                margin: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Slidable(
                  key: ValueKey(task.id),
                  endActionPane: ActionPane(
                    motion: DrawerMotion(),
                   children: [
                    SlidableAction(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      icon: Icons.done,
                      label: "Mark",
                      onPressed: (context){
                        _databaseSevice.updateTaskStatus(task.id, true);
                      })
                   ],),
                    startActionPane: ActionPane(motion: DrawerMotion(),
                   children: [
                     SlidableAction(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.white,
                      icon: Icons.edit,
                      label: "Edit",
                      onPressed: (context){
                        _showTaskDialog(context, task: task);
                      }),
                       SlidableAction(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      icon: Icons.done,
                      label: "Delete",
                      onPressed: (context) async{
                        await _databaseSevice.deleteTodoTask(task.id);
                      })
                   ],),
                  child: ListTile(
                    title: Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                      ),
                      ),
                      subtitle: Text(
                      task.description,
                      ),
                      trailing: Text('${dt.day}/${dt.month}/${dt.year}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),),
                  ),
                ),
              );
            },
          );
        }else{
          return Center(child: CircularProgressIndicator(color: Colors.white));
        }
      },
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