import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/api_client.dart';
import '../../core/session_controller.dart';
import '../../ui/tft_ui.dart';

class LoginView extends StatefulWidget {
  const LoginView({required this.session, super.key});

  final SessionController session;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _name = TextEditingController();
  final _email = TextEditingController(text: 'demo@motocare.app');
  final _password = TextEditingController(text: '123456');
  bool _register = false;

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.session.removeListener(_changed);
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_register && _name.text.trim().length < 2) {
      _show('Informe seu nome.');
      return;
    }
    if (!_email.text.contains('@')) {
      _show('Informe um e-mail válido.');
      return;
    }
    if (_password.text.length < 6) {
      _show('A senha precisa de pelo menos 6 caracteres.');
      return;
    }
    HapticFeedback.lightImpact();
    await widget.session.login(
      emailValue: _email.text,
      password: _password.text,
      registrationName: _register ? _name.text : null,
    );
  }

  void _fillDemo() {
    HapticFeedback.selectionClick();
    setState(() {
      _register = false;
      _email.text = 'demo@motocare.app';
      _password.text = '123456';
      widget.session.error = null;
    });
  }

  void _show(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final tft = context.tft;
    return AppScaffold(
      showAppBar: false,
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Gap.xxl(),
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: tft.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: tft.accent.withValues(alpha: 0.45),
                          width: 1.4,
                        ),
                      ),
                      child: Icon(
                        Icons.two_wheeler,
                        size: 42,
                        color: tft.accent,
                      ),
                    ),
                  ),
                  const Gap.lg(),
                  Text(
                    'MotoCare',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Gap.xs(),
                  Text(
                    'Painel inteligente de manutenção da sua moto.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tft.textSecondary,
                    ),
                  ),
                  const Gap.xl(),
                  TftCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_register) ...[
                          AppTextField(
                            label: 'Nome completo',
                            controller: _name,
                            prefixIcon: Icons.person_outline,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                          ),
                          const Gap.md(),
                        ],
                        AppTextField(
                          key: const Key('email'),
                          label: 'E-mail',
                          controller: _email,
                          prefixIcon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                        ),
                        const Gap.md(),
                        PasswordField(
                          key: const Key('password'),
                          controller: _password,
                          label: 'Senha',
                          showStrength: _register,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          onSubmitted: (_) {
                            if (!session.busy) _submit();
                          },
                        ),
                        if (session.error != null) ...[
                          const Gap.md(),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: tft.statusOverdue.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: tft.statusOverdue.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              session.error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: tft.statusOverdue,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                        const Gap.xl(),
                        AppButton(
                          key: const Key('login_submit'),
                          label: _register ? 'Criar conta' : 'Entrar',
                          isLoading: session.busy,
                          onPressed: session.busy ? null : _submit,
                          icon: Icons.arrow_forward,
                        ),
                        const Gap.sm(),
                        AppButton.text(
                          label: _register
                              ? 'Já tenho conta'
                              : 'Criar minha conta',
                          onPressed: session.busy
                              ? null
                              : () {
                                  setState(() {
                                    _register = !_register;
                                    session.error = null;
                                  });
                                },
                        ),
                      ],
                    ),
                  ),
                  const Gap.lg(),
                  TftCard(
                    onTap: _fillDemo,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 18,
                              color: tft.accent,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'ACESSO DE DEMONSTRAÇÃO',
                              style: MotoCareText.overline,
                            ),
                            const Spacer(),
                            Text(
                              'Usar',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: tft.accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const SelectableText(
                          'demo@motocare.app  •  senha 123456',
                          style: MotoCareText.tabularBody,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'API: ${ApiClient.baseUrl}',
                          style: MotoCareText.tabularCaption,
                        ),
                      ],
                    ),
                  ),
                  const Gap.xxl(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
