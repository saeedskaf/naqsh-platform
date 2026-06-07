import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';

class FormValidators {
  final BuildContext context;

  FormValidators(this.context);

  MultiValidator get validatedPhoneForm => MultiValidator([
    RequiredValidator(errorText: "الرجاء إدخال رقم الهاتف"),
    MinLengthValidator(10, errorText: "الرجاء إدخال رقم هاتف صحيح"),
  ]);

  MultiValidator get validatedEmail => MultiValidator([
    RequiredValidator(errorText: " الرجاء إدخال البريد الإلكتروني"),
    EmailValidator(errorText: "الرجاء إدخال بريد إلكتروني صحيح"),
  ]);

  MultiValidator get passwordValidator => MultiValidator([
    RequiredValidator(errorText: "الرجاء إدخال كلمة المرور"),
    MinLengthValidator(
      8,
      errorText: "كلمة المرور يجب أن تكون 8 أحرف على الأقل",
    ),
  ]);
}
