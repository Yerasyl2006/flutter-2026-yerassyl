part of 'login_screen.dart';

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController(), _password = TextEditingController();
  bool _obscure = true;
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_form.currentState?.validate() == true) {
      await context.read<AuthNotifier>().login(
        _email.text.trim(),
        _password.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _fields(auth),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(AuthNotifier auth) => [
    const Align(
      alignment: Alignment.centerLeft,
      child: CircleAvatar(
        radius: 36,
        child: Icon(Icons.local_movies_outlined, size: 36),
      ),
    ),
    const SizedBox(height: 28),
    Text('CampusScreen', style: Theme.of(context).textTheme.headlineLarge),
    const SizedBox(height: 12),
    Text(
      'Хорошая история. Своя компания.',
      style: Theme.of(context).textTheme.titleMedium,
    ),
    const SizedBox(height: 36),
    TextFormField(
      key: const Key('email'),
      controller: _email,
      enabled: !auth.busy,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      decoration: const InputDecoration(
        labelText: 'Почта',
        prefixIcon: Icon(Icons.alternate_email),
      ),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator:
          (v) =>
              RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v?.trim() ?? '')
                  ? null
                  : 'Укажите корректную почту',
    ),
    const SizedBox(height: 16),
    TextFormField(
      key: const Key('password'),
      controller: _password,
      enabled: !auth.busy,
      obscureText: _obscure,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _login(),
      decoration: InputDecoration(
        labelText: 'Пароль',
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _obscure ? 'Показать пароль' : 'Скрыть пароль',
          onPressed:
              auth.busy ? null : () => setState(() => _obscure = !_obscure),
          icon: Icon(
            _obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: (v) => (v?.length ?? 0) < 6 ? 'Минимум 6 символов' : null,
    ),
    const SizedBox(height: 24),
    if (auth.error != null)
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(
          messageFor(auth.error as ApiException),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
    AsyncButton(busy: auth.busy, onPressed: _login, label: 'Войти в клуб'),
  ];
}
