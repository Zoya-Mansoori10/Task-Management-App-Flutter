import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:task_manager/model/task_model.dart';

class DatabaseSevice {
  final CollectionReference taskCollection= 
  FirebaseFirestore.instance.collection("tasks");

  User? user= FirebaseAuth.instance.currentUser;

// Add Todo Task 
  Future<DocumentReference> addTodoTask(
    String title, String description)async{
    return await taskCollection.add({
     'uid' : user!.uid,
     'title' : title,
     'description': description,
     'completed': false,
     'createdAt': FieldValue.serverTimestamp(),
    });
  }

// Updated Todo Task
Future<void> updateTask(String id, String title, String description)async{
  final updatetaskCollection = 
    FirebaseFirestore.instance.collection("tasks").doc(id);
  return await updatetaskCollection.update({
    'title': title,
    'description':  description,
  });
}

// Update task status
Future<void> updateTaskStatus(String id, bool completed)async{
  return await taskCollection.doc(id).update({'completed': completed});
}

// delete todo task
Future<void> deleteTodoTask(String id) async {
  return await taskCollection.doc(id).delete();
}

//  Get Pending Tasks
Stream<List<Task>> get tasks{
  return taskCollection.where('uid', isEqualTo: user!.uid).where('completed', isEqualTo: 
  false).snapshots().map(_taskListFromSnapshot);
}

// Get Completed Tasks
Stream<List<Task>> get completedtasks{
  return taskCollection.where('uid', isEqualTo: user!.uid).where('completed', isEqualTo: 
  true).snapshots().map(_taskListFromSnapshot);
}

List<Task> _taskListFromSnapshot(QuerySnapshot snapshots){
  return snapshots.docs.map((doc){
    return Task(id: doc.id,
     title: doc['title'] ?? '',
    description: doc['description'] ?? '',
    completed: doc['completed'] ?? false,
     timestamp: doc['createdAt'] ?? '');
  }).toList();
}

}