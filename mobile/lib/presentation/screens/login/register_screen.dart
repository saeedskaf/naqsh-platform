// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naqsh/domain/bloc/user/user_bloc.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/helpers/error_message.dart';
import 'package:naqsh/presentation/helpers/modal_loading.dart';
import 'package:naqsh/presentation/helpers/validate_form.dart';
import 'package:naqsh/presentation/screens/login/login_screen.dart';
import 'package:naqsh/presentation/screens/login/verify_email_screen.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;
  final _keyForm = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
          Navigator.pop(context); // Close loading
          Navigator.pushReplacement(
            context,
            routeFrave(page: VerifyEmailScreen(email: _emailController.text)),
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
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: ColorsFrave.primaryColor,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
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
                        _buildLoginLink(),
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
          text: 'إنشاء حساب جديد',
          color: ColorsFrave.primaryColor,
          fontSize: 24,
          fontWeight: FontWeight.w800,
        ),
        const SizedBox(height: 8),
        TextCustom(
          text: 'أدخل بياناتك لإنشاء حسابك',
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
            controller: _nameController,
            label: 'الاسم الكامل',
            hintText: 'أدخل اسمك الكامل',
            keyboardType: TextInputType.name,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'الرجاء إدخال الاسم';
              }
              if (value.length < 2) {
                return 'الاسم قصير جداً';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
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
          const SizedBox(height: 18),
          FormFieldFrave(
            controller: _confirmPasswordController,
            label: 'تأكيد كلمة المرور',
            hintText: 'أعد إدخال كلمة المرور',
            isPassword: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'الرجاء تأكيد كلمة المرور';
              }
              if (value != _passwordController.text) {
                return 'كلمات المرور غير متطابقة';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          BtnFrave(
            text: 'إنشاء الحساب',
            onPressed: () {
              FocusScope.of(context).unfocus();
              if (_keyForm.currentState!.validate()) {
                userBloc.add(
                  OnRegisterEvent(
                    email: _emailController.text.trim(),
                    name: _nameController.text.trim(),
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

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextCustom(
          text: 'لديك حساب بالفعل؟',
          color: ColorsFrave.primaryColor.withOpacity(0.6),
          fontSize: 14,
        ),
        TextButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              routeFrave(page: const LoginScreen()),
            );
          },
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 32),
          ),
          child: const TextCustom(
            text: 'تسجيل الدخول',
            color: ColorsFrave.primaryColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
