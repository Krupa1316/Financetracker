import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/wishlist_item.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';

class WishlistForm extends StatefulWidget {
  final WishlistItem? item;
  final VoidCallback onSaved;

  const WishlistForm({
    Key? key,
    this.item,
    required this.onSaved,
  }) : super(key: key);

  @override
  State<WishlistForm> createState() => _WishlistFormState();
}

class _WishlistFormState extends State<WishlistForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _categoryController = TextEditingController();
  
  int _priorityLevel = 2;
  DateTime? _targetDate;
  bool _isLoading = false;

  final List<String> _categories = [
    'Electronics',
    'Clothing',
    'Books',
    'Home & Garden',
    'Sports & Fitness',
    'Travel',
    'Food & Dining',
    'Entertainment',
    'Health & Beauty',
    'Automotive',
    'Jewelry',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      final item = widget.item!;
      _titleController.text = item.title;
      _descriptionController.text = item.description;
      _priceController.text = item.estimatedPrice.toString();
      _categoryController.text = item.category;
      _priorityLevel = item.priorityLevel;
      _targetDate = item.targetDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _selectTargetDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (date != null) {
      setState(() => _targetDate = date);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final supabaseService = context.read<SupabaseService>();
      final authService = context.read<AuthService>();
      final userId = authService.currentUser!.id;

      final item = WishlistItem(
        id: widget.item?.id ?? '',
        userId: userId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        estimatedPrice: double.parse(_priceController.text),
        category: _categoryController.text.trim(),
        priorityLevel: _priorityLevel,
        targetDate: _targetDate,
        imageUrl: null,
        isCompleted: widget.item?.isCompleted ?? false,
        completedAt: widget.item?.completedAt,
        createdAt: widget.item?.createdAt ?? DateTime.now(),
      );

      if (widget.item != null) {
        await supabaseService.updateWishlistItem(item);
      } else {
        await supabaseService.addWishlistItem(item);
      }

      widget.onSaved();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.item != null 
                ? 'Wishlist item updated successfully'
                : 'Wishlist item added successfully'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving item: $e')),
        );
      }
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.item != null ? 'Edit Wishlist Item' : 'Add to Wishlist',
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Title
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Item Title',
                hintText: 'What do you want to buy?',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an item title';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Add details about the item',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            
            // Price
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Estimated Price',
                prefixText: '₹ ',
                prefixIcon: Icon(Icons.currency_rupee),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an estimated price';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                if (double.parse(value) <= 0) {
                  return 'Price must be greater than 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Category
            DropdownButtonFormField<String>(
              value: _categories.contains(_categoryController.text) 
                  ? _categoryController.text 
                  : null,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category),
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  _categoryController.text = value;
                }
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please select a category';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Priority
            Text(
              'Priority Level',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Low'),
                    selected: _priorityLevel == 1,
                    onSelected: (selected) {
                      if (selected) setState(() => _priorityLevel = 1);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('Medium'),
                    selected: _priorityLevel == 2,
                    onSelected: (selected) {
                      if (selected) setState(() => _priorityLevel = 2);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Text('High'),
                    selected: _priorityLevel == 3,
                    onSelected: (selected) {
                      if (selected) setState(() => _priorityLevel = 3);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Target Date
            InkWell(
              onTap: _selectTargetDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Target Date (optional)',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _targetDate != null
                          ? '${_targetDate!.day}/${_targetDate!.month}/${_targetDate!.year}'
                          : 'Select target date',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: _targetDate != null 
                            ? null 
                            : theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                    if (_targetDate != null)
                      IconButton(
                        onPressed: () => setState(() => _targetDate = null),
                        icon: const Icon(Icons.clear),
                        iconSize: 20,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Save Button
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(widget.item != null ? 'Update Item' : 'Add to Wishlist'),
            ),
          ],
        ),
      ),
    );
  }
}