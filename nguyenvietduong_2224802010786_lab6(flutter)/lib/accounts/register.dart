import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:user_management/constants/api_endpoints.dart';
import 'package:user_management/models/register_model.dart';
import 'package:user_management/shared/error_dialog.dart';
import 'package:user_management/shared/submit_button.dart';
import 'package:user_management/shared/text_fields.dart';
import 'package:user_management/accounts/login.dart';
import 'package:http/http.dart' as http;

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  void submitForm() async {
    if (_formKey.currentState!.validate()) {
      final registerData = RegisterModel(
        email: _emailController.text,
        password: _passwordController.text,
        phoneNumber: _phoneNumberController.text,
      );

      try {
        var result = await http.post(
          Uri.parse(ApiEndpoints.register),
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(registerData.toJson()),
        );

        // Kiểm tra nếu đăng ký thành công (Status 200 hoặc 201)
        if (result.statusCode >= 200 && result.statusCode <= 299) {
          if (!mounted) return;

          // 1. Thông báo cho người dùng biết đã lưu thành công
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Đăng ký thành công!"),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );

          // 2. TỰ ĐỘNG NHẢY TRANG: Xóa trang Register và nhảy sang Login
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) =>
                false, // Xóa lịch sử để không thể quay lại trang Register bằng nút Back
          );
        } else {
          // Nếu Server báo lỗi (Email đã tồn tại, mật khẩu không đúng định dạng...)
          var errorData = jsonDecode(result.body);
          int statusCode = errorData['status'] ?? result.statusCode;
          String title = errorData['title'] ?? "Đăng ký thất bại";

          if (!mounted) return;

          errorDialog(
            context: context,
            statusCode: statusCode,
            description: title,
            color: Colors.red, // Chuyển sang màu đỏ để cảnh báo lỗi
          );
        }
      } catch (e) {
        // Lỗi kết nối mạng hoặc lỗi server không phản hồi
        if (!mounted) return;
        errorDialog(
          context: context,
          statusCode: 0,
          description:
              "Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.",
          color: Colors.red,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Register",
              style: TextStyle(
                fontSize: 36,
                color: Color.fromRGBO(56, 56, 56, .9),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 50),
            Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    emailTextField(emailController: _emailController),
                    const SizedBox(height: 10),
                    passwordTextField(passwordController: _passwordController),
                    const SizedBox(height: 10),
                    phoneNumberField(
                        phoneNumberController: _phoneNumberController),
                    const SizedBox(height: 10),
                    submitButton(
                      context: context,
                      backgroundColor: Colors.green,
                      textColor: Colors.white,
                      title: "Register",
                      method: submitForm,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text.rich(
              TextSpan(
                text: "Already have an account? ",
                style: const TextStyle(color: Colors.black87),
                children: [
                  TextSpan(
                    text: "Login Here",
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        // Quay lại trang Login
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                              builder: (context) => const LoginPage()),
                        );
                      },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
