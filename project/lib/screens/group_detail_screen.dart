import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/group.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../widgets/goal_form.dart';
import '../widgets/group_members_widget.dart';

class GroupDetailScreen extends StatefulWidget {
  final Group group;

  const GroupDetailScreen({Key? key, required this.group}) : super(key: key);

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  List<GroupGoal> _goals = [];
  List<GroupMember> _members = [];
  bool _isLoading = true;
  String _sortBy = 'date';
  bool _ascending = false;
  int? _priorityFilter;
  String? _userFilter;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() => _isLoading = true);
      final supabaseService = context.read<SupabaseService>();
      
      final goals = await supabaseService.getGroupGoals(
        widget.group.id,
        sortBy: _sortBy,
        ascending: _ascending,
        priorityFilter: _priorityFilter,
        userFilter: _userFilter,
      );
      
      final members = await supabaseService.getGroupMembers(widget.group.id);
      
      setState(() {
        _goals = goals;
        _members = members;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  void _showGoalForm([GroupGoal? goal]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => GoalForm(
        groupId: widget.group.id,
        goal: goal,
        onSaved: () {
          Navigator.pop(context);
          _loadData();
        },
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter & Sort'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sort by:', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _sortBy,
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: 'date', child: Text('Date Created')),
                DropdownMenuItem(value: 'priority', child: Text('Priority')),
                DropdownMenuItem(value: 'amount', child: Text('Target Amount')),
              ],
              onChanged: (value) => setState(() => _sortBy = value!),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              title: const Text('Descending'),
              value: !_ascending,
              onChanged: (value) => setState(() => _ascending = !value!),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),
            Text('Filter by Priority:', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<int?>(
              value: _priorityFilter,
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: null, child: Text('All Priorities')),
                DropdownMenuItem(value: 1, child: Text('Low Priority')),
                DropdownMenuItem(value: 2, child: Text('Medium Priority')),
                DropdownMenuItem(value: 3, child: Text('High Priority')),
              ],
              onChanged: (value) => setState(() => _priorityFilter = value),
            ),
            const SizedBox(height: 16),
            Text('Filter by User:', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String?>(
              value: _userFilter,
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('All Users')),
                ..._members.map((member) => DropdownMenuItem(
                  value: member.userId,
                  child: Text(member.user?.name ?? 'Unknown'),
                )),
              ],
              onChanged: (value) => setState(() => _userFilter = value),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _loadData();
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateGoalPriority(GroupGoal goal, int newPriority) async {
    try {
      final supabaseService = context.read<SupabaseService>();
      final updatedGoal = GroupGoal(
        id: goal.id,
        groupId: goal.groupId,
        userId: goal.userId,
        title: goal.title,
        targetAmount: goal.targetAmount,
        currentAmount: goal.currentAmount,
        priorityLevel: newPriority,
        createdAt: goal.createdAt,
        creator: goal.creator,
      );
      
      await supabaseService.updateGroupGoal(updatedGoal);
      _loadData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating priority: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '₹');
    final currentUser = context.read<AuthService>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.group.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.group),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GroupMembersWidget(group: widget.group),
                ),
              );
            },
            tooltip: 'View Members',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: _goals.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.flag,
                              size: 80,
                              color: theme.colorScheme.onSurface.withOpacity(0.3),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'No Goals Yet',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: theme.colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Create your first shared financial goal to get started.',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.onSurface.withOpacity(0.5),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),
                            ElevatedButton.icon(
                              onPressed: () => _showGoalForm(),
                              icon: const Icon(Icons.add),
                              label: const Text('Create Goal'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: _goals.length,
                      itemBuilder: (context, index) {
                        final goal = _goals[index];
                        final creator = goal.creator;
                        final isCreator = currentUser?.id == goal.userId;
                        
                        Color cardColor = AppTheme.primaryColor;
                        if (creator != null) {
                          cardColor = AppTheme.getColorWithPriority(
                            creator.baseColor,
                            goal.priorityLevel,
                          );
                        }

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12.0),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: cardColor,
                                width: 2,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              goal.title,
                                              style: theme.textTheme.titleLarge?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Created by ${creator?.name ?? 'Unknown'}',
                                              style: theme.textTheme.bodySmall?.copyWith(
                                                color: cardColor,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cardColor.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: cardColor),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton<int>(
                                            value: goal.priorityLevel,
                                            isDense: true,
                                            onChanged: (value) {
                                              if (value != null) {
                                                _updateGoalPriority(goal, value);
                                              }
                                            },
                                            items: const [
                                              DropdownMenuItem(value: 1, child: Text('Low')),
                                              DropdownMenuItem(value: 2, child: Text('Medium')),
                                              DropdownMenuItem(value: 3, child: Text('High')),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Progress',
                                              style: theme.textTheme.bodySmall,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${currencyFormat.format(goal.currentAmount)} / ${currencyFormat.format(goal.targetAmount)}',
                                              style: theme.textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            LinearProgressIndicator(
                                              value: goal.progress,
                                              backgroundColor: cardColor.withOpacity(0.1),
                                              valueColor: AlwaysStoppedAnimation<Color>(cardColor),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Text(
                                        '${(goal.progress * 100).toInt()}%',
                                        style: theme.textTheme.titleLarge?.copyWith(
                                          color: cardColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        DateFormat('MMM dd, yyyy').format(goal.createdAt),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                      if (isCreator)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit, size: 20),
                                              onPressed: () => _showGoalForm(goal),
                                              color: cardColor,
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete, size: 20),
                                              onPressed: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    title: const Text('Delete Goal'),
                                                    content: const Text('Are you sure you want to delete this goal?'),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.pop(context),
                                                        child: const Text('Cancel'),
                                                      ),
                                                      TextButton(
                                                        onPressed: () async {
                                                          try {
                                                            final supabaseService = context.read<SupabaseService>();
                                                            await supabaseService.deleteGroupGoal(goal.id);
                                                            if (mounted) {
                                                              Navigator.pop(context);
                                                              _loadData();
                                                              ScaffoldMessenger.of(context).showSnackBar(
                                                                const SnackBar(content: Text('Goal deleted')),
                                                              );
                                                            }
                                                          } catch (e) {
                                                            if (mounted) {
                                                              Navigator.pop(context);
                                                              ScaffoldMessenger.of(context).showSnackBar(
                                                                SnackBar(content: Text('Error deleting goal: $e')),
                                                              );
                                                            }
                                                          }
                                                        },
                                                        child: const Text('Delete'),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                              color: AppTheme.errorColor,
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showGoalForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}