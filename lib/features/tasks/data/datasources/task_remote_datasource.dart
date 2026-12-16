import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gigtask/core/constants/app_constants.dart';
import 'package:gigtask/core/errors/failures.dart';
import 'package:gigtask/features/tasks/data/models/task_model.dart';

/// Remote data source backed by Cloud Firestore under `users/{uid}/tasks`.
class TaskRemoteDataSource {
  const TaskRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _tasksRef(String uid) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.tasksCollection);
  }

  Stream<List<TaskModel>> watchTasks(String uid) {
    return _tasksRef(uid).snapshots().map(
      (snapshot) => snapshot.docs.map(TaskModel.fromFirestore).toList(),
    );
  }

  static const Duration _writeTimeout = Duration(seconds: 2);

  Future<void> addTask({required String uid, required TaskModel task}) async {
    try {
      final collection = _tasksRef(uid);
      final docRef = task.id.isEmpty ? collection.doc() : collection.doc(task.id);
      await docRef.set(task.toFirestore()).timeout(
        _writeTimeout,
        onTimeout: () {},
      );
    } on FirebaseException catch (e) {
      throw ServerFailure(e.message ?? 'Failed to add task.');
    } catch (_) {
      throw const ServerFailure('Failed to add task. Please try again.');
    }
  }

  Future<void> updateTask({required String uid, required TaskModel task}) async {
    try {
      await _tasksRef(uid)
          .doc(task.id)
          .update(task.toFirestore())
          .timeout(_writeTimeout, onTimeout: () {});
    } on FirebaseException catch (e) {
      throw ServerFailure(e.message ?? 'Failed to update task.');
    } catch (_) {
      throw const ServerFailure('Failed to update task. Please try again.');
    }
  }

  Future<void> deleteTask({required String uid, required String taskId}) async {
    try {
      await _tasksRef(uid)
          .doc(taskId)
          .delete()
          .timeout(_writeTimeout, onTimeout: () {});
    } on FirebaseException catch (e) {
      throw ServerFailure(e.message ?? 'Failed to delete task.');
    } catch (_) {
      throw const ServerFailure('Failed to delete task. Please try again.');
    }
  }
}

