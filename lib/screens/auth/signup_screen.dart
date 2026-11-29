import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/common.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _birthDateText = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  DateTime? _birthDate;
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _email,
      _phone,
      _birthDateText,
      _password,
      _confirm,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(2000),
      firstDate: DateTime(1920),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'Select your birthdate',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _birthDate = picked;
      _birthDateText.text = formatDate(picked);
    });
  }

  Future<void> _signUp() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    try {
      await AuthService().signUp(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        password: _password.text,
        birthDate: _birthDate!,
      );
      // AuthGate (underneath) now shows the home screen.
      navigator.popUntil((route) => route.isFirst);
    } catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        showMessage(context, AuthService.errorMessage(error), isError: true);
      }
    }
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    String? Function(String?)? validator,
    TextInputType? keyboard,
    bool obscure = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
        validator: validator ?? Validators.required,
        keyboardType: keyboard,
        obscureText: obscure,
        readOnly: onTap != null,
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(_name, 'Full name', Icons.person_outline),
              _field(
                _email,
                'Email',
                Icons.email_outlined,
                validator: Validators.email,
                keyboard: TextInputType.emailAddress,
              ),
              _field(
                _phone,
                'Phone number',
                Icons.phone_outlined,
                validator: Validators.phone,
                keyboard: TextInputType.phone,
              ),
              _field(
                _birthDateText,
                'Birthdate',
                Icons.calendar_month,
                onTap: _pickBirthDate,
              ),
              _field(
                _password,
                'Password',
                Icons.lock_outline,
                validator: Validators.password,
                obscure: true,
              ),
              _field(
                _confirm,
                'Confirm password',
                Icons.lock_outline,
                validator: (value) =>
                    value == _password.text ? null : 'Passwords do not match',
                obscure: true,
              ),
              FilledButton(
                onPressed: _busy ? null : _signUp,
                child: Text(_busy ? 'Creating account...' : 'Sign up'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
