import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tutor_finder/core/theme/responsive_body.dart';
import 'package:tutor_finder/features/auth/domain/app_user.dart';
import 'package:tutor_finder/features/auth/presentation/auth_provider.dart';
import 'package:tutor_finder/features/tutors/domain/tutor_profile.dart';
import 'package:tutor_finder/features/tutors/presentation/remote_subjects_view.dart';
import 'package:tutor_finder/features/tutors/presentation/tutors_provider.dart';

class EditTutorProfileScreen extends ConsumerStatefulWidget {
  const EditTutorProfileScreen({super.key, required this.tutorId});

  final String tutorId;

  @override
  ConsumerState<EditTutorProfileScreen> createState() =>
      _EditTutorProfileScreenState();
}

class _EditTutorProfileScreenState
    extends ConsumerState<EditTutorProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _schoolController = TextEditingController();
  final _fieldController = TextEditingController();
  final _priceController = TextEditingController();
  final _availabilityController = TextEditingController();

  EducationStatus _educationStatus = EducationStatus.learning;
  Set<String> _subjectIds = {};
  bool _initialized = false;
  bool _saving = false;
  bool _uploadingPhoto = false;

  String? _photoUrl;

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _schoolController.dispose();
    _fieldController.dispose();
    _priceController.dispose();
    _availabilityController.dispose();
    super.dispose();
  }

  TutorProfile _newTutorProfile(AppUser user) {
    return TutorProfile(
      userId: user.id,
      name: user.name,
      bio: '',
      educationStatus: EducationStatus.learning,
      school: '',
      fieldOfStudy: '',
      subjectIds: const [],
      pricePerHour: 0,
      availability: const [],
      ratingAverage: 0,
      ratingCount: 0,
      photoUrl: user.photoUrl,
    );
  }

  void _loadProfile(TutorProfile tutor) {
    if (_initialized) return;

    _nameController.text = tutor.name;
    _bioController.text = tutor.bio;
    _schoolController.text = tutor.school;
    _fieldController.text = tutor.fieldOfStudy;
    _priceController.text = tutor.pricePerHour > 0
        ? tutor.pricePerHour.toString()
        : '';
    _availabilityController.text = tutor.availability.join(', ');
    _educationStatus = tutor.educationStatus;
    _subjectIds = {...tutor.subjectIds};
    _photoUrl = tutor.photoUrl;

    _initialized = true;
  }

  Future<void> _takePhoto() async {
    final currentUser = ref.read(authProvider);

    if (currentUser == null) return;

    setState(() => _uploadingPhoto = true);

    try {
      final photoService = ref.read(profilePhotoServiceProvider);
      final photo = await photoService.capturePhoto();

      if (photo == null || !mounted) return;

      final downloadUrl = await photoService.uploadPhoto(
        photo: photo,
        userId: currentUser.id,
      );

      if (!mounted) return;

      await ref.read(authProvider.notifier).updatePhotoUrl(downloadUrl);

      if (!mounted) return;

      setState(() {
        _photoUrl = downloadUrl;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile photo updated!')));
    } on PlatformException catch (error) {
      _showPhotoError(switch (error.code) {
        'camera_access_denied' || 'camera_access_restricted' =>
          'Camera access is off. Allow it in your phone settings to take '
              'a profile photo.',
        'no_available_camera' => 'No camera was found on this device.',
        _ => 'Could not take a photo. Please try again.',
      });
    } catch (_) {
      _showPhotoError('Could not upload your photo. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _uploadingPhoto = false);
      }
    }
  }

  void _showPhotoError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save(TutorProfile tutor) async {
    if (!_formKey.currentState!.validate()) return;

    final price = double.tryParse(_priceController.text.trim());

    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid hourly price.')),
      );
      return;
    }

    final updatedProfile = tutor.copyWith(
      photoUrl: _photoUrl,
      name: _nameController.text.trim(),
      bio: _bioController.text.trim(),
      school: _schoolController.text.trim(),
      fieldOfStudy: _fieldController.text.trim(),
      pricePerHour: price,
      educationStatus: _educationStatus,
      subjectIds: _subjectIds.toList(),
      availability: _availabilityController.text
          .split(',')
          .map((day) => day.trim())
          .where((day) => day.isNotEmpty)
          .toList(),
    );

    setState(() => _saving = true);

    try {
      await ref.read(tutorsProvider.notifier).saveProfile(updatedProfile);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tutor profile saved successfully!')),
      );

      await Navigator.of(context).maybePop();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save tutor profile: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tutorsState = ref.watch(tutorsProvider);
    final tutor = ref.watch(tutorByIdProvider(widget.tutorId));
    final currentUser = ref.watch(authProvider);
    final isRootTab = !Navigator.of(context).canPop();

    final canCreateOwnProfile =
        currentUser != null &&
        currentUser.id == widget.tutorId &&
        currentUser.role == UserRole.tutor;

    if (tutor == null && tutorsState.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tutor Profile')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (tutor == null && !canCreateOwnProfile) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tutor Profile')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              tutorsState.hasError
                  ? 'Could not load tutor profiles: ${tutorsState.error}'
                  : 'Tutor profile not found.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final profile = tutor ?? _newTutorProfile(currentUser!);
    _loadProfile(profile);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tutor == null ? 'Create Tutor Profile' : 'Edit Tutor Profile',
        ),
        actions: [
          if (isRootTab && currentUser != null)
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await ref.read(authProvider.notifier).signOut();
                if (context.mounted) {
                  context.go('/auth');
                }
              },
            ),
        ],
      ),
      body: ResponsiveBody(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (currentUser != null && currentUser.id == widget.tutorId)
                Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: _photoUrl != null
                          ? NetworkImage(_photoUrl!)
                          : null,
                      child: _photoUrl == null
                          ? const Icon(Icons.person, size: 50)
                          : null,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _uploadingPhoto || _saving ? null : _takePhoto,
                      icon: _uploadingPhoto
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.camera_alt),
                      label: Text(
                        _uploadingPhoto ? 'Uploading photo...' : 'Take Photo',
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              if (tutor == null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Complete your tutor profile to make your services '
                      'available to students and parents.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter your name'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bioController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Biography',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter your biography'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _schoolController,
                decoration: const InputDecoration(
                  labelText: 'School / University',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter your school'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fieldController,
                decoration: const InputDecoration(
                  labelText: 'Field of study',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter your field of study'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<EducationStatus>(
                initialValue: _educationStatus,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Education status',
                  border: OutlineInputBorder(),
                ),
                items: EducationStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(
                      status == EducationStatus.learning
                          ? 'Currently learning'
                          : 'Graduated',
                    ),
                  );
                }).toList(),
                onChanged: _saving
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _educationStatus = value);
                        }
                      },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Hourly price (ETB)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final price = double.tryParse(value ?? '');
                  if (price == null || price <= 0) {
                    return 'Enter a valid price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _availabilityController,
                decoration: const InputDecoration(
                  labelText: 'Availability',
                  hintText: 'Monday, Wednesday, Saturday',
                  helperText: 'Separate available days with commas.',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'Subjects you teach',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              RemoteSubjectsView(
                builder: (subjects) => Wrap(
                  spacing: 8,
                  children: [
                    for (final subject in subjects)
                      FilterChip(
                        label: Text(subject.name),
                        selected: _subjectIds.contains(subject.id),
                        onSelected: (selected) => setState(() {
                          if (selected) {
                            _subjectIds.add(subject.id);
                          } else {
                            _subjectIds.remove(subject.id);
                          }
                        }),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saving ? null : () => _save(profile),
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  _saving
                      ? 'Saving...'
                      : tutor == null
                      ? 'Create Profile'
                      : 'Save Changes',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
