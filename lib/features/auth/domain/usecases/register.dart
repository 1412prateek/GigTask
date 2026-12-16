import 'package:gigtask/features/auth/domain/entities/app_user.dart';
import 'package:gigtask/features/auth/domain/repositories/auth_repository.dart';

/// Use case for registering a new user account.
class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String email, required String password}) {
    return _repository.register(email: email, password: password);
  }
}

