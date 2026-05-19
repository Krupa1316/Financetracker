import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/group.dart';
import '../services/supabase_service.dart';

class GoalForm extends StatefulWidget {
  final String groupId;
  final GroupGoal? goal;
  final VoidCallback onSaved;

  const GoalForm({
    Key? key,
    required this.groupId,
    this.goal,
    required this.onSaved,
  }) : super(key: key);

  @override
  State<GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends State<GoalForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _targetAmountController = TextEditingController();
  final _currentAmountController = TextEditingController();
  
  int _priorityLevel = 2;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.goal != null) {
      final goal = widget.goal!;
      _titleController.text = goal.title;
      _targetAmountController.text = goal.targetAmount.toString();
      _currentAmountController.text = goal.currentAmount.toString();
      _priorityLevel = goal.priorityLevel;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetAmountController.dispose();
    _currentAmountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final supabaseService = context.read<SupabaseService>();

      if (widget.goal != null) {
        // Update existing goal
        final updatedGoal = GroupGoal(
          id: widget.goal!.id,
          groupId: widget.goal!.groupId,
          userId: widget.goal!.userId,
          title: _titleController.text.trim(),
          targetAmount: double.parse(_targetAmountController.text),
          currentAmount: double.parse(_currentAmountController.text),
          priorityLevel: _priorityLevel,
          createdAt: widget.goal!.createdAt,
          creator: widget.goal!.creator,
        );
        
        await supabaseService.updateGroupGoal(updatedGoal);
      } else {
        // Create new goal
        await supabaseService.createGroupGoal(
          groupId: widget.groupId,
          title: _titleController.text.trim(),
          targetAmount: double.parse(_targetAmountController.text),
          priorityLevel: _priorityLevel,
        );
      }

      widget.onSaved();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.goal != null 
                ? 'Goal updated successfully'
                : 'Goal created successfully'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving goal: $e')),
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
                    widget.goal != null ? 'Edit Goal' : 'Create Goal',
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
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Goal Title',
                hintText: 'e.g., Vacation Fund, Emergency Savings',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a goal title';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _targetAmountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Target Amount',
                prefixText: '₹ ',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a target amount';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                if (double.parse(value) <= 0) {
                  return 'Target amount must be greater than 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _currentAmountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Current Amount',
                prefixText: '₹ ',
                hintText: '0',
              ),
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  if (double.parse(value) < 0) {
                    return 'Amount cannot be negative';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(widget.goal != null ? 'Update Goal' : 'Create Goal'),
            ),
          ],
        ),
      ),
    );
  }
}