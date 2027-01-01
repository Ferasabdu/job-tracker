import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../applications/applications_page.dart';
import '../loading.dart';
import '../theme.dart';
import 'auth_bloc.dart';
import 'auth_widgets.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;
    context
        .read<AuthBloc>()
        .add(LoginRequested(email.text.trim(), password.text));
  }

  Future<void> openRegister() async {
    showLoading(context);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    Navigator.pop(context); // hide loading
    Navigator.push(context, smoothRoute<void>(const RegisterPage()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          showLoading(context);
        } else if (state is AuthSuccess) {
          Navigator.pop(context); // hide loading
          Navigator.pushReplacement(
            context,
            smoothRoute<void>(ApplicationsPage(token: state.token)),
          );
        } else if (state is AuthFailure) {
          Navigator.pop(context); // hide loading
          showMessage(context, state.message, error: true);
        }
      },
      child: AuthLayout(
        title: 'Welcome back',
        subtitle: 'Log in to see your applications.',
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: validateEmail,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: password,
                label: 'Password',
                onSubmitted: submit,
                validator: (value) =>
                    (value ?? '').isEmpty ? 'Enter your password' : null,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: submit, child: const Text('Log in')),
              const SizedBox(height: 12),
              TextButton(
                onPressed: openRegister,
                child: const Text('New here? Create an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
