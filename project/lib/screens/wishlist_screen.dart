import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/wishlist_item.dart';
import '../services/supabase_service.dart';
import '../widgets/wishlist_form.dart';
import '../utils/app_theme.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({Key? key}) : super(key: key);

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  List<WishlistItem> _wishlistItems = [];
  bool _isLoading = true;
  String _selectedFilter = 'pending';
  String _sortBy = 'date';

  @override
  void initState() {
    super.initState();
    _loadWishlistItems();
  }

  Future<void> _loadWishlistItems() async {
    try {
      setState(() => _isLoading = true);
      final supabaseService = context.read<SupabaseService>();
      
      bool? isCompleted;
      if (_selectedFilter == 'pending') {
        isCompleted = false;
      } else if (_selectedFilter == 'completed') {
        isCompleted = true;
      }
      
      final items = await supabaseService.getWishlistItems(
        isCompleted: isCompleted,
        sortBy: _sortBy,
        ascending: _sortBy == 'date' ? false : true,
      );
      
      setState(() {
        _wishlistItems = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading wishlist: $e')),
        );
      }
    }
  }

  void _showWishlistForm([WishlistItem? item]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => WishlistForm(
        item: item,
        onSaved: () {
          Navigator.pop(context);
          _loadWishlistItems();
        },
      ),
    );
  }

  void _completeWishlistItem(WishlistItem item) {
    showDialog(
      context: context,
      builder: (context) => _CompleteItemDialog(
        item: item,
        onCompleted: () {
          _loadWishlistItems();
        },
      ),
    );
  }

  void _deleteWishlistItem(WishlistItem item) async {
    try {
      final supabaseService = context.read<SupabaseService>();
      await supabaseService.deleteWishlistItem(item.id);
      _loadWishlistItems();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Wishlist item deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting item: $e')),
        );
      }
    }
  }

  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 1:
        return AppTheme.successColor;
      case 2:
        return AppTheme.accentColor;
      case 3:
        return AppTheme.errorColor;
      default:
        return AppTheme.accentColor;
    }
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedFilter = value);
        _loadWishlistItems();
      },
      child: AnimatedContainer(
        duration: AppTheme.animationFast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingM,
          vertical: AppTheme.spacingS,
        ),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppTheme.accentColor 
              : AppTheme.accentColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.accentColor.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.accentColor,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currencyFormat = NumberFormat.currency(symbol: '₹');

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/Gemini_Generated_Image_dy6wfcdy6wfcdy6w (1).png',
              height: 32,
            ),
            const SizedBox(width: 12),
            Text(
              'Wishlist',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: PopupMenuButton<String>(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.cardColor : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppTheme.borderColor : Colors.grey[300]!,
                  ),
                ),
                child: const Icon(Icons.sort, size: 20),
              ),
              onSelected: (value) {
                setState(() => _sortBy = value);
                _loadWishlistItems();
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              color: isDark ? AppTheme.cardColor : Colors.white,
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'date', child: Text('Sort by Date')),
                const PopupMenuItem(value: 'priority', child: Text('Sort by Priority')),
                const PopupMenuItem(value: 'price', child: Text('Sort by Price')),
                const PopupMenuItem(value: 'target_date', child: Text('Sort by Target Date')),
              ],
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadWishlistItems,
              child: Column(
                children: [
                  // Filter Chips
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingL,
                      vertical: AppTheme.spacingM,
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Filter: ',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingM),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _buildFilterChip('All', 'all'),
                                const SizedBox(width: AppTheme.spacingS),
                                _buildFilterChip('Pending', 'pending'),
                                const SizedBox(width: AppTheme.spacingS),
                                _buildFilterChip('Completed', 'completed'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Wishlist Items
                  Expanded(
                    child: _wishlistItems.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: AppTheme.errorColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    child: Icon(
                                      Icons.favorite_border,
                                      size: 64,
                                      color: AppTheme.errorColor,
                                    ),
                                  ),
                                  const SizedBox(height: 32),
                                  Text(
                                    'No wishlist items yet',
                                    style: theme.textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Add items you want to buy and track your spending goals. Set priorities and target dates to stay organized.',
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      height: 1.5,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 40),
                                  ElevatedButton.icon(
                                    onPressed: () => _showWishlistForm(),
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add First Item'),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spacingL,
                            ),
                            itemCount: _wishlistItems.length,
                            itemBuilder: (context, index) {
                              final item = _wishlistItems[index];
                              final priorityColor = _getPriorityColor(item.priorityLevel);
                              
                              return Container(
                                margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                                decoration: BoxDecoration(
                                  color: isDark ? AppTheme.cardColor : Colors.white,
                                  borderRadius: BorderRadius.circular(AppTheme.radiusL),
                                  border: Border.all(
                                    color: priorityColor.withOpacity(0.3),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(AppTheme.radiusL),
                                    onTap: () => _showWishlistForm(item),
                                    onLongPress: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          backgroundColor: isDark ? AppTheme.cardColor : Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(AppTheme.radiusL),
                                          ),
                                          title: const Text('Delete Item'),
                                          content: const Text('Are you sure you want to delete this wishlist item?'),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context),
                                              child: const Text('Cancel'),
                                            ),
                                            ElevatedButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                                _deleteWishlistItem(item);
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppTheme.errorColor,
                                              ),
                                              child: const Text('Delete'),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(AppTheme.spacingL),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 48,
                                                height: 48,
                                                decoration: BoxDecoration(
                                                  color: priorityColor,
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Icon(
                                                  item.isCompleted 
                                                      ? Icons.check_circle 
                                                      : Icons.favorite,
                                                  color: Colors.white,
                                                  size: 24,
                                                ),
                                              ),
                                              const SizedBox(width: AppTheme.spacingM),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      item.title,
                                                      style: theme.textTheme.titleLarge?.copyWith(
                                                        fontWeight: FontWeight.w700,
                                                        decoration: item.isCompleted 
                                                            ? TextDecoration.lineThrough 
                                                            : null,
                                                        color: theme.colorScheme.onSurface,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      currencyFormat.format(item.estimatedPrice),
                                                      style: theme.textTheme.titleMedium?.copyWith(
                                                        fontWeight: FontWeight.w600,
                                                        color: priorityColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (!item.isCompleted)
                                                ElevatedButton(
                                                  onPressed: () => _completeWishlistItem(item),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: priorityColor,
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 16,
                                                      vertical: 8,
                                                    ),
                                                    minimumSize: const Size(0, 36),
                                                  ),
                                                  child: const Text(
                                                    'Complete',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                          if (item.description.isNotEmpty) ...[
                                            const SizedBox(height: AppTheme.spacingM),
                                            Text(
                                              item.description,
                                              style: theme.textTheme.bodyMedium?.copyWith(
                                                color: theme.colorScheme.onSurfaceVariant,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                          const SizedBox(height: AppTheme.spacingM),
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 6,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: priorityColor.withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(16),
                                                ),
                                                child: Text(
                                                  item.priorityText,
                                                  style: theme.textTheme.bodySmall?.copyWith(
                                                    color: priorityColor,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: AppTheme.spacingS),
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 6,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppTheme.accentColor.withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(16),
                                                ),
                                                child: Text(
                                                  item.category,
                                                  style: theme.textTheme.bodySmall?.copyWith(
                                                    color: AppTheme.accentColor,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                              if (item.targetDate != null) ...[
                                                const Spacer(),
                                                Icon(
                                                  Icons.schedule,
                                                  size: 16,
                                                  color: theme.colorScheme.onSurfaceVariant,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  DateFormat('MMM dd').format(item.targetDate!),
                                                  style: theme.textTheme.bodySmall?.copyWith(
                                                    color: theme.colorScheme.onSurfaceVariant,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showWishlistForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _CompleteItemDialog extends StatefulWidget {
  final WishlistItem item;
  final VoidCallback onCompleted;

  const _CompleteItemDialog({
    required this.item,
    required this.onCompleted,
  });

  @override
  State<_CompleteItemDialog> createState() => _CompleteItemDialogState();
}

class _CompleteItemDialogState extends State<_CompleteItemDialog> {
  final _actualPriceController = TextEditingController();
  final _noteController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _actualPriceController.text = widget.item.estimatedPrice.toString();
    _noteController.text = 'Completed wishlist item: ${widget.item.title}';
  }

  @override
  void dispose() {
    _actualPriceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _completeItem() async {
    setState(() => _isLoading = true);

    try {
      final supabaseService = context.read<SupabaseService>();
      await supabaseService.completeWishlistItem(
        widget.item,
        actualPrice: double.tryParse(_actualPriceController.text),
        note: _noteController.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context);
        widget.onCompleted();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Item completed and added to expenses! Check Dashboard to see the transaction.'),
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error completing item: $e')),
        );
      }
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '₹');

    return AlertDialog(
      title: const Text('Complete Wishlist Item'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Mark "${widget.item.title}" as completed and add it to your expenses.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _actualPriceController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Actual Price',
              prefixText: '₹ ',
              hintText: 'Enter the actual amount spent',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              hintText: 'Add a note for the expense',
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _completeItem,
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Complete'),
        ),
      ],
    );
  }
}