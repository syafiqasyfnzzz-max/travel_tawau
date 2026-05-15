// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/config/app_config.dart';
import 'package:travel_tawau/providers/destination_provider.dart';
import 'package:travel_tawau/providers/category_provider.dart';
import 'package:travel_tawau/widgets/custom_button.dart';
import 'package:travel_tawau/utils/validator.dart';

/// Add Listing Screen - Hybrid System (Gallery + Google Drive URL)
class AddListingScreen extends StatefulWidget {
  const AddListingScreen({super.key});

  @override
  State<AddListingScreen> createState() => _AddListingScreenState();
}

class _AddListingScreenState extends State<AddListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();
  final _distanceController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _addressController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _priceController = TextEditingController();
  final _mapsUrlController = TextEditingController();
  int? _selectedCategoryId;
  String _selectedDifficulty = 'Medium';
  
  // Mixed images: can be XFile (local) or String (URL)
  final List<dynamic> _images = [];
  // Cache web image bytes for XFile previews (web can't use Image.file)
  final Map<String, Uint8List> _webImageCache = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadCategories();
    });
  }

  /// Check if selected category is hiking-related
  bool get _isHikingCategory {
    if (_selectedCategoryId == null) return false;
    final cat = context.read<CategoryProvider>().getCategoryById(_selectedCategoryId!);
    return cat != null && cat.categoryName.toLowerCase().contains('hiking');
  }
  
  /// Get price unit based on category
  String _getPriceUnit() {
    if (_selectedCategoryId == null) return '';
    final cat = context.read<CategoryProvider>().getCategoryById(_selectedCategoryId!);
    if (cat == null) return '';
    
    final name = cat.categoryName.toLowerCase();
    if (name.contains('homestay')) return 'per night';
    if (name.contains('camping')) return 'per people';
    if (name.contains('hiking')) return 'per people';
    if (name.contains('beach')) return 'per car';
    return 'per entry';
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final results = await picker.pickMultiImage();
    if (results.isNotEmpty) {
      // On web, pre-cache the bytes for preview
      if (kIsWeb) {
        for (final xfile in results) {
          final bytes = await xfile.readAsBytes();
          _webImageCache[xfile.path] = bytes;
        }
      }
      setState(() => _images.addAll(results));
    }
  }

  void _addImageUrl() {
    final raw = _imageUrlController.text.trim();
    if (raw.isEmpty) return;
    final resolved = AppConfig.imageUrl(raw);
    if (!_images.contains(resolved)) {
      setState(() => _images.add(resolved));
    }
    _imageUrlController.clear();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category'), backgroundColor: AppTheme.error),
      );
      return;
    }
    if (_images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one image'), backgroundColor: AppTheme.error),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Convert mixed list for service:
    // XFile → Map with bytes (works on both web and mobile)
    // String URL → passed as-is
    final List<dynamic> imageItems = [];
    for (final e in _images) {
      if (e is XFile) {
        final bytes = _webImageCache[e.path] ?? await e.readAsBytes();
        final name = '${DateTime.now().millisecondsSinceEpoch}_${e.name}';
        imageItems.add({'bytes': bytes, 'name': name});
      } else {
        imageItems.add(e.toString());
      }
    }

    // If not hiking, default difficulty to 'Medium' (won't be displayed)
    final difficulty = _isHikingCategory ? _selectedDifficulty : 'Medium';

    final result = await context.read<DestinationProvider>().createDestination(
          name: _nameController.text.trim(),
          categoryId: _selectedCategoryId!,
          categoryName: context
              .read<CategoryProvider>()
              .categories
              .firstWhere((c) => c.categoryId == _selectedCategoryId)
              .categoryName,
          difficulty: difficulty,
          description: _descriptionController.text.trim(),
          duration: _durationController.text.trim().isNotEmpty ? _durationController.text.trim() : null,
          distance: _distanceController.text.trim().isNotEmpty ? _distanceController.text.trim() : null,
          whatsappContact: _whatsappController.text.trim().isNotEmpty ? _whatsappController.text.trim() : null,
          address: _addressController.text.trim().isNotEmpty ? _addressController.text.trim() : null,
          lat: _latController.text.trim().isNotEmpty ? double.tryParse(_latController.text.trim()) : null,
          lng: _lngController.text.trim().isNotEmpty ? double.tryParse(_lngController.text.trim()) : null,
          price: _priceController.text.trim().isNotEmpty ? double.tryParse(_priceController.text.trim()) : null,
          priceUnit: _getPriceUnit(),
          imagePaths: imageItems,
          mapsUrl: _mapsUrlController.text.trim().isNotEmpty
            ? _mapsUrlController.text.trim()
            : null,
        );

    setState(() => _isLoading = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Done'),
        backgroundColor: result['success'] == true ? AppTheme.success : AppTheme.error,
      ),
    );

    if (result['success'] == true) Navigator.pop(context, true);
  }

  /// Build a platform-aware image preview widget
  Widget _buildImagePreview(dynamic item) {
    if (item is XFile) {
      if (kIsWeb) {
        // On web: use cached bytes
        final bytes = _webImageCache[item.path];
        if (bytes != null) {
          return Image.memory(bytes, fit: BoxFit.cover, width: double.infinity, height: double.infinity);
        }
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      } else {
        // On mobile: use Image.file
        return Image.file(File(item.path), fit: BoxFit.cover, width: double.infinity, height: double.infinity);
      }
    }
    // String URL — use Image.network with web fallback
    return Image.network(
      item.toString(),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, color: AppTheme.grey400)),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _distanceController.dispose();
    _whatsappController.dispose();
    _addressController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _imageUrlController.dispose();
    _priceController.dispose();
    _mapsUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Destination'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => AppNav.adminBack(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          children: [
            // ── Hybrid Image Picker Section ───────────────────────
            Container(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  // Option 1: Gallery
                  InkWell(
                    onTap: _pickImages,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.primary, width: 2),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                        color: Colors.white,
                      ),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(Icons.photo_library, color: AppTheme.primary, size: 32),
                            const SizedBox(height: 8),
                            Text('Pick from Gallery', 
                              style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppTheme.primary)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('OR', style: TextStyle(color: AppTheme.grey500)),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Option 2: Google Drive URL
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _imageUrlController,
                          decoration: InputDecoration(
                            labelText: 'Paste GDrive URL',
                            hintText: 'https://drive.google.com/...',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSmall)),
                            prefixIcon: const Icon(Icons.link),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _addImageUrl,
                        icon: const Icon(Icons.add),
                        style: IconButton.styleFrom(backgroundColor: AppTheme.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Combined Preview Grid
            if (_images.isNotEmpty) ...[
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: _images.length,
                itemBuilder: (context, index) {
                  final item = _images[index];
                  return Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                          border: Border.all(color: AppTheme.grey200),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                          child: _buildImagePreview(item),
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () => setState(() => _images.removeAt(index)),
                          child: Container(
                            decoration: const BoxDecoration(color: AppTheme.error, shape: BoxShape.circle),
                            child: const Icon(Icons.close, size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
            ],

            // ── Form Fields ────────────────────────────────────────
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Destination Name *', prefixIcon: Icon(Icons.title)),
              validator: Validator.required,
            ),
            const SizedBox(height: 12),

            Consumer<CategoryProvider>(
              builder: (context, catProv, _) {
                return DropdownButtonFormField<int>(
                  value: _selectedCategoryId,
                  decoration: const InputDecoration(labelText: 'Category *', prefixIcon: Icon(Icons.category_outlined)),
                  items: catProv.categories.map((cat) {
                    return DropdownMenuItem(value: cat.categoryId, child: Text(cat.categoryName));
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedCategoryId = val),
                  validator: (val) => val == null ? 'Please select a category' : null,
                );
              },
            ),
            const SizedBox(height: 12),

            // Price Field
            TextFormField(
              controller: _priceController,
              decoration: InputDecoration(
                labelText: 'Price', 
                hintText: 'e.g. 50', 
                prefixIcon: const Icon(Icons.attach_money),
                suffixText: _getPriceUnit(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),

            // Difficulty Level — only shown for Hiking Trails
            if (_isHikingCategory) ...[
              DropdownButtonFormField<String>(
                value: _selectedDifficulty,
                decoration: const InputDecoration(labelText: 'Difficulty Level', prefixIcon: Icon(Icons.trending_up)),
                items: ['Easy', 'Medium', 'Hard'].map((d) {
                  return DropdownMenuItem(value: d, child: Text(d));
                }).toList(),
                onChanged: (val) => setState(() => _selectedDifficulty = val!),
              ),
              const SizedBox(height: 12),
            ],

            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description *', prefixIcon: Icon(Icons.description_outlined)),
              maxLines: 4,
              validator: Validator.required,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _durationController,
                    decoration: const InputDecoration(labelText: 'Duration', hintText: '2-3 hours', prefixIcon: Icon(Icons.timer_outlined)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _distanceController,
                    decoration: const InputDecoration(labelText: 'Distance', hintText: '5km', prefixIcon: Icon(Icons.map_outlined)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _whatsappController,
              decoration: const InputDecoration(labelText: 'WhatsApp Contact', prefixIcon: Icon(Icons.phone), hintText: '60123456789'),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(labelText: 'Address', prefixIcon: Icon(Icons.location_on_outlined)),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _latController,
                    decoration: const InputDecoration(labelText: 'Latitude'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _lngController,
                    decoration: const InputDecoration(labelText: 'Longitude'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            TextFormField(
              controller: _mapsUrlController,
              decoration: const InputDecoration(
                labelText: 'Google Maps Link',
                prefixIcon: Icon(Icons.map_outlined),
                hintText: 'https://maps.app.goo.gl/...',
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),

            CustomButton(
              text: 'Save Destination',
              onPressed: _submit,
              isLoading: _isLoading,
              width: double.infinity,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
