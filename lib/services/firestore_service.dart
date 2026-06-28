import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final CollectionReference tasks =
      FirebaseFirestore.instance.collection('tasks');

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  Future<void> addTask(
    String title,
    String description,
    String priority,
    DateTime dueDate,
  ) {
    return tasks.add({
      'title': title,
      'description': description,
      'priority': priority,
      'dueDate': Timestamp.fromDate(dueDate),
      'createdAt': Timestamp.now(),
      'userId': userId,
    });
  }

  Stream<QuerySnapshot> getTasks() {
    return tasks
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> updateTask(
    String docId,
    String title,
    String description,
    String priority,
    DateTime dueDate,
  ) {
    return tasks.doc(docId).update({
      'title': title,
      'description': description,
      'priority': priority,
      'dueDate': Timestamp.fromDate(dueDate),
    });
  }

  Future<void> deleteTask(String docId) {
    return tasks.doc(docId).delete();
  }
}