import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/brew_colors.dart';
import '../../core/theme/input_styles.dart';
import '../../core/utils/snackbar.dart';
import '../../providers/theme_provider.dart';
import '../../services/photo_service.dart';
import '../../widgets/common/profile_avatar.dart';

/// Bottom sheet to change the display name and profile photo.
Future<void> showEditProfileSheet(BuildContext context) {
  final c = context.brew;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: c.surface,
    constraints: const BoxConstraints(maxWidth: 600),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => const _EditProfileSheet(),
  );
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet();

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _name;
  Uint8List? _avatar;
  bool _processing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final theme = context.read<ThemeProvider>();
    _name = TextEditingController(text: theme.profileName);
    _avatar = theme.avatar;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        maxHeight: 1000,
      );
      if (picked == null) return;
      setState(() => _processing = true);
      final raw = await picked.readAsBytes();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final prepared = PhotoService.prepare(raw, maxEdge: 360, quality: 80);
      if (!mounted) return;
      if (prepared == null) {
        showBrewSnack(
          'That file could not be read as an image.',
          isError: true,
        );
      } else {
        setState(() => _avatar = prepared);
      }
    } catch (_) {
      if (mounted) showBrewSnack('Could not load the photo.', isError: true);
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final provider = context.read<ThemeProvider>();
    setState(() => _saving = true);
    await provider.setProfileName(_name.text);
    final ok = await provider.setAvatar(_avatar);
    if (!mounted) return;
    if (!ok) {
      setState(() => _saving = false);
      showBrewSnack('Could not save the photo in this browser.', isError: true);
      return;
    }
    Navigator.of(context).pop();
    showBrewSnack('Profile updated.');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    final tt = context.tt;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit Profile', style: tt.headlineMedium),
              const SizedBox(height: 20),
              Center(
                child: GestureDetector(
                  onTap: _processing ? null : _pickPhoto,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      ProfileAvatar(
                        radius: 52,
                        name: _name.text,
                        bytes: _avatar,
                      ),
                      if (_processing)
                        const Positioned.fill(
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: c.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.border),
                        ),
                        child: Icon(
                          Icons.photo_camera_outlined,
                          size: 18,
                          color: c.accentStrong,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: _processing ? null : _pickPhoto,
                    child: Text(_avatar == null ? 'Add photo' : 'Change photo'),
                  ),
                  if (_avatar != null)
                    TextButton(
                      onPressed: _processing
                          ? null
                          : () => setState(() => _avatar = null),
                      style: TextButton.styleFrom(foregroundColor: c.danger),
                      child: const Text('Remove'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                maxLength: 30,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
                onFieldSubmitted: (_) => _save(),
                style: tt.bodyLarge,
                decoration: brewInput(
                  context,
                  label: 'Your name',
                  counterText: '',
                ),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Please enter a name' : null,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: (_saving || _processing) ? null : _save,
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
