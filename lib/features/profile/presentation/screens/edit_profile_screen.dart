import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../design_system/design_system.dart';
import '../../../auth/data/auth_service.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/repositories/profile_repository.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.user,
    required this.repository,
    this.pickAvatar,
  });

  final UserEntity user;
  final ProfileRepository repository;
  final Future<Uint8List?> Function()? pickAvatar;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const _avatarSide = 256;
  late final _nameController = TextEditingController(
    text: widget.user.fullName,
  );
  Uint8List? _avatar;
  bool _picking = false;
  bool _saving = false;
  String? _nameError;
  String? _photoError;
  String? _saveError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    if (_picking || _saving) return;
    setState(() {
      _picking = true;
      _photoError = null;
    });

    try {
      final avatar = await (widget.pickAvatar ?? _pickGalleryImage)();
      if (avatar != null && mounted) setState(() => _avatar = avatar);
    } catch (_) {
      if (mounted) setState(() => _photoError = 'Could not open that photo.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<Uint8List?> _pickGalleryImage() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: _avatarSide.toDouble(),
      maxHeight: _avatarSide.toDouble(),
      requestFullMetadata: false,
    );
    if (file == null) return null;

    final buffer = await ui.ImmutableBuffer.fromUint8List(
      await file.readAsBytes(),
    );
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (width, height) {
        if (width <= _avatarSide && height <= _avatarSide) {
          return const ui.TargetImageSize();
        }
        return width >= height
            ? const ui.TargetImageSize(width: _avatarSide)
            : const ui.TargetImageSize(height: _avatarSide);
      },
    );
    try {
      final frame = await codec.getNextFrame();
      try {
        final png = await frame.image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        if (png == null) throw StateError('Could not prepare the photo.');
        return png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes);
      } finally {
        frame.image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  Future<void> _save() async {
    if (_saving || _picking) return;

    final name = _nameController.text.trim();
    final changedName = name != widget.user.fullName.trim() ? name : null;
    if (changedName != null && (name.isEmpty || name.runes.length > 255)) {
      setState(() {
        _nameError = name.isEmpty
            ? 'Enter your full name.'
            : 'Use 255 characters or fewer.';
      });
      return;
    }

    if (changedName == null && _avatar == null) {
      Navigator.of(context).pop(false);
      return;
    }

    setState(() {
      _saving = true;
      _saveError = null;
    });

    try {
      final auth = AuthService.instance;
      final userId = widget.user.id;
      if (auth.currentUser?.id != userId) {
        throw StateError('The active account changed.');
      }
      final updated = await widget.repository.editProfile(
        fullName: changedName,
        avatarImage: _avatar,
      );
      final savedName = updated.fullName;
      if (updated.userId != userId || savedName == null) {
        throw StateError('The saved profile did not match the active account.');
      }
      auth.applySavedProfile(
        userId: userId,
        fullName: savedName,
        bio: updated.bio,
        avatarUrl: updated.avatarUrl,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = 'Could not save your profile. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final photoUrl = widget.user.avatarUrl;
    final avatar = _avatar;
    final placeholder = Icon(
      Icons.person_outline,
      size: 52,
      color: colorScheme.onSurfaceVariant,
    );

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit profile'), centerTitle: true),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Center(
                    child: ClipOval(
                      child: ColoredBox(
                        color: colorScheme.surfaceContainerHighest,
                        child: SizedBox.square(
                          dimension: 104,
                          child: avatar != null
                              ? Image.memory(avatar, fit: BoxFit.cover)
                              : photoUrl != null && photoUrl.isNotEmpty
                              ? Image.network(
                                  photoUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => placeholder,
                                )
                              : placeholder,
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: _picking || _saving ? null : _pickAvatar,
                      child: Text(
                        _picking ? 'Opening photos…' : 'Change photo',
                      ),
                    ),
                  ),
                  if (_photoError case final message?)
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colorScheme.error),
                    ),
                  AppSpacing.gapVerticalLg,
                  DSInput(
                    label: 'Full name',
                    controller: _nameController,
                    disabled: _saving,
                    errorText: _nameError,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _save(),
                    onChanged: (_) {
                      if (_nameError != null) setState(() => _nameError = null);
                    },
                  ),
                  if (_saveError case final message?) ...[
                    AppSpacing.gapVerticalSm,
                    Text(message, style: TextStyle(color: colorScheme.error)),
                  ],
                  AppSpacing.gapVerticalLg,
                  DSButton(
                    text: 'Save',
                    onPressed: _save,
                    isLoading: _saving,
                    disabled: _picking,
                    fullWidth: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
