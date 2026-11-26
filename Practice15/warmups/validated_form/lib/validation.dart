final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

String? validateName(String? value) =>
    (value ?? '').trim().isEmpty ? 'Enter your name.' : null;

String? validateEmail(String? value) =>
    _emailPattern.hasMatch((value ?? '').trim())
        ? null
        : 'Enter a valid email address.';
