import 'package:gigtask/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:gigtask/features/auth/domain/entities/app_user.dart';
import 'package:gigtask/features/auth/domain/repositories/auth_repository.dart';

/// Concrete implementation of [AuthRepository] backed by Firebase Auth.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  AppUser? get currentUser => _remoteDataSource.currentUser;

  @override
  Stream<AppUser?> watchAuthState() => _remoteDataSource.watchAuthState();

  @override
  Future<AppUser> login({required String email, required String password}) {
    return _remoteDataSource.login(email: email, password: password);
  }

  @override
  Future<AppUser> register({required String email, required String password}) {
    return _remoteDataSource.register(email: email, password: password);
  }

  @override
  Future<void> logout() => _remoteDataSource.logout();
}

