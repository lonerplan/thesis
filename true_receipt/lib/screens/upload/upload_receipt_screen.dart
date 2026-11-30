import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../services/image_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/wallet_selector.dart';

/// Lets the user choose an e-wallet and upload a receipt screenshot from their gallery.
class UploadReceiptScreen extends StatefulWidget {
  const UploadReceiptScreen({super.key});

  @override
  State<UploadReceiptScreen> createState() => _UploadReceiptScreenState();
}

class _UploadReceiptScreenState extends State<UploadReceiptScreen> {
  final ImageService _imageService = ImageService();
  String _selectedWallet = '';
  XFile? _selectedImage;
  bool _isLoading = false;

  /// Opens the device gallery and stores the selected image for later preview.
  Future<void> _pickImage() async {
    setState(() => _isLoading = true);
    final image = await _imageService.pickFromGallery();
    if (!mounted) {
      return;
    }
    setState(() {
      _selectedImage = image;
      _isLoading = false;
    });
  }

  /// Removes the current selected image and clears the preview state.
  void _removeImage() {
    setState(() => _selectedImage = null);
  }

  /// Validates wallet and image selection before navigating to the preview screen.
  void _handleAnalyze() {
    if (_selectedWallet.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an e-wallet before continuing.')),
      );
      return;
    }

    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a receipt screenshot.')),
      );
      return;
    }

    Navigator.of(context).pushNamed(
      AppRoutes.receiptPreview,
      arguments: {
        'walletName': _selectedWallet,
        'imagePath': _selectedImage!.path,
        'imageName': _selectedImage!.name,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Receipt'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select the e-wallet platform and upload its payment receipt screenshot.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'E-wallet',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: WalletSelector(
                      label: 'GCash',
                      isSelected: _selectedWallet == 'GCash',
                      onTap: () => setState(() => _selectedWallet = 'GCash'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: WalletSelector(
                      label: 'Maya',
                      isSelected: _selectedWallet == 'Maya',
                      onTap: () => setState(() => _selectedWallet = 'Maya'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: WalletSelector(
                      label: 'GoTyme',
                      isSelected: _selectedWallet == 'GoTyme',
                      onTap: () => setState(() => _selectedWallet = 'GoTyme'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: _selectedImage == null
                    ? GestureDetector(
                        onTap: _pickImage,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.upload_file_outlined, size: 48, color: AppColors.primary),
                            const SizedBox(height: 16),
                            Text(
                              'Upload Receipt Screenshot',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Select an image from your gallery',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.secondaryText,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Supported formats: JPG, JPEG, PNG',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.secondaryText,
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: CustomButton(
                                label: 'Choose from Gallery',
                                onPressed: _pickImage,
                                isLoading: _isLoading,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.file(
                              File(_selectedImage!.path),
                              height: 240,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _selectedImage!.name,
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: CustomButton(
                                  label: 'Replace Image',
                                  onPressed: _pickImage,
                                  isPrimary: false,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: CustomButton(
                                  label: 'Remove',
                                  onPressed: _removeImage,
                                  isPrimary: false,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 26),
              CustomButton(
                label: 'Analyze Receipt',
                onPressed: _handleAnalyze,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
