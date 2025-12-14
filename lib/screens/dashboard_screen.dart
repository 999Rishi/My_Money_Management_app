import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/data_provider.dart';
import '../config/theme.dart';
import '../utils/constants.dart';
import '../utils/icon_utils.dart';
import '../models/transaction_model.dart';
import 'add_transaction_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DataProvider>(
      builder: (context, dataProvider, _) {
        final now = DateTime.now();
        final startOfMonth = DateTime(now.year, now.month, 1);
        final endOfMonth = DateTime(now.year, now.month + 1, 0);

        final monthIncome = dataProvider.getTotalIncome(
          startDate: startOfMonth,
          endDate: endOfMonth,
        );
        final monthExpense = dataProvider.getTotalExpense(
          startDate: startOfMonth,
          endDate: endOfMonth,
        );

        final recentTransactions = dataProvider.transactions.toList()
          ..sort((a, b) => b.date.compareTo(a.date));

        return Stack(
          children: [
            SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Balance',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${dataProvider.currencySymbol}${NumberFormat('#,##0.00').format(dataProvider.totalBalance)}',
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppTheme.lightPrimary.withValues(
                                    alpha: 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.account_balance_wallet,
                                  color: AppTheme.lightPrimary,
                                  size: 32,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Income/Expense Cards
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  'Income',
                                  monthIncome,
                                  dataProvider.currencySymbol,
                                  AppTheme.incomeColor,
                                  Icons.trending_up,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildStatCard(
                                  'Expense',
                                  monthExpense,
                                  dataProvider.currencySymbol,
                                  AppTheme.expenseColor,
                                  Icons.trending_down,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Monthly Overview Chart
                          Text(
                            'Monthly Overview',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            height: 200,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: monthExpense > 0
                                ? _buildPieChart(
                                    dataProvider,
                                    startOfMonth,
                                    endOfMonth,
                                  )
                                : Center(
                                    child: Text(
                                      'No expenses this month',
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 24),

                          // Recent Transactions Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Recent Transactions',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  // Navigate to transactions tab
                                },
                                child: const Text('See All'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),

                  // Recent Transactions List
                  SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      if (index >= recentTransactions.length.clamp(0, 5)) {
                        return null;
                      }
                      final transaction = recentTransactions[index];
                      return _buildTransactionTile(
                        context,
                        transaction,
                        dataProvider,
                      );
                    }, childCount: recentTransactions.length.clamp(0, 5)),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FloatingActionButton(
                    heroTag: 'addIncome',
                    backgroundColor: AppTheme.incomeColor,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const AddTransactionScreen(type: 'income'),
                        ),
                      );
                    },
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton(
                    heroTag: 'addExpense',
                    backgroundColor: AppTheme.expenseColor,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const AddTransactionScreen(type: 'expense'),
                        ),
                      );
                    },
                    child: const Icon(Icons.remove, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
    String label,
    double amount,
    String currency,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$currency${NumberFormat('#,##0.00').format(amount)}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart(
    DataProvider dataProvider,
    DateTime start,
    DateTime end,
  ) {
    final categoryExpenses = dataProvider.getCategoryExpenses(
      startDate: start,
      endDate: end,
    );

    if (categoryExpenses.isEmpty) {
      return const Center(child: Text('No data'));
    }

    final colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.amber,
    ];

    int colorIndex = 0;
    final sections = categoryExpenses.entries.map((entry) {
      final color = colors[colorIndex % colors.length];
      colorIndex++;
      final total = categoryExpenses.values.fold(0.0, (a, b) => a + b);
      final percentage = (entry.value / total * 100);

      return PieChartSectionData(
        value: entry.value,
        title: '${percentage.toStringAsFixed(0)}%',
        color: color,
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return PieChart(
      PieChartData(sections: sections, sectionsSpace: 2, centerSpaceRadius: 40),
    );
  }

  Widget _buildTransactionTile(
    BuildContext context,
    TransactionModel transaction,
    DataProvider dataProvider,
  ) {
    final category = dataProvider.getCategory(transaction.categoryId);
    final isIncome = transaction.type == AppConstants.typeIncome;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Card(
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isIncome
                  ? AppTheme.incomeColor.withValues(alpha: 0.1)
                  : AppTheme.expenseColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              category != null
                  ? IconUtils.getIconData(category.iconCode)
                  : Icons.category,
              color: isIncome ? AppTheme.incomeColor : AppTheme.expenseColor,
            ),
          ),
          title: Text(
            category?.name ?? 'Unknown',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            DateFormat('MMM dd, yyyy').format(transaction.date),
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          trailing: Text(
            '${isIncome ? '+' : '-'}${dataProvider.currencySymbol}${NumberFormat('#,##0.00').format(transaction.amount)}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isIncome ? AppTheme.incomeColor : AppTheme.expenseColor,
            ),
          ),
        ),
      ),
    );
  }
}
