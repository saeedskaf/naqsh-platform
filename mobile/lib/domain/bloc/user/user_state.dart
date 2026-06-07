part of 'user_bloc.dart';

@immutable
abstract class UserState {
  final User? user;

  const UserState({this.user});
}

class InitialUserState extends UserState {
  const InitialUserState() : super(user: null);
}

class LoadingUserState extends UserState {
  const LoadingUserState({super.user});
}

class SuccessUserState extends UserState {
  const SuccessUserState({super.user});
}

class ResendCodeSuccessState extends UserState {
  const ResendCodeSuccessState({super.user});
}

class ResendCodeFailureState extends UserState {
  final String error;

  const ResendCodeFailureState({required this.error, super.user});
}

class FailureUserState extends UserState {
  final String error;

  const FailureUserState({required this.error, super.user});
}
