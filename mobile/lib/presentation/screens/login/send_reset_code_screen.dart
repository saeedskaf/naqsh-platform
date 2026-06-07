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
import 'package:naqsh/presentation/screens/login/verify_reset_code_screen.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

class SendResetCodeScreen extends StatefulWidget {
  const SendResetCodeScreen({super.key});

  @override
  State<SendResetCodeScreen> createState() => _SendResetCodeScreenState();
}

class _SendResetCodeScreenState extends State<SendResetCodeScreen> {
  late TextEditingController _emailController;
  final _keyForm = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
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
          Navigator.pushReplacement(
            context,
            routeFrave(page: const VerifyResetCodeScreen()),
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
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  routeFrave(page: const LoginScreen()),
                );
              },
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
          text: 'أدخل بريدك الإلكتروني لاستقبال رمز التحقق',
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
          const SizedBox(height: 30),
          BtnFrave(
            text: 'إرسال الرمز',
            onPressed: () {
              FocusScope.of(context).unfocus();
              if (_keyForm.currentState!.validate()) {
                userBloc.add(OnSendResetCodeEvent(_emailController.text));
              }
            },
          ),
        ],
      ),
    );
  }
}
