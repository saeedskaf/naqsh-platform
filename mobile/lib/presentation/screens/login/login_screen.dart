// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naqsh/domain/bloc/user/user_bloc.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/helpers/error_message.dart';
import 'package:naqsh/presentation/helpers/modal_loading.dart';
import 'package:naqsh/presentation/helpers/validate_form.dart';
import 'package:naqsh/presentation/screens/home/main_screen.dart';
import 'package:naqsh/presentation/screens/login/register_screen.dart';
import 'package:naqsh/presentation/screens/login/send_reset_code_screen.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  final _keyForm = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userBloc = BlocProvider.of<UserBloc>(context);

    return BlocListener<UserBloc, UserState>(
      listener: (context, state) async {
        if (state is LoadingUserState) {
          modalLoading(context);
        } else if (state is SuccessUserState) {
          Navigator.pop(context);
          Navigator.pushAndRemoveUntil(
            context,
            routeFrave(page: MainScreen()),
            (route) => false,
          );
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
            leading: Navigator.of(context).canPop()
                ? IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: ColorsFrave.primaryColor,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                : const SizedBox.shrink(),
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
                        const SizedBox(height: 20),
                        _buildRegisterLink(),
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
          padding: const EdgeInsets.all(16),
          child: Image.asset('assets/logo.png', height: 60),
        ),
        const SizedBox(height: 24),
        TextCustom(
          text: 'تسجيل الدخول',
          color: ColorsFrave.primaryColor,
          fontSize: 24,
          fontWeight: FontWeight.w800,
        ),
        const SizedBox(height: 8),
        TextCustom(
          text: 'مرحبًا بك، الرجاء إدخال بيانات الحساب',
          color: ColorsFrave.primaryColor.withOpacity(0.6),
          fontSize: 14,
          fontWeight: FontWeight.w400,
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
          FormFieldFrave(
            controller: _emailController,
            label: 'البريد الإلكتروني',
            hintText: 'example@mail.com',
            keyboardType: TextInputType.emailAddress,
            validator: FormValidators(context).validatedEmail.call,
          ),
          const SizedBox(height: 18),
          FormFieldFrave(
            controller: _passwordController,
            label: 'كلمة المرور',
            hintText: '********',
            isPassword: true,
            validator: FormValidators(context).passwordValidator.call,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  routeFrave(page: SendResetCodeScreen()),
                );
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
              ),
              child: TextCustom(
                text: 'نسيت كلمة المرور؟',
                color: ColorsFrave.primaryColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 20),
          BtnFrave(
            text: 'تسجيل الدخول',
            onPressed: () {
              if (_keyForm.currentState!.validate()) {
                userBloc.add(
                  OnLoginEvent(
                    email: _emailController.text,
                    password: _passwordController.text,
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextCustom(
          text: 'ليس لديك حساب؟',
          color: ColorsFrave.primaryColor.withOpacity(0.6),
          fontSize: 14,
        ),
        TextButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              routeFrave(page: const RegisterScreen()),
            );
          },
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 32),
          ),
          child: const TextCustom(
            text: 'إنشاء حساب',
            color: ColorsFrave.primaryColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
