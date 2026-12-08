import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/load_state.dart';
import '../models/club_profile.dart';
import '../data/profile_repository.dart';

class ProfileNotifier extends ChangeNotifier {
  ProfileNotifier(
    this.repository, {
    this.profile = const ClubProfile(),
    ApiException? initialError,
  }) : error = initialError,
       state = initialError == null ? LoadState.data : LoadState.error;
  final ProfileRepository repository;
  ClubProfile profile;
  LoadState state;
  ApiException? error;
  bool busy = false, _closed = false;
  Future<void> load() async {
    state = LoadState.loading;
    error = null;
    notifyListeners();
    try {
      final value = await repository.load();
      if (_closed) return;
      profile = value;
      state = LoadState.data;
    } on ApiException catch (e) {
      if (_closed) return;
      error = e;
      state = LoadState.error;
    }
    if (!_closed) notifyListeners();
  }

  Future<bool> save(ClubProfile next) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await repository.save(next);
      profile = next;
      return true;
    } on ApiException catch (e) {
      error = e;
      return false;
    } finally {
      busy = false;
      if (!_closed) notifyListeners();
    }
  }

  Future<bool> photo(XFile file) async {
    if (kIsWeb) {
      final bytes = await file.readAsBytes();
      return save(
        profile.copyWith(
          photo: 'data:image/jpeg;base64,${base64Encode(bytes)}',
        ),
      );
    }
    try {
      final dir = await getApplicationDocumentsDirectory();
      final dest =
          '${dir.path}/club_${DateTime.now().microsecondsSinceEpoch}.jpg';
      await File(file.path).copy(dest);
      return save(profile.copyWith(photo: dest));
    } on FileSystemException {
      error = const ValidationException('Не удалось сохранить фото.');
      if (!_closed) notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
