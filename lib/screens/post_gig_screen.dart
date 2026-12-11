import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/gig.dart';
import '../widgets/gig_image.dart';

class PostGigScreen extends StatefulWidget {
  final Gig? gig;

  const PostGigScreen({super.key, this.gig});

  @override
  State<PostGigScreen> createState() => _PostGigScreenState();
}

class _PostGigScreenState extends State<PostGigScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _sellerController = TextEditingController();
  final _categoryController = TextEditingController();
  final _priceController = TextEditingController();
  final _deliveryController = TextEditingController();
  final _descriptionController = TextEditingController();
  Uint8List? _imageBytes;
  String? _imageFileName;

  @override
  void initState() {
    super.initState();
    final gig = widget.gig;
    if (gig == null) return;
    _titleController.text = gig.title;
    _sellerController.text = gig.seller;
    _categoryController.text = gig.category;
    _priceController.text = gig.price.toString();
    _deliveryController.text = gig.deliveryDays.toString();
    _descriptionController.text = gig.description;
    _imageBytes = gig.imageBytes;
    if (gig.imageBytes != null || gig.image != null) {
      _imageFileName = 'Current image';
    }
  }

  Future<void> _pickImage() async {
    final selectedFile = await FilePicker.pickFile(type: FileType.image);
    if (selectedFile == null) return;

    final bytes = await selectedFile.readAsBytes();
    if (!mounted) return;
    if (bytes.lengthInBytes > Gig.maxStoredImageBytes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose an image smaller than 512 KB.')),
      );
      return;
    }
    setState(() {
      _imageBytes = bytes;
      _imageFileName = selectedFile.name;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _sellerController.dispose();
    _categoryController.dispose();
    _priceController.dispose();
    _deliveryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.pop(
      context,
      Gig(
        id: widget.gig?.id,
        title: _titleController.text.trim(),
        seller: _sellerController.text.trim(),
        category: _categoryController.text.trim(),
        price: int.parse(_priceController.text.trim()),
        rating: widget.gig?.rating ?? 5.0,
        image: _imageBytes == null ? widget.gig?.image : null,
        imageBytes: _imageBytes ?? widget.gig?.imageBytes,
        deliveryDays: int.parse(_deliveryController.text.trim()),
        description: _descriptionController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.gig == null ? 'Post a Gig' : 'Edit Gig'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Gig Title',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Title is required'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sellerController,
                decoration: const InputDecoration(
                  labelText: 'Seller Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Seller name is required'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Category is required'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Price (\$)',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final price = int.tryParse(value?.trim() ?? '');
                  if (price == null) return 'Enter a valid number';
                  if (price < 5 || price > 10000) {
                    return 'Price must be between \$5 and \$10000';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _deliveryController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Delivery Days',
                  prefixIcon: Icon(Icons.timer),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final days = int.tryParse(value?.trim() ?? '');
                  if (days == null) return 'Enter a valid number';
                  if (days < 1 || days > 90) {
                    return 'Days must be between 1 and 90';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().length < 10
                    ? 'Description must be at least 10 characters'
                    : null,
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.teal),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: GigImage(
                    assetPath: _imageBytes == null ? widget.gig?.image : null,
                    imageBytes: _imageBytes ?? widget.gig?.imageBytes,
                    height: 150,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(_imageFileName ?? 'No image selected (optional)'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Choose Image'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.videocam),
                      label: const Text('Add Video'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: Text(widget.gig == null ? 'Post Gig' : 'Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
