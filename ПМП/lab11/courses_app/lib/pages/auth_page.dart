import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';

enum AuthMode { signIn, register, resetPassword }

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  var _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  AuthMode _mode = AuthMode.signIn;
  bool _hidePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _changeMode(AuthMode mode) {
    context.read<AuthBloc>().add(const AuthFeedbackCleared());
    _password.clear();
    _confirmation.clear();
    setState(() {
      _mode = mode;
      _formKey = GlobalKey<FormState>();
    });
  }

  void _submit() {
    if (context.read<AuthBloc>().state.busy ||
        !_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthBloc>();
    auth.add(switch (_mode) {
      AuthMode.signIn => SignInRequested(
        email: _email.text,
        password: _password.text,
      ),
      AuthMode.register => RegistrationRequested(
        email: _email.text,
        password: _password.text,
      ),
      AuthMode.resetPassword => PasswordResetRequested(_email.text),
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (_mode) {
      AuthMode.signIn => 'Вход',
      AuthMode.register => 'Регистрация',
      AuthMode.resetPassword => 'Сброс пароля',
    };
    return Scaffold(
      backgroundColor: const Color(0xFFF5F2FC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: BlocConsumer<AuthBloc, AuthState>(
                listenWhen: (previous, current) =>
                    previous.user == null && current.user != null,
                listener: (context, state) => TextInput.finishAutofillContext(),
                builder: (context, state) => AutofillGroup(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Courses',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          title,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _email,
                          enabled: !state.busy,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          textCapitalization: TextCapitalization.none,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.email],
                          textInputAction: _mode == AuthMode.resetPassword
                              ? TextInputAction.done
                              : TextInputAction.next,
                          onFieldSubmitted: (_) {
                            if (_mode == AuthMode.resetPassword) _submit();
                          },
                          validator: (value) =>
                              RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                  .hasMatch(value?.trim() ?? '')
                              ? null
                              : 'Введите корректный email',
                        ),
                        if (_mode != AuthMode.resetPassword) ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _password,
                            enabled: !state.busy,
                            obscureText: _hidePassword,
                            autocorrect: false,
                            enableSuggestions: false,
                            autofillHints: [
                              _mode == AuthMode.register
                                  ? AutofillHints.newPassword
                                  : AutofillHints.password,
                            ],
                            textInputAction: _mode == AuthMode.register
                                ? TextInputAction.next
                                : TextInputAction.done,
                            onFieldSubmitted: (_) {
                              if (_mode == AuthMode.signIn) _submit();
                            },
                            decoration: InputDecoration(
                              labelText: 'Пароль',
                              border: const OutlineInputBorder(),
                              suffixIcon: IconButton(
                                tooltip: _hidePassword
                                    ? 'Показать пароль'
                                    : 'Скрыть пароль',
                                onPressed: state.busy
                                    ? null
                                    : () => setState(
                                        () => _hidePassword = !_hidePassword,
                                      ),
                                icon: Icon(
                                  _hidePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Введите пароль';
                              }
                              if (_mode == AuthMode.register &&
                                  value.length < 6) {
                                return 'Минимум 6 символов';
                              }
                              return null;
                            },
                          ),
                        ],
                        if (_mode == AuthMode.register) ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _confirmation,
                            enabled: !state.busy,
                            obscureText: _hidePassword,
                            autocorrect: false,
                            enableSuggestions: false,
                            decoration: const InputDecoration(
                              labelText: 'Повторите пароль',
                              border: OutlineInputBorder(),
                            ),
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(),
                            validator: (value) => value == _password.text
                                ? null
                                : 'Пароли не совпадают',
                          ),
                        ],
                        if (state.error != null || state.notice != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            state.error ?? state.notice!,
                            style: TextStyle(
                              color: state.error != null
                                  ? Theme.of(context).colorScheme.error
                                  : Colors.green.shade800,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: state.busy ? null : _submit,
                          child: state.busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(switch (_mode) {
                                  AuthMode.signIn => 'Войти',
                                  AuthMode.register => 'Зарегистрироваться',
                                  AuthMode.resetPassword => 'Отправить ссылку',
                                }),
                        ),
                        if (_mode != AuthMode.resetPassword) ...[
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: state.busy
                                ? null
                                : () {
                                    FocusScope.of(context).unfocus();
                                    context.read<AuthBloc>().add(
                                      const GoogleSignInRequested(),
                                    );
                                  },
                            child: const Text('Войти через Google'),
                          ),
                        ],
                        if (_mode == AuthMode.signIn)
                          TextButton(
                            onPressed: state.busy
                                ? null
                                : () => _changeMode(AuthMode.resetPassword),
                            child: const Text('Забыли пароль?'),
                          ),
                        TextButton(
                          onPressed: state.busy
                              ? null
                              : () => _changeMode(
                                  _mode == AuthMode.signIn
                                      ? AuthMode.register
                                      : AuthMode.signIn,
                                ),
                          child: Text(
                            _mode == AuthMode.signIn
                                ? 'Создать аккаунт'
                                : 'Вернуться ко входу',
                          ),
                        ),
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
}
