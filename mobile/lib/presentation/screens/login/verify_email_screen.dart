// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naqsh/domain/bloc/user/user_bloc.dart';
import 'package:naqsh/presentation/components/animation_route.dart';
import 'package:naqsh/presentation/components/btn_frave.dart';
import 'package:naqsh/presentation/components/text_custom.dart';
import 'package:naqsh/presentation/helpers/error_message.dart';
import 'package:naqsh/presentation/helpers/modal_loading.dart';
import 'package:naqsh/presentation/screens/login/login_screen.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

class VerifyEmailScreen extends StatefulWidget {
  final String email;

  const VerifyEmailScreen({super.key, required this.email});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  late TextEditingController _codeController;
  final _keyForm = GlobalKey<FormState>();

  // Resend cooldown
  int _resendSeconds = 0;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController();
    _startResendCooldown();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendSeconds = 60;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds > 0) {
        setState(() => _resendSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final userBloc = BlocProvider.of<UserBloc>(context);

    return BlocListener<UserBloc, UserState>(
      listener: (context, state) async {
        if (state is LoadingUserState) {
          modalLoading(context);
        } else if (state is SuccessUserState) {
          Navigator.pop(context); // Close loading
          // Navigate to login with success message
          Navigator.pushAndRemoveUntil(
            context,
            routeFrave(page: const LoginScreen()),
            (route) => false,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: TextCustom(
                text: 'تم تفعيل الحساب بنجاح، يمكنك تسجيل الدخول الآن',
                color: Colors.white,
              ),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is ResendCodeSuccessState) {
          _startResendCooldown();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: TextCustom(
                text: 'تم إرسال رمز التحقق مرة أخرى',
                color: Colors.white,
              ),
              backgroundColor: ColorsFrave.primaryColor,
            ),
          );
        } else if (state is ResendCodeFailureState) {
          errorMessageSnack(context, state.error);
        } else if (state is FailureUserState) {
          Navigator.pop(context);
          errorMessageSnack(context, state.error);
        }
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: ColorsFrave.secondaryColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Container(),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Form(
                    key: _keyForm,
                    child: Column(
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 32),
                        _buildFormCard(userBloc),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: ColorsFrave.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mark_email_unread_rounded,
            size: 50,
            color: ColorsFrave.primaryColor,
          ),
        ),
        const SizedBox(height: 24),
        const TextCustom(
          text: 'تأكيد البريد الإلكتروني',
          color: ColorsFrave.primaryColor,
          fontSize: 24,
          fontWeight: FontWeight.w800,
        ),
        const SizedBox(height: 8),
        TextCustom(
          text: 'تم إرسال رمز التحقق إلى',
          color: ColorsFrave.primaryColor.withOpacity(0.6),
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        const SizedBox(height: 4),
        TextCustom(
          text: widget.email,
          color: ColorsFrave.primaryColor,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ],
    );
  }

  Widget _buildFormCard(UserBloc userBloc) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ColorsFrave.primaryColor.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Code Field
          TextFormField(
            controller: _codeController,
            decoration: InputDecoration(
              labelText: 'رمز التحقق',
              hintText: 'أدخل الرمز',
              labelStyle: TextStyle(
                color: ColorsFrave.primaryColor,
                fontWeight: FontWeight.w500,
              ),
              hintStyle: TextStyle(
                color: ColorsFrave.primaryColor.withOpacity(0.5),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: ColorsFrave.primaryColor.withOpacity(0.2),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: ColorsFrave.primaryColor.withOpacity(0.2),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: ColorsFrave.primaryColor,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: 8,
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'الرجاء إدخال الرمز';
              }
              if (value.length != 6) {
                return 'الرمز يجب أن يكون 6 أرقام';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),

          // Verify Button
          BtnFrave(
            text: 'تأكيد البريد',
            onPressed: () {
              FocusScope.of(context).unfocus();
              if (_keyForm.currentState!.validate()) {
                userBloc.add(
                  OnVerifyEmailEvent(
                    email: widget.email,
                    code: _codeController.text.trim(),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 16),

          // Resend Code
          _buildResendButton(userBloc),
        ],
      ),
    );
  }

  Widget _buildResendButton(UserBloc userBloc) {
    final canResend = _resendSeconds == 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextCustom(
          text: 'لم يصلك الرمز؟',
          color: ColorsFrave.primaryColor.withOpacity(0.6),
          fontSize: 13,
        ),
        TextButton(
          onPressed: canResend
              ? () {
                  userBloc.add(OnResendVerificationEvent(email: widget.email));
                }
              : null,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 32),
          ),
          child: TextCustom(
            text: canResend
                ? 'إعادة الإرسال'
                : 'إعادة الإرسال ($_resendSeconds)',
            color: canResend
                ? ColorsFrave.primaryColor
                : ColorsFrave.primaryColor.withOpacity(0.4),
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
