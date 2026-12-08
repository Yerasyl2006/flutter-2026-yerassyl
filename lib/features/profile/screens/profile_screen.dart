import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/routes.dart';
import '../../../core/widgets/async_button.dart';
import '../../../core/widgets/formatters.dart';
import '../../../core/widgets/state_panel.dart';
import '../state/profile_notifier.dart';
import '../state/auth_notifier.dart';

part 'profile_screen_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.initialName});
  final String initialName;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
