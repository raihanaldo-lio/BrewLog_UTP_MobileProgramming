import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/theme/brew_colors.dart';

/// Round profile picture; falls back to the first letter of the name.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.radius,
    required this.name,
    this.bytes,
  });

  final double radius;
  final String name;
  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim().characters.first.toUpperCase();
    final photo = bytes;
    return CircleAvatar(
      radius: radius,
      backgroundColor: c.accent,
      backgroundImage: photo == null ? null : MemoryImage(photo),
      child: photo == null
          ? Text(
              initial,
              style: context.tt.headlineMedium?.copyWith(
                fontSize: radius * 0.9,
                color: c.onAccentStrong,
              ),
            )
          : null,
    );
  }
}
