import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../loading.dart';
import '../theme.dart';
import 'auth_repository.dart';
import 'auth_widgets.dart';
import 'register_bloc.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegisterBloc(AuthRepository()),
      child: const _RegisterForm(),
    );
  }
}

class _RegisterForm extends StatefulWidget {
  const _RegisterForm();

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final formKey = GlobalKey<FormState>();
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [firstName, lastName, email, password, confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;
    context.read<RegisterBloc>().add(RegisterRequested({
          'first_name': firstName.text.trim(),
          'last_name': lastName.text.trim(),
          'email': email.text.trim(),
          'password': password.text,
        }));
  }

  Future<void> showCheckInbox() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.mark_email_read_outlined,
            size: 44, color: AppColors.primary),
        title: const Text('Check your inbox'),
        content: Text(
          'We sent a link to ${email.text.trim()}. Open it to activate your '
          'account. If you cannot find it, look in your spam folder.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Back to login'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.pop(context); // back to login
  }

  Widget nameField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      textInputAction: TextInputAction.next,
      validator: (value) =>
          (value ?? '').trim().isEmpty ? 'Required' : null,
      decoration: InputDecoration(labelText: label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterBloc, RegisterState>(
      listener: (context, state) {
        if (state is RegisterLoading) {
          showLoading(context);
        } else if (state is RegisterSuccess) {
          Navigator.pop(context); // hide loading
          showCheckInbox();
        } else if (state is RegisterFailure) {
          Navigator.pop(context); // hide loading
          showMessage(context, state.message, error: true);
        }
      },
      child: AuthLayout(
        title: 'Create your account',
        subtitle: 'It takes less than a minute.',
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: nameField(firstName, 'First name')),
                  const SizedBox(width: 12),
                  Expanded(child: nameField(lastName, 'Last name')),
                ],
              ),
              const SizedBox(height: 16),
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
                label: 'Password (min. 8 characters)',
                validator: (value) => (value ?? '').length < 8
                    ? 'Use at least 8 characters'
                    : null,
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: confirm,
                label: 'Repeat password',
                onSubmitted: submit,
                validator: (value) => value != password.text
                    ? 'The passwords do not match'
                    : null,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: submit, child: const Text('Sign up')),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('I already have an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
