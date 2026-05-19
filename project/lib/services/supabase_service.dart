import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction.dart';
import '../models/group.dart';
import '../models/wishlist_item.dart';

class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Transactions
  Future<List<Transaction>> getTransactions() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final response = await _supabase
        .from('transactions')
        .select()
        .eq('user_id', userId)
        .order('date', ascending: false);

    return response.map<Transaction>((json) => Transaction.fromJson(json)).toList();
  }

  Future<Transaction> addTransaction(Transaction transaction) async {
    final data = transaction.toJson();
    // Remove empty ID to let database generate it
    if (data['id'] == null || data['id'] == '') {
      data.remove('id');
    }
    
    final response = await _supabase
        .from('transactions')
        .insert(data)
        .select()
        .single();

    return Transaction.fromJson(response);
  }

  Future<Transaction> updateTransaction(Transaction transaction) async {
    final response = await _supabase
        .from('transactions')
        .update(transaction.toJson())
        .eq('id', transaction.id)
        .select()
        .single();

    return Transaction.fromJson(response);
  }

  Future<void> deleteTransaction(String id) async {
    await _supabase.from('transactions').delete().eq('id', id);
  }

  // Groups
  Future<List<Group>> getUserGroups() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    // Get group IDs where user is a member
    final memberResponse = await _supabase
        .from('group_members')
        .select('group_id')
        .eq('user_id', userId);

    final groupIds = memberResponse.map((row) => row['group_id']).toList();
    
    if (groupIds.isEmpty) return [];

    // Get groups by IDs
    final groupsResponse = await _supabase
        .from('groups')
        .select()
        .inFilter('id', groupIds)
        .order('created_at', ascending: false);

    return groupsResponse.map<Group>((json) => Group.fromJson(json)).toList();
  }

  Future<Group> createGroup(String name) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final response = await _supabase
        .from('groups')
        .insert({
          'name': name,
          'created_by': userId,
        })
        .select()
        .single();

    // Add creator as a group member
    await _supabase.from('group_members').insert({
      'group_id': response['id'],
      'user_id': userId,
    });

    return Group.fromJson(response);
  }

  Future<void> joinGroup(String groupId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    await _supabase.from('group_members').insert({
      'group_id': groupId,
      'user_id': userId,
    });
  }

  Future<List<GroupMember>> getGroupMembers(String groupId) async {
    final response = await _supabase
        .from('group_members')
        .select('*, user:users(*)')
        .eq('group_id', groupId);

    return response.map<GroupMember>((json) => GroupMember.fromJson(json)).toList();
  }

  // Group Goals
  Future<List<GroupGoal>> getGroupGoals(String groupId, {
    String? sortBy,
    bool ascending = true,
    int? priorityFilter,
    String? userFilter,
  }) async {
    dynamic queryBuilder = _supabase
        .from('group_goals')
        .select('*, creator:users(*)')
        .eq('group_id', groupId);

    if (priorityFilter != null) {
      queryBuilder = queryBuilder.eq('priority_level', priorityFilter);
    }

    if (userFilter != null) {
      queryBuilder = queryBuilder.eq('user_id', userFilter);
    }

    switch (sortBy) {
      case 'date':
        queryBuilder = queryBuilder.order('created_at', ascending: ascending);
        break;
      case 'priority':
        queryBuilder = queryBuilder.order('priority_level', ascending: ascending);
        break;
      case 'amount':
        queryBuilder = queryBuilder.order('target_amount', ascending: ascending);
        break;
      default:
        queryBuilder = queryBuilder.order('created_at', ascending: false);
    }

    final response = await queryBuilder;
    return response.map<GroupGoal>((json) => GroupGoal.fromJson(json)).toList();
  }

  Future<GroupGoal> createGroupGoal({
    required String groupId,
    required String title,
    required double targetAmount,
    required int priorityLevel,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final response = await _supabase
        .from('group_goals')
        .insert({
          'group_id': groupId,
          'user_id': userId,
          'title': title,
          'target_amount': targetAmount,
          'priority_level': priorityLevel,
        })
        .select('*, creator:users(*)')
        .single();

    return GroupGoal.fromJson(response);
  }

  Future<GroupGoal> updateGroupGoal(GroupGoal goal) async {
    final response = await _supabase
        .from('group_goals')
        .update(goal.toJson())
        .eq('id', goal.id)
        .select('*, creator:users(*)')
        .single();

    return GroupGoal.fromJson(response);
  }

  Future<void> deleteGroupGoal(String id) async {
    await _supabase.from('group_goals').delete().eq('id', id);
  }

  // Real-time subscriptions
  RealtimeChannel subscribeToGroupGoals(String groupId, Function(List<GroupGoal>) onData) {
    final channel = _supabase.channel('group_goals_$groupId');
    
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'group_goals',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'group_id',
        value: groupId,
      ),
      callback: (payload) async {
        // Refresh goals when changes occur
        final goals = await getGroupGoals(groupId);
        onData(goals);
      },
    );

    channel.subscribe();
    return channel;
  }

  // Wishlist methods
  Future<List<WishlistItem>> getWishlistItems({
    bool? isCompleted,
    String? sortBy,
    bool ascending = true,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    dynamic query = _supabase
        .from('wishlist_items')
        .select()
        .eq('user_id', userId);

    if (isCompleted != null) {
      query = query.eq('is_completed', isCompleted);
    }

    switch (sortBy) {
      case 'date':
        query = query.order('created_at', ascending: ascending);
        break;
      case 'priority':
        query = query.order('priority_level', ascending: ascending);
        break;
      case 'price':
        query = query.order('estimated_price', ascending: ascending);
        break;
      case 'target_date':
        query = query.order('target_date', ascending: ascending);
        break;
      default:
        query = query.order('created_at', ascending: false);
    }

    final response = await query;
    return response.map<WishlistItem>((json) => WishlistItem.fromJson(json)).toList();
  }

  Future<WishlistItem> addWishlistItem(WishlistItem item) async {
    final data = item.toJson();
    // Remove empty ID to let database generate it
    if (data['id'] == null || data['id'] == '') {
      data.remove('id');
    }
    
    final response = await _supabase
        .from('wishlist_items')
        .insert(data)
        .select()
        .single();

    return WishlistItem.fromJson(response);
  }

  Future<WishlistItem> updateWishlistItem(WishlistItem item) async {
    final response = await _supabase
        .from('wishlist_items')
        .update(item.toJson())
        .eq('id', item.id)
        .select()
        .single();

    return WishlistItem.fromJson(response);
  }

  Future<void> deleteWishlistItem(String id) async {
    await _supabase.from('wishlist_items').delete().eq('id', id);
  }

  Future<WishlistItem> completeWishlistItem(WishlistItem item, {
    double? actualPrice,
    String? note,
  }) async {
    // Mark wishlist item as completed
    final completedItem = item.copyWith(
      isCompleted: true,
      completedAt: DateTime.now(),
    );

    final updatedItem = await updateWishlistItem(completedItem);

    // Create a transaction for the expense
    final userId = _supabase.auth.currentUser?.id;
    if (userId != null) {
      final transaction = Transaction(
        id: '',
        userId: userId,
        amount: actualPrice ?? item.estimatedPrice,
        type: 'expense',
        category: item.category,
        note: note ?? 'Completed wishlist item: ${item.title}',
        date: DateTime.now(),
        createdAt: DateTime.now(),
      );

      await addTransaction(transaction);
    }

    return updatedItem;
  }
}