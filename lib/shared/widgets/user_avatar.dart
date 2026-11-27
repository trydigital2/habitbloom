import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.imagePath,
    this.radius = 24,
    this.onTap,
  });

  final String name;
  final String? imagePath;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    ImageProvider? image;
    if (imagePath != null && imagePath!.isNotEmpty) {
      image = imagePath!.startsWith('http')
          ? NetworkImage(imagePath!)
          : FileImage(File(imagePath!));
    }
    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
      backgroundImage: image,
      onBackgroundImageError: image == null ? null : (_, _) {},
      child: image == null
          ? Text(
              _initials(name),
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontSize: radius * 0.55,
                fontWeight: FontWeight.w800,
              ),
            )
          : null,
    );
    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }

  String _initials(String value) {
    final parts = value
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'HB';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : parts.first.length)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class EditableAvatar extends StatelessWidget {
  const EditableAvatar({
    super.key,
    required this.name,
    this.imagePath,
    required this.onEdit,
  });

  final String name;
  final String? imagePath;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        UserAvatar(name: name, imagePath: imagePath, radius: 48),
        Positioned(
          right: 0,
          bottom: 0,
          child: Material(
            color: Theme.of(context).colorScheme.primary,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onEdit,
              customBorder: const CircleBorder(),
              child: const Padding(
                padding: EdgeInsets.all(AppSpacing.sm),
                child: Icon(
                  Icons.camera_alt_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
