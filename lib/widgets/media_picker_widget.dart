import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../constants/app_strings.dart';

/// Media Picker Widget
/// 
/// Provides options to pick images, files, or record voice messages
/// Used in the chat screen for media attachments

class MediaPickerWidget extends StatelessWidget {
  final Function(String imagePath)? onImagePicked;
  final Function(String filePath)? onFilePicked;
  final Function(String voicePath)? onVoiceRecorded;

  const MediaPickerWidget({
    super.key,
    this.onImagePicked,
    this.onFilePicked,
    this.onVoiceRecorded,
  });

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    
    if (pickedFile != null && onImagePicked != null) {
      onImagePicked!(pickedFile.path);
    }
    
    if (context.mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _pickFile(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles();
    
    if (result != null && result.files.single.path != null && onFilePicked != null) {
      onFilePicked!(result.files.single.path!);
    }
    
    if (context.mounted) {
      Navigator.pop(context);
    }
  }

  void _showImageSourceDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.takePhoto),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text(AppStrings.takePhoto),
              onTap: () => _pickImage(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text(AppStrings.chooseFromGallery),
              onTap: () => _pickImage(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  void _showMediaOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text(AppStrings.takePhoto),
              onTap: () => _showImageSourceDialog(context),
            ),
            ListTile(
              leading: const Icon(Icons.attach_file),
              title: const Text(AppStrings.chooseFile),
              onTap: () => _pickFile(context),
            ),
            ListTile(
              leading: const Icon(Icons.mic),
              title: const Text(AppStrings.recordVoice),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement voice recording
                if (onVoiceRecorded != null) {
                  // Placeholder for voice recording
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.attach_file),
      onPressed: () => _showMediaOptions(context),
    );
  }
}
