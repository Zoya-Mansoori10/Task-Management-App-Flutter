import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
// ignore: unnecessary_import
import 'package:flutter/foundation.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:task_manager/model/task_model.dart';
import 'package:task_manager/services/database_sevices.dart';

class CompletedWidget extends StatefulWidget {
  const CompletedWidget({super.key});

  @override
  State<CompletedWidget> createState() => _CompletedWidgetState();
}

class _CompletedWidgetState extends State<CompletedWidget> {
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
      stream: _databaseSevice.completedtasks,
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
                  color: Colors.white54,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Slidable(
                  key: ValueKey(task.id),
                  endActionPane: ActionPane(
                    motion: DrawerMotion(),
                   children: [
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
                        decoration: TextDecoration.lineThrough,
                      ),
                      ),
                      subtitle: Text(
                      task.description,
                      style: TextStyle(
                        decoration: TextDecoration.lineThrough,
                      ),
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

 
}