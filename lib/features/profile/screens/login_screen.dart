import 'package:flutter/material.dart';
import '../../../core/widgets/club_hero.dart';
import 'package:provider/provider.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/widgets/async_button.dart';
import '../../../core/widgets/state_panel.dart';
import '../state/auth_notifier.dart';

part 'login_screen_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
