import 'package:equatable/equatable.dart';

/// Authenticated user representation in the domain layer.
class AppUser extends Equatable {
  const AppUser({required this.uid, required this.email});

  final String uid;
  final String email;

  @override
  List<Object?> get props => [uid, email];
}

