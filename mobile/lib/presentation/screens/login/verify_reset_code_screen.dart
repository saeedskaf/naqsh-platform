// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naqsh/domain/bloc/user/user_bloc.dart';
import 'package:naqsh/presentation/components/animation_route.dart';
import 'package:naqsh/presentation/components/btn_frave.dart';
import 'package:naqsh/presentation/components/form_field_frave.dart';
import 'package:naqsh/presentation/components/text_custom.dart';
import 'package:naqsh/presentation/helpers/error_message.dart';
import 'package:naqsh/presentation/helpers/modal_loading.dart';
import 'package:naqsh/presentation/helpers/validate_form.dart';
import 'package:naqsh/presentation/screens/login/login_screen.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

class VerifyResetCodeScreen extends StatefulWidget {
  const VerifyResetCodeScreen({super.key});

  @override
  State<VerifyResetCodeScreen> createState() => VerifyResetCodeScreenState();
}

class VerifyResetCodeScreenState extends State<VerifyResetCodeScreen> {
  late TextEditingController _codeController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;
  final _keyForm = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _codeController.dispose();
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
          Navigator.pop(context);
          Navigator.pushAndRemoveUntil(
            context,
            routeFrave(page: LoginScreen()),
            (route) => false,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: TextCustom(
                text: "تم تغيير كلمة المرور بنجاح",
                color: Colors.white,
              ),
              backgroundColor: Colors.green,
            ),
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
          padding: const EdgeInsets.all(16),
          child: Image.asset('assets/logo.png', height: 60),
        ),
        const SizedBox(height: 24),
        TextCustom(
          text: 'استعادة كلمة المرور',
          color: ColorsFrave.primaryColor,
          fontSize: 24,
          fontWeight: FontWeight.w800,
        ),
        const SizedBox(height: 8),
        TextCustom(
          text: 'أدخل رمز التحقق وكلمة المرور الجديدة',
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
          // Code Field
          TextFormField(
            controller: _codeController,
            decoration: InputDecoration(
              labelText: 'رمز التحقق',
              hintText: 'أدخل الرمز ',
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
          const SizedBox(height: 20),

          // New Password Field
          FormFieldFrave(
            controller: _passwordController,
            label: 'كلمة المرور الجديدة',
            hintText: 'أدخل كلمة المرور الجديدة',
            isPassword: true,
            validator: FormValidators(context).passwordValidator.call,
          ),
          const SizedBox(height: 18),

          // Confirm Password Field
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
          const SizedBox(height: 30),

          // Submit Button
          BtnFrave(
            text: 'تغيير كلمة المرور',
            onPressed: () {
              FocusScope.of(context).unfocus();
              if (_keyForm.currentState!.validate()) {
                userBloc.add(
                  OnResetPasswordEvent(
                    _codeController.text,
                    _passwordController.text,
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
