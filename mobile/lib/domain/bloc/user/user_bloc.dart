import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:naqsh/domain/models/response/user_response.dart';
import 'package:naqsh/domain/services/user_services.dart';

part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc() : super(const InitialUserState()) {
    on<OnLoginEvent>(_onLogin);
    on<OnRegisterEvent>(_onRegister);
    on<OnVerifyEmailEvent>(_onVerifyEmail);
    on<OnResendVerificationEvent>(_onResendVerification);
    on<OnSendResetCodeEvent>(_onSendResetCode);
    on<OnResetPasswordEvent>(_onResetPassword);
  }

  Future<void> _onLogin(OnLoginEvent event, Emitter<UserState> emit) async {
    try {
      emit(LoadingUserState());

      final user = await userServices.login(event.email, event.password);

      await Future.delayed(const Duration(milliseconds: 850));

      emit(SuccessUserState(user: user));
    } catch (e) {
      emit(FailureUserState(error: e.toString()));
    }
  }

  Future<void> _onRegister(
    OnRegisterEvent event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(LoadingUserState());

      await userServices.register(event.email, event.name, event.password);

      await Future.delayed(const Duration(milliseconds: 850));

      emit(SuccessUserState());
    } catch (e) {
      emit(FailureUserState(error: e.toString()));
    }
  }

  Future<void> _onVerifyEmail(
    OnVerifyEmailEvent event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(LoadingUserState());

      await userServices.verifyEmail(event.email, event.code);

      await Future.delayed(const Duration(milliseconds: 850));

      emit(SuccessUserState());
    } catch (e) {
      emit(FailureUserState(error: e.toString()));
    }
  }

  Future<void> _onResendVerification(
    OnResendVerificationEvent event,
    Emitter<UserState> emit,
  ) async {
    try {
      await userServices.resendVerification(event.email);
      emit(ResendCodeSuccessState());
    } catch (e) {
      emit(ResendCodeFailureState(error: e.toString()));
    }
  }

  Future<void> _onSendResetCode(
    OnSendResetCodeEvent event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(LoadingUserState());

      await userServices.sendResetCode(event.email);

      await Future.delayed(const Duration(milliseconds: 850));

      emit(SuccessUserState());
    } catch (e) {
      emit(FailureUserState(error: e.toString()));
    }
  }

  Future<void> _onResetPassword(
    OnResetPasswordEvent event,
    Emitter<UserState> emit,
  ) async {
    try {
      emit(LoadingUserState());

      await userServices.verifyResetCode(event.code, event.newPassword);

      await Future.delayed(const Duration(milliseconds: 2000));

      emit(SuccessUserState());
    } catch (e) {
      emit(FailureUserState(error: e.toString()));
    }
  }
}
