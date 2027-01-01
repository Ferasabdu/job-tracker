import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_repository.dart';
import '../loading.dart';

class RegisterRequest {
  RegisterRequest(this.data);

  final Map<String, String> data;
}

enum RegisterState { initial, loading, success, failure }

class RegisterBloc extends Bloc<RegisterRequest, RegisterState> {
  RegisterBloc(AuthRepository repository) : super(RegisterState.initial) {
    on<RegisterRequest>((event, emit) async {
      emit(RegisterState.loading);
      try {
        // Call your registration logic here
        await repository.register(event.data);
        emit(RegisterState.success);
      } catch (_) {
        emit(RegisterState.failure);
      }
    });
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final confirmPassword = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    firstName.dispose();
    lastName.dispose();
    confirmPassword.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void _show(BuildContext context, String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  void _submit(BuildContext context) {
    if ([firstName, lastName, email].any((c) => c.text.isEmpty)) {
      _show(context, 'Please fill all fields');
    } else if (password.text.length < 8) {
      _show(context, 'Password must be at least 8 characters');
    } else if (password.text != confirmPassword.text) {
      _show(context, 'Passwords do not match');
    } else {
      context.read<RegisterBloc>().add(
        RegisterRequest({
          'first_name': firstName.text.trim(),
          'last_name': lastName.text.trim(),
          'email': email.text.trim(),
          'password': password.text,
        }),
      );
    }
  }

  Widget _field(TextEditingController c, String label, {bool hidden = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          obscureText: hidden,
          decoration: InputDecoration(labelText: label),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegisterBloc(AuthRepository()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Create Account')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(firstName, 'First Name'),
              //const SizedBox(height: 16),
              _field(lastName, 'Last Name'),
              //const SizedBox(height: 16),
              _field(email, 'Email'),
              //const SizedBox(height: 16),
              _field(password, 'Password', hidden: true),
              //const SizedBox(height: 16),
              _field(confirmPassword, 'Confirm Password', hidden: true),
              const SizedBox(height: 24),
              BlocConsumer<RegisterBloc, RegisterState>(
                listener: (context, state) {
                  if (state == RegisterState.loading) {
                    showLoading(context);
                  } else if (state == RegisterState.success) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          ' ✅ Registration successful, please verify your email',
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.pop(context);
                  } else if (state == RegisterState.failure) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Failed to create account')),
                    );
                  }
                },
                builder: (context, state) => FilledButton(
                  onPressed: state == RegisterState.loading
                      ? null
                      : () => _submit(context),
                  child: state == RegisterState.loading
                      ? const CircularProgressIndicator()
                      : const Text('Sign up'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
