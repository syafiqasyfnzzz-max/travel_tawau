// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/config/app_config.dart';
import 'package:travel_tawau/models/destination.dart';
import 'package:travel_tawau/providers/destination_provider.dart';
import 'package:travel_tawau/providers/category_provider.dart';
import 'package:travel_tawau/widgets/custom_button.dart';
import 'package:travel_tawau/utils/validator.dart';

/// Edit Listing Screen - Hybrid System (Existing + Gallery + Google Drive URL)
class EditListingScreen extends StatefulWidget {
  final Destination destination;

  const EditListingScreen({super.key, required this.destination});

  @override
  State<EditListingScreen> createState() => _EditListingScreenState();
}

class _EditListingScreenState extends State<EditListingScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _durationController;
  late final TextEditingController _distanceController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _addressController;
  late final TextEditingController _latController;
  late final TextEditingController _lngController;
  final _imageUrlController = TextEditingController();
  late final TextEditingController _priceController;
  late final TextEditingController _mapsUrlController;

  late int _selectedCategoryId;
  late String _selectedDifficulty;
  late String _selectedStatus;
  
  // New mixed images (XFile or String URL)
  final List<dynamic> _newImages = [];
  final List<String> _deletedExistingImages = [];
  // Cache web image bytes for XFile previews
  final Map<String, Uint8List> _webImageCache = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final d = widget.destination;
    _nameController = TextEditingController(text: d.destinationName);
    _descriptionController = TextEditingController(text: d.description);
    _durationController = TextEditingController(text: d.duration ?? '');
    _distanceController = TextEditingController(text: d.distance ?? '');
    _whatsappController = TextEditingController(text: d.whatsappContact ?? '');
    _addressController = TextEditingController(text: d.address ?? '');
    _latController =
        TextEditingController(text: d.locationLat?.toString() ?? '');
    _lngController =
        TextEditingController(text: d.locationLng?.toString() ?? '');
    _priceController =
        TextEditingController(text: d.price?.toString() ?? '');
    _selectedCategoryId = d.categoryId;
    _selectedDifficulty = d.difficultyLevel;
    _selectedStatus = d.status;
    _mapsUrlController = TextEditingController(text: d.mapsUrl ?? '');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadCategories();
    });
  }

  /// Check if selected category is hiking-related
  bool get _isHikingCategory {
    final cat = context.read<CategoryProvider>().getCategoryById(_selectedCategoryId);
    if (cat != null) return cat.categoryName.toLowerCase().contains('hiking');
    // Fallback: check from destination data
    return widget.destination.categoryName.toLowerCase().contains('hiking');
  }
  
  /// Get price unit based on category
  String _getPriceUnit() {
    final cat = context.read<CategoryProvider>().getCategoryById(_selectedCategoryId);
    String name = '';
    if (cat != null) {
      name = cat.categoryName.toLowerCase();
    } else {
      name = widget.destination.categoryName.toLowerCase();
    }
    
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
      if (kIsWeb) {
        for (final xfile in results) {
          final bytes = await xfile.readAsBytes();
          _webImageCache[xfile.path] = bytes;
        }
      }
      setState(() => _newImages.addAll(results));
    }
  }

  void _addImageUrl() {
    final raw = _imageUrlController.text.trim();
    if (raw.isEmpty) return;
    final resolved = AppConfig.imageUrl(raw);
    if (!_newImages.contains(resolved)) {
      setState(() => _newImages.add(resolved));
    }
    _imageUrlController.clear();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Filter existing images
    final currentImages = widget.destination.images
        .where((img) => !_deletedExistingImages.contains(img))
        .toList();
    
    // Total images check
    if (currentImages.isEmpty && _newImages.isEmpty) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Destination must have at least one image'), backgroundColor: AppTheme.error),
      );
      return;
    }

    // If not hiking, keep existing difficulty or default to 'Medium'
    final difficulty = _isHikingCategory ? _selectedDifficulty : 'Medium';

    final catProv = context.read<CategoryProvider>();
    final selectedCat = catProv.getCategoryById(_selectedCategoryId);

    // Convert new images for upload
    final List<dynamic> imageItems = [];
    for (final e in _newImages) {
      if (e is XFile) {
        final bytes = _webImageCache[e.path] ?? await e.readAsBytes();
        final name = '${DateTime.now().millisecondsSinceEpoch}_${e.name}';
        imageItems.add({'bytes': bytes, 'name': name});
      } else {
        imageItems.add(e.toString());
      }
    }

    final result = await context.read<DestinationProvider>().updateDestination(
          id: widget.destination.id,
          name: _nameController.text.trim(),
          categoryId: _selectedCategoryId,
          categoryName: selectedCat?.categoryName,
          difficulty: difficulty,
          description: _descriptionController.text.trim(),
          duration: _durationController.text.trim().isNotEmpty ? _durationController.text.trim() : null,
          distance: _distanceController.text.trim().isNotEmpty ? _distanceController.text.trim() : null,
          whatsappContact: _whatsappController.text.trim().isNotEmpty ? _whatsappController.text.trim() : null,
          address: _addressController.text.trim().isNotEmpty ? _addressController.text.trim() : null,
          lat: _latController.text.trim().isNotEmpty ? double.tryParse(_latController.text.trim()) : null,
          lng: _lngController.text.trim().isNotEmpty ? double.tryParse(_lngController.text.trim()) : null,
          status: _selectedStatus,
          price: _priceController.text.trim().isNotEmpty ? double.tryParse(_priceController.text.trim()) : null,
          priceUnit: _getPriceUnit(),
          imagePaths: imageItems,
          existingImages: currentImages,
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
        final bytes = _webImageCache[item.path];
        if (bytes != null) {
          return Image.memory(bytes, fit: BoxFit.cover, width: double.infinity, height: double.infinity);
        }
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      } else {
        return Image.file(File(item.path), fit: BoxFit.cover, width: double.infinity, height: double.infinity);
      }
    }
    // String URL — use Image.network with web fallback for CORS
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
    final currentImages = widget.destination.images
        .where((img) => !_deletedExistingImages.contains(img))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Destination'),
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
            // ── Hybrid Image Section ───────────────────────
            Container(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickImages,
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Gallery'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _imageUrlController,
                          decoration: InputDecoration(
                            labelText: 'GDrive URL',
                            hintText: 'Paste link...',
                            suffixIcon: IconButton(icon: const Icon(Icons.add), onPressed: _addImageUrl),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Unified Grid Preview (existing + new images)
            if (currentImages.isNotEmpty || _newImages.isNotEmpty)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: currentImages.length + _newImages.length,
                itemBuilder: (context, index) {
                  final bool isExisting = index < currentImages.length;
                  final dynamic item = isExisting 
                      ? currentImages[index] 
                      : _newImages[index - currentImages.length];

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
                          onTap: () {
                            if (isExisting) {
                              setState(() => _deletedExistingImages.add(item));
                            } else {
                              setState(() => _newImages.removeAt(index - currentImages.length));
                            }
                          },
                          child: Container(
                            decoration: const BoxDecoration(color: AppTheme.error, shape: BoxShape.circle),
                            child: const Icon(Icons.close, size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                      // Label badge
                      if (isExisting)
                        Positioned(
                          bottom: 2,
                          left: 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('Existing', style: TextStyle(color: Colors.white, fontSize: 9)),
                          ),
                        ),
                    ],
                  );
                },
              ),

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            // ── Form Fields ──────────────────────────────────────────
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
                  onChanged: (val) => setState(() {
                    _selectedCategoryId = val!;
                    // Reset difficulty when switching away from hiking
                    if (!_isHikingCategory) {
                      _selectedDifficulty = 'Medium';
                    }
                  }),
                  validator: (val) => val == null ? 'Please select a category' : null,
                );
              },
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(labelText: 'Status', prefixIcon: Icon(Icons.info_outline)),
              items: ['Open Now', 'Closed', 'Coming Soon'].map((s) {
                return DropdownMenuItem(value: s, child: Text(s));
              }).toList(),
              onChanged: (val) => setState(() => _selectedStatus = val!),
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
                    decoration: const InputDecoration(labelText: 'Duration', prefixIcon: Icon(Icons.timer_outlined)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _distanceController,
                    decoration: const InputDecoration(labelText: 'Distance', prefixIcon: Icon(Icons.map_outlined)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _whatsappController,
              decoration: const InputDecoration(labelText: 'WhatsApp Contact', prefixIcon: Icon(Icons.phone)),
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
              text: 'Update Destination',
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
