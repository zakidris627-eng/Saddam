import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:saddam_gym_admin/content/content_models.dart';
import 'package:saddam_gym_admin/content/content_repository.dart';

/// نموذج موحد لإضافة أو تعديل آلة / منتج / إعلان مع إمكانية رفع الصورة إلى Storage.
class ContentFormScreen extends StatefulWidget {
  final ContentKind kind;
  final ContentRepository repository;
  final dynamic existingItem;
  final VoidCallback onSaved;

  const ContentFormScreen({
    super.key,
    required this.kind,
    required this.repository,
    this.existingItem,
    required this.onSaved,
  });

  @override
  State<ContentFormScreen> createState() => _ContentFormScreenState();
}

class _ContentFormScreenState extends State<ContentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _notesController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  DateTime _publishedAt = DateTime.now();

  bool _available = true;
  String? _imageUrl;
  String? _imagePath;
  bool _isLoading = false;
  XFile? _pickedImage;

  @override
  void initState() {
    super.initState();
    if (widget.existingItem != null) {
      _nameController.text = widget.existingItem.name;
      _imageUrl = widget.existingItem.imageUrl;
      _imagePath = widget.existingItem.imagePath;

      if (widget.existingItem is GymMachine) {
        _categoryController.text = widget.existingItem.category;
        _notesController.text = widget.existingItem.notes ?? '';
      } else if (widget.existingItem is GymProduct) {
        _categoryController.text = widget.existingItem.category;
        _priceController.text = widget.existingItem.price.toStringAsFixed(2);
        _available = widget.existingItem.available;
        _descriptionController.text = widget.existingItem.description ?? '';
      } else if (widget.existingItem is GymAnnouncement) {
        _titleController.text = widget.existingItem.title;
        _bodyController.text = widget.existingItem.body;
        _publishedAt = widget.existingItem.publishedAt;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _notesController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked != null) {
      setState(() => _pickedImage = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? finalImageUrl = _imageUrl;
      String? finalImagePath = _imagePath;

      if (_pickedImage != null) {
        final bytes = await _pickedImage!.readAsBytes();
        final uploadedUrl = await widget.repository.uploadImage(
          bucket: widget.kind.bucket,
          folder: widget.kind.folder,
          bytes: bytes,
          contentType: 'image/jpeg',
        );
        finalImageUrl = uploadedUrl;
        finalImagePath = contentObjectPath(uploadedUrl, widget.kind.bucket);
      }

      switch (widget.kind) {
        case ContentKind.machine:
          await widget.repository.saveMachine(
            id: widget.existingItem?.id,
            name: _nameController.text,
            category: _categoryController.text,
            notes: _notesController.text.isEmpty ? null : _notesController.text,
            imageUrl: finalImageUrl,
            imagePath: finalImagePath,
          );
        case ContentKind.product:
          await widget.repository.saveProduct(
            id: widget.existingItem?.id,
            name: _nameController.text,
            price: double.tryParse(_priceController.text) ?? 0,
            available: _available,
            description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
            imageUrl: finalImageUrl,
            imagePath: finalImagePath,
          );
        case ContentKind.announcement:
          await widget.repository.saveAnnouncement(
            id: widget.existingItem?.id,
            title: _titleController.text,
            body: _bodyController.text,
            publishedAt: _publishedAt,
            imageUrl: finalImageUrl,
            imagePath: finalImagePath,
          );
      }

      if (mounted) {
        widget.onSaved();
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل الحفظ: $e'), backgroundColor: const Color(0xFFEF4444)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      builder: (context, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF18181B),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Form(
            key: _formKey,
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.all(24),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.existingItem == null ? 'إضافة ${widget.kind.singularLabel}' : 'تعديل ${widget.kind.singularLabel}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF9CA3AF)),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'الاسم',
                    prefixIcon: Icon(Icons.label),
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'الاسم مطلوب' : null,
                ),
                const SizedBox(height: 16),
                if (widget.kind == ContentKind.machine) ...[
                  TextFormField(
                    controller: _categoryController,
                    decoration: const InputDecoration(
                      labelText: 'التصنيف',
                      prefixIcon: Icon(Icons.category),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'التصنيف مطلوب' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات',
                      prefixIcon: Icon(Icons.note),
                    ),
                    maxLines: 3,
                  ),
                ],
                if (widget.kind == ContentKind.product) ...[
                  TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'السعر',
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'السعر مطلوب' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'الوصف (اختياري)',
                      prefixIcon: Icon(Icons.description),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('متوفر للبيع'),
                    value: _available,
                    onChanged: (v) => setState(() => _available = v),
                    activeColor: const Color(0xFFD9212E),
                  ),
                ],
                if (widget.kind == ContentKind.announcement) ...[
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'عنوان الإعلان',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'العنوان مطلوب' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _bodyController,
                    decoration: const InputDecoration(
                      labelText: 'نص الإعلان',
                      prefixIcon: Icon(Icons.message),
                    ),
                    maxLines: 4,
                    validator: (v) => v == null || v.isEmpty ? 'النص مطلوب' : null,
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: const Text('تاريخ النشر'),
                    trailing: Text(_publishedAt.toLocal().toString().substring(0, 16)),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _publishedAt,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setState(() => _publishedAt = picked);
                      }
                    },
                  ),
                ],
                const SizedBox(height: 24),
                // عرض الصورة الحالية إن وُجدت
                if (_imageUrl != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(_imageUrl!, height: 120, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 16),
                ],
                ElevatedButton.icon(
                  icon: const Icon(Icons.image),
                  label: const Text('اختيار صورة'),
                  onPressed: _pickImage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD9212E),
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD9212E),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                          )
                        : const Text('حفظ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}
