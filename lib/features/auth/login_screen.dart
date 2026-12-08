import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/env.dart';
import '../../core/widgets/busy_button.dart';
import 'auth_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _serverError;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthModel>();
    setState(() {
      _busy = true;
      _serverError = null;
    });
    try {
      await auth.login(_username.text, _password.text);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _serverError = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final expired = context.select((AuthModel a) => a.expired);
    final error = _serverError;
    final errorStyle = TextStyle(color: Theme.of(context).colorScheme.error);
    return Scaffold(
      appBar: AppBar(title: const Text('Meal Planner')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (expired) ...[
              Text(
                'Your session has ended. Please sign in again.',
                style: errorStyle,
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _username,
              decoration: const InputDecoration(labelText: 'Username'),
              textInputAction: TextInputAction.next,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Enter a username' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              decoration: const InputDecoration(
                labelText: 'Password',
                helperText: Env.useFakes
                    ? 'Demo: any username, password "password"'
                    : 'Test account: emilys / emilyspass',
              ),
              obscureText: true,
              textInputAction: TextInputAction.done,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              onFieldSubmitted: (_) => _submit(),
              validator: (v) =>
                  (v ?? '').length < 4 ? 'At least 4 characters' : null,
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(error, style: errorStyle),
            ],
            const SizedBox(height: 24),
            BusyButton(label: 'Sign in', busy: _busy, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
