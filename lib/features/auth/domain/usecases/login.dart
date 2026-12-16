import 'package:gigtask/features/auth/domain/entities/app_user.dart';
import 'package:gigtask/features/auth/domain/repositories/auth_repository.dart';

/// Use case for signing in a user with email and password.
class Login {
  const Login(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String email, required String password}) {
    return _repository.login(email: email, password: password);
  }
}

