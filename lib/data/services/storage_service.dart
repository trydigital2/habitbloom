import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/id_generator.dart';

abstract class ProfileImageService {
  Future<String> upload({required String userId, required XFile file});
  Future<void> delete({required String userId});
}

class FirebaseProfileImageService implements ProfileImageService {
  @override
  Future<String> upload({required String userId, required XFile file}) async {
    try {
      final reference = FirebaseStorage.instance.ref(
        IdGenerator.profileImagePath(userId),
      );
      await reference.putFile(File(file.path));
      return await reference.getDownloadURL();
    } catch (error) {
      throw StorageException(
        'Could not upload your profile photo',
        code: error.toString(),
      );
    }
  }

  @override
  Future<void> delete({required String userId}) async {
    try {
      await FirebaseStorage.instance
          .ref(IdGenerator.profileImagePath(userId))
          .delete();
    } catch (_) {
      return;
    }
  }
}

class LocalProfileImageService implements ProfileImageService {
  @override
  Future<String> upload({required String userId, required XFile file}) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final target = File(
        '${directory.path}/profile_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      final bytes = await file.readAsBytes();
      await target.writeAsBytes(bytes);
      return target.path;
    } catch (error) {
      throw StorageException(
        'Could not save your profile photo',
        code: error.toString(),
      );
    }
  }

  @override
  Future<void> delete({required String userId}) async {
    final directory = await getApplicationDocumentsDirectory();
    final files = directory.listSync().whereType<File>();
    for (final file in files) {
      if (file.path.contains('profile_$userId')) {
        await file.delete();
      }
    }
  }
}
