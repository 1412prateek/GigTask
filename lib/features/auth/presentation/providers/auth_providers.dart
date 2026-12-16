import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gigtask/core/errors/failures.dart';
import 'package:gigtask/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:gigtask/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:gigtask/features/auth/domain/entities/app_user.dart';
import 'package:gigtask/features/auth/domain/repositories/auth_repository.dart';
import 'package:gigtask/features/auth/domain/usecases/login.dart';
import 'package:gigtask/features/auth/domain/usecases/logout.dart';
import 'package:gigtask/features/auth/domain/usecases/register.dart';
import 'package:gigtask/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:hive/hive.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final hiveBoxProvider = Provider<Box<String>>(
  (ref) => throw UnimplementedError('hiveBoxProvider must be overridden'),
);

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSource(ref.watch(firebaseAuthProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider)),
);

final loginUseCaseProvider = Provider<Login>(
  (ref) => Login(ref.watch(authRepositoryProvider)),
);

final registerUseCaseProvider = Provider<Register>(
  (ref) => Register(ref.watch(authRepositoryProvider)),
);

final logoutUseCaseProvider = Provider<Logout>(
  (ref) => Logout(ref.watch(authRepositoryProvider)),
);

final watchAuthStateUseCaseProvider = Provider<WatchAuthState>(
  (ref) => WatchAuthState(ref.watch(authRepositoryProvider)),
);

final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(watchAuthStateUseCaseProvider)();
});

/// Handles login, registration, and logout actions with loading/error state.
class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> login({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(loginUseCaseProvider)(email: email, password: password);
    });
    return !state.hasError;
  }

  Future<bool> register({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(registerUseCaseProvider)(email: email, password: password);
    });
    return !state.hasError;
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(hiveBoxProvider).clear();
      await ref.read(logoutUseCaseProvider)();
    });
  }

  static String formatError(Object error) {
    if (error is Failure) return error.message;
    return 'Something went wrong. Please try again.';
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

