part of 'user_bloc.dart';

@immutable
abstract class UserEvent {}

class OnLoginEvent extends UserEvent {
  final String email;
  final String password;

  OnLoginEvent({required this.email, required this.password});
}

class OnRegisterEvent extends UserEvent {
  final String email;
  final String name;
  final String password;

  OnRegisterEvent({
    required this.email,
    required this.name,
    required this.password,
  });
}

class OnVerifyEmailEvent extends UserEvent {
  final String email;
  final String code;

  OnVerifyEmailEvent({required this.email, required this.code});
}

class OnResendVerificationEvent extends UserEvent {
  final String email;

  OnResendVerificationEvent({required this.email});
}

class OnSendResetCodeEvent extends UserEvent {
  final String email;

  OnSendResetCodeEvent(this.email);
}

class OnResetPasswordEvent extends UserEvent {
  final String code;
  final String newPassword;

  OnResetPasswordEvent(this.code, this.newPassword);
}
