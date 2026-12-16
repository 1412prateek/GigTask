import 'package:gigtask/features/auth/domain/repositories/auth_repository.dart';

/// Use case for signing out the current user.
class Logout {
  const Logout(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.logout();
}

