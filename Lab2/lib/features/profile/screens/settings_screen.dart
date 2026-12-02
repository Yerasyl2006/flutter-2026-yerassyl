import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/env.dart';
import '../../../core/routes.dart';
import '../../../core/widgets/state_view.dart';
import '../../../core/widgets/async_button.dart';
import '../state/auth_notifier.dart';
import '../state/settings_notifier.dart';

part 'settings_screen_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}
