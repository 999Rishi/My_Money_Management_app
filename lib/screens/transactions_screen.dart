import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/data_provider.dart';
import '../models/transaction_model.dart';
import '../config/theme.dart';
import '../utils/constants.dart';
import '../utils/icon_utils.dart';
import 'add_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _filterType = 'all';
  String? _filterCategory;
  DateTime? _startDate;
  DateTime? _endDate;
  String _sortBy = 'date';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: _showFilterDialog,
              ),
            ],
          ),
        ),
        Expanded(
          child: Consumer<DataProvider>(
            builder: (context, dataProvider, _) {
              var transactions = dataProvider.transactions;

              // Apply filters
              if (_filterType != 'all') {
                transactions = transactions
                    .where((t) => t.type == _filterType)
                    .toList();
              }

              if (_filterCategory != null) {
                transactions = transactions
                    .where((t) => t.categoryId == _filterCategory)
                    .toList();
              }

              if (_startDate != null && _endDate != null) {
                transactions = transactions
                    .where(
                      (t) =>
                          t.date.isAfter(_startDate!) &&
                          t.date.isBefore(
                            _endDate!.add(const Duration(days: 1)),
                          ),
                    )
                    .toList();
              }

              // Sort
              if (_sortBy == 'date') {
                transactions.sort((a, b) => b.date.compareTo(a.date));
              } else {
                transactions.sort((a, b) => b.amount.compareTo(a.amount));
              }

              if (transactions.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No transactions yet',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              // Group by date
              final groupedTransactions = <String, List<TransactionModel>>{};
              for (var transaction in transactions) {
                final dateKey = DateFormat(
                  'yyyy-MM-dd',
                ).format(transaction.date);
                if (!groupedTransactions.containsKey(dateKey)) {
                  groupedTransactions[dateKey] = [];
                }
                groupedTransactions[dateKey]!.add(transaction);
              }

              final sortedKeys = groupedTransactions.keys.toList()
                ..sort((a, b) => b.compareTo(a));

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: sortedKeys.length,
                itemBuilder: (context, index) {
                  final dateKey = sortedKeys[index];
                  final dayTransactions = groupedTransactions[dateKey]!;
                  final date = DateTime.parse(dateKey);

                  final dayTotal = dayTransactions.fold<double>(
                    0,
                    (sum, t) =>
                        sum + (t.type == 'income' ? t.amount : -t.amount),
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDate(date),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${dayTotal >= 0 ? '+' : ''}${dataProvider.currencySymbol}${NumberFormat('#,##0.00').format(dayTotal.abs())}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: dayTotal >= 0
                                    ? AppTheme.incomeColor
                                    : AppTheme.expenseColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...dayTransactions.map(
                        (transaction) => _buildTransactionCard(
                          context,
                          transaction,
                          dataProvider,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateToCheck = DateTime(date.year, date.month, date.day);

    if (dateToCheck == today) {
      return 'Today';
    } else if (dateToCheck == yesterday) {
      return 'Yesterday';
    } else {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }

  Widget _buildTransactionCard(
    BuildContext context,
    TransactionModel transaction,
    DataProvider dataProvider,
  ) {
    final category = dataProvider.getCategory(transaction.categoryId);
    final isIncome = transaction.type == AppConstants.typeIncome;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddTransactionScreen(
                type: transaction.type,
                transaction: transaction,
              ),
            ),
          );
        },
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isIncome
                ? AppTheme.incomeColor.withValues(alpha: 0.1)
                : AppTheme.expenseColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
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
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${DateFormat('hh:mm a').format(transaction.date)} • ${transaction.paymentMethod}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            if (transaction.notes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                transaction.notes,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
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
    );
  }

  Future<void> _showFilterDialog() async {
    await showDialog(
      context: context,
      builder: (context) {
        return Consumer<DataProvider>(
          builder: (context, dataProvider, _) {
            return AlertDialog(
              title: const Text('Filter Transactions'),
              content: StatefulBuilder(
                builder: (context, setDialogState) {
                  return SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Type',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'all', label: Text('All')),
                            ButtonSegment(
                              value: 'income',
                              label: Text('Income'),
                            ),
                            ButtonSegment(
                              value: 'expense',
                              label: Text('Expense'),
                            ),
                          ],
                          selected: {_filterType},
                          onSelectionChanged: (Set<String> newSelection) {
                            setDialogState(() {
                              _filterType = newSelection.first;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Sort By',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'date', label: Text('Date')),
                            ButtonSegment(
                              value: 'amount',
                              label: Text('Amount'),
                            ),
                          ],
                          selected: {_sortBy},
                          onSelectionChanged: (Set<String> newSelection) {
                            setDialogState(() {
                              _sortBy = newSelection.first;
                            });
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _filterType = 'all';
                      _filterCategory = null;
                      _startDate = null;
                      _endDate = null;
                      _sortBy = 'date';
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Reset'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {});
                    Navigator.pop(context);
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
