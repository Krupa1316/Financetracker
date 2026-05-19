import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/transaction.dart';
import '../services/supabase_service.dart';
import '../widgets/transaction_form.dart';
import '../widgets/theme_toggle_button.dart';
import '../widgets/image_background.dart';
import '../utils/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Transaction> _transactions = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';
  String _sortBy = 'date';

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    try {
      setState(() => _isLoading = true);
      final supabaseService = context.read<SupabaseService>();
      final transactions = await supabaseService.getTransactions();
      setState(() {
        _transactions = transactions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading transactions: $e')),
        );
      }
    }
  }

  List<Transaction> get filteredTransactions {
    var filtered = _transactions.where((transaction) {
      switch (_selectedFilter) {
        case 'income':
          return transaction.isIncome;
        case 'expense':
          return transaction.isExpense;
        default:
          return true;
      }
    }).toList();

    // Sort transactions
    switch (_sortBy) {
      case 'amount':
        filtered.sort((a, b) => b.amount.compareTo(a.amount));
        break;
      case 'category':
        filtered.sort((a, b) => a.category.compareTo(b.category));
        break;
      default:
        filtered.sort((a, b) => b.date.compareTo(a.date));
    }

    return filtered;
  }

  double get totalBalance {
    return _transactions.fold(0.0, (sum, transaction) {
      return sum + (transaction.isIncome ? transaction.amount : -transaction.amount);
    });
  }

  double get totalIncome {
    return _transactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpenses {
    return _transactions
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // Chart data processing
  List<FlSpot> get monthlyIncomeData {
    final Map<int, double> monthlyIncome = {};
    final now = DateTime.now();
    
    // Initialize last 6 months with 0
    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      monthlyIncome[month.month] = 0.0;
    }
    
    // Aggregate income by month
    for (final transaction in _transactions.where((t) => t.isIncome)) {
      final month = transaction.date.month;
      if (monthlyIncome.containsKey(month)) {
        monthlyIncome[month] = monthlyIncome[month]! + transaction.amount;
      }
    }
    
    return monthlyIncome.entries
        .map((entry) => FlSpot(entry.key.toDouble(), entry.value))
        .toList()
        ..sort((a, b) => a.x.compareTo(b.x));
  }

  List<FlSpot> get monthlyExpenseData {
    final Map<int, double> monthlyExpenses = {};
    final now = DateTime.now();
    
    // Initialize last 6 months with 0
    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      monthlyExpenses[month.month] = 0.0;
    }
    
    // Aggregate expenses by month
    for (final transaction in _transactions.where((t) => t.isExpense)) {
      final month = transaction.date.month;
      if (monthlyExpenses.containsKey(month)) {
        monthlyExpenses[month] = monthlyExpenses[month]! + transaction.amount;
      }
    }
    
    return monthlyExpenses.entries
        .map((entry) => FlSpot(entry.key.toDouble(), entry.value))
        .toList()
        ..sort((a, b) => a.x.compareTo(b.x));
  }

  List<PieChartSectionData> get categoryData {
    final Map<String, double> categoryTotals = {};
    
    // Aggregate expenses by category
    for (final transaction in _transactions.where((t) => t.isExpense)) {
      categoryTotals[transaction.category] = 
          (categoryTotals[transaction.category] ?? 0.0) + transaction.amount;
    }
    
    if (categoryTotals.isEmpty) return [];
    
    final colors = AppTheme.chartColors;
    
    int colorIndex = 0;
    return categoryTotals.entries.map((entry) {
      final color = colors[colorIndex % colors.length];
      colorIndex++;
      
      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '${(entry.value / totalExpenses * 100).toInt()}%',
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  List<Widget> _buildCategoryLegend() {
    final Map<String, double> categoryTotals = {};
    
    // Aggregate expenses by category
    for (final transaction in _transactions.where((t) => t.isExpense)) {
      categoryTotals[transaction.category] = 
          (categoryTotals[transaction.category] ?? 0.0) + transaction.amount;
    }
    
    final colors = AppTheme.chartColors;
    
    int colorIndex = 0;
    return categoryTotals.entries.map((entry) {
      final color = colors[colorIndex % colors.length];
      colorIndex++;
      
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            entry.key,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      );
    }).toList();
  }

  Widget _buildMetricCard(String title, String value, Color color, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.getColor('card', isDark),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.getColor('border', isDark)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: AppTheme.getColor('textSecondary', isDark),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  void _showTransactionForm([Transaction? transaction]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => TransactionForm(
        transaction: transaction,
        onSaved: () {
          Navigator.pop(context);
          _loadTransactions();
        },
      ),
    );
  }

  void _deleteTransaction(Transaction transaction) async {
    try {
      final supabaseService = context.read<SupabaseService>();
      await supabaseService.deleteTransaction(transaction.id);
      _loadTransactions();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaction deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting transaction: $e')),
        );
      }
    }
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '₹');

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/Gemini_Generated_Image_dy6wfcdy6wfcdy6w (1).png',
              height: 32,
            ),
            const SizedBox(width: 12),
            Text(
              'Financial Overview',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          const ThemeToggleButton(),
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: IconButton(
              onPressed: () {
                final isDark = theme.brightness == Brightness.dark;
                showModalBottomSheet(
                  context: context,
                  backgroundColor: AppTheme.getColor('card', isDark),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  builder: (context) => Container(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sort & Filter',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 24),
                        ...['date', 'amount', 'category'].map((value) => 
                          ListTile(
                            title: Text('Sort by ${value.substring(0, 1).toUpperCase()}${value.substring(1)}'),
                            trailing: _sortBy == value ? const Icon(Icons.check, color: AppTheme.accentColor) : null,
                            onTap: () {
                              setState(() => _sortBy = value);
                              Navigator.pop(context);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.getColor('card', theme.brightness == Brightness.dark),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.getColor('border', theme.brightness == Brightness.dark)),
                ),
                child: const Icon(Icons.tune, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: OptimizedImageBackground(
        isDark: Theme.of(context).brightness == Brightness.dark,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
              onRefresh: _loadTransactions,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Balance Section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppTheme.accentColor.withOpacity(0.1),
                            AppTheme.accentColor.withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppTheme.getColor('border', theme.brightness == Brightness.dark)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Balance',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppTheme.getColor('textSecondary', theme.brightness == Brightness.dark),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            currencyFormat.format(totalBalance),
                            style: theme.textTheme.headlineLarge?.copyWith(
                              color: totalBalance >= 0
                                  ? AppTheme.successColor
                                  : AppTheme.errorColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: _buildMetricCard(
                                  'Income',
                                  currencyFormat.format(totalIncome),
                                  AppTheme.successColor,
                                  Icons.trending_up,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildMetricCard(
                                  'Expenses',
                                  currencyFormat.format(totalExpenses),
                                  AppTheme.errorColor,
                                  Icons.trending_down,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Charts Section
                    if (_transactions.isNotEmpty) ...[
                      Text(
                        'Analytics',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Monthly Trend Chart
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: AppTheme.getColor('card', theme.brightness == Brightness.dark),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.getColor('border', theme.brightness == Brightness.dark)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.trending_up,
                                    color: AppTheme.accentColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Monthly Trend',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),
                            SizedBox(
                              height: 200,
                              child: LineChart(
                                LineChartData(
                                  gridData: FlGridData(show: true),
                                  titlesData: FlTitlesData(
                                    leftTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 60,
                                        getTitlesWidget: (value, meta) {
                                          return Text(
                                            '₹${(value / 1000).toInt()}k',
                                            style: theme.textTheme.bodySmall,
                                          );
                                        },
                                      ),
                                    ),
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (value, meta) {
                                          const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
                                          final monthIndex = value.toInt();
                                          if (monthIndex >= 0 && monthIndex < months.length) {
                                            return Text(
                                              months[monthIndex],
                                              style: theme.textTheme.bodySmall,
                                            );
                                          }
                                          return const Text('');
                                        },
                                      ),
                                    ),
                                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  ),
                                  borderData: FlBorderData(show: true),
                                  lineBarsData: [
                                    // Income line
                                    LineChartBarData(
                                      spots: monthlyIncomeData,
                                      isCurved: true,
                                      color: AppTheme.successColor,
                                      barWidth: 3,
                                      dotData: const FlDotData(show: true),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        color: AppTheme.successColor.withOpacity(0.1),
                                      ),
                                    ),
                                    // Expense line
                                    LineChartBarData(
                                      spots: monthlyExpenseData,
                                      isCurved: true,
                                      color: AppTheme.errorColor,
                                      barWidth: 3,
                                      dotData: const FlDotData(show: true),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        color: AppTheme.errorColor.withOpacity(0.1),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildLegendItem('Income', AppTheme.successColor),
                                const SizedBox(width: 32),
                                _buildLegendItem('Expenses', AppTheme.errorColor),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Category Breakdown Chart
                      if (categoryData.isNotEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Expense Categories',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  height: 200,
                                  child: PieChart(
                                    PieChartData(
                                      sections: categoryData,
                                      centerSpaceRadius: 40,
                                      sectionsSpace: 2,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 16,
                                  runSpacing: 8,
                                  children: _buildCategoryLegend(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                    ],

                    // Filter Chips
                    Row(
                      children: [
                        Text('Filter: ', style: theme.textTheme.titleMedium),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                FilterChip(
                                  label: const Text('All'),
                                  selected: _selectedFilter == 'all',
                                  onSelected: (_) => setState(() => _selectedFilter = 'all'),
                                ),
                                const SizedBox(width: 8),
                                FilterChip(
                                  label: const Text('Income'),
                                  selected: _selectedFilter == 'income',
                                  onSelected: (_) => setState(() => _selectedFilter = 'income'),
                                ),
                                const SizedBox(width: 8),
                                FilterChip(
                                  label: const Text('Expenses'),
                                  selected: _selectedFilter == 'expense',
                                  onSelected: (_) => setState(() => _selectedFilter = 'expense'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Transactions List
                    Text(
                      'Recent Transactions',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    if (filteredTransactions.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(48.0),
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long,
                                size: 64,
                                color: theme.colorScheme.onSurface.withOpacity(0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No transactions yet',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap the + button to add your first transaction',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredTransactions.length,
                        itemBuilder: (context, index) {
                          final transaction = filteredTransactions[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: transaction.isIncome
                                    ? AppTheme.successColor
                                    : AppTheme.errorColor,
                                child: Icon(
                                  transaction.isIncome
                                      ? Icons.add
                                      : Icons.remove,
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(transaction.category),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (transaction.note.isNotEmpty)
                                    Text(transaction.note),
                                  Text(
                                    DateFormat('MMM dd, yyyy').format(transaction.date),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              trailing: Text(
                                '${transaction.isIncome ? '+' : '-'}${currencyFormat.format(transaction.amount)}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: transaction.isIncome
                                      ? AppTheme.successColor
                                      : AppTheme.errorColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onTap: () => _showTransactionForm(transaction),
                              onLongPress: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Delete Transaction'),
                                    content: const Text('Are you sure you want to delete this transaction?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          _deleteTransaction(transaction);
                                        },
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
      ), // Close OptimizedImageBackground
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTransactionForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}