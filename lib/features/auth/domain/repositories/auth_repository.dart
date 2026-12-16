import 'package:gigtask/features/auth/domain/entities/app_user.dart';

abstract class AuthRepository {
  Stream<AppUser?> watchAuthState();
  AppUser? get currentUser;
  Future<AppUser> login({required String email, required String password});
  Future<AppUser> register({required String email, required String password});
  Future<void> logout();
}

