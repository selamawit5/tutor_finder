import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tutor_finder/features/auth/data/profile_photo_service.dart';

class MockImagePicker extends Mock implements ImagePicker {}

class MockFirebaseStorage extends Mock implements FirebaseStorage {}

void main() {
  late MockImagePicker picker;
  late MockFirebaseStorage storage;
  late ProfilePhotoService service;

  setUp(() {
    picker = MockImagePicker();
    storage = MockFirebaseStorage();

    service = ProfilePhotoService(picker: picker, storage: storage);
  });

  test('capturePhoto returns null when the user cancels', () async {
    when(
      () => picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1024,
      ),
    ).thenAnswer((_) async => null);

    final result = await service.capturePhoto();

    expect(result, isNull);
    verify(
      () => picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1024,
      ),
    ).called(1);
  });
  test('capturePhoto returns the selected camera photo', () async {
    final photo = XFile('/tmp/profile.jpg');

    when(
      () => picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1024,
      ),
    ).thenAnswer((_) async => photo);

    final result = await service.capturePhoto();

    expect(result, isNotNull);
    expect(result?.path, photo.path);
  });
}
