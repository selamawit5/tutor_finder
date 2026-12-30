import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePhotoService {
  ProfilePhotoService({ImagePicker? picker, FirebaseStorage? storage})
    : _picker = picker ?? ImagePicker(),
      _storage = storage ?? FirebaseStorage.instance;

  final ImagePicker _picker;
  final FirebaseStorage _storage;

  Future<XFile?> capturePhoto() async {
    return _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      maxWidth: 1024,
    );
  }

  Future<String> uploadPhoto({
    required XFile photo,
    required String userId,
  }) async {
    final file = File(photo.path);

    final reference = _storage
        .ref()
        .child('profile_photos')
        .child('$userId.jpg');

    await reference.putFile(file, SettableMetadata(contentType: 'image/jpeg'));

    return reference.getDownloadURL();
  }
}
