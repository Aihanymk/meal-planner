import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../dish_photo_model.dart';

class DishPhotoField extends StatefulWidget {
  const DishPhotoField({super.key, required this.planId});

  final String planId;

  @override
  State<DishPhotoField> createState() => _DishPhotoFieldState();
}

class _DishPhotoFieldState extends State<DishPhotoField> {
  bool _busy = false;

  Future<void> _take() async {
    final model = context.read<DishPhotoModel>();
    final messenger = ScaffoldMessenger.of(context);
    final status = await Permission.camera.request();
    if (!mounted) return;
    if (status.isPermanentlyDenied) {
      final open = await confirm(
        context,
        title: 'The camera is off',
        message: 'Allow the camera for Meal Planner in Settings to take a photo of the dish.',
        yes: 'Open Settings',
      );
      if (open) await openAppSettings();
      return;
    }
    if (!status.isGranted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No camera permission, no photo')),
      );
      return;
    }
    XFile? shot;
    try {
      shot = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1200,
        imageQuality: 80,
      );
    } on PlatformException {
      messenger.showSnackBar(
        const SnackBar(content: Text('The camera is not available')),
      );
      return;
    }
    if (shot == null) return;
    setState(() => _busy = true);
    try {
      await model.setPhoto(widget.planId, shot.path);
    } on FileSystemException {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save the photo')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    final model = context.read<DishPhotoModel>();
    final yes = await confirm(
      context,
      title: 'Remove the photo?',
      message: 'The photo will be deleted from this phone.',
      yes: 'Remove',
    );
    if (yes) await model.remove(widget.planId);
  }

  @override
  Widget build(BuildContext context) {
    final path = context.select((DishPhotoModel m) => m.pathFor(widget.planId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Photo of the dish',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (path != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(path),
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox(
                height: 200,
                child: Center(child: Icon(Icons.broken_image_outlined)),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : _take,
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(path == null ? 'Take a photo' : 'Retake'),
            ),
            if (path != null)
              TextButton.icon(
                onPressed: _busy ? null : _remove,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove'),
              ),
          ],
        ),
      ],
    );
  }
}
