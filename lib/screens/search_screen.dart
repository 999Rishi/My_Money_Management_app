import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/data_provider.dart';
import '../models/transaction_model.dart';
import '../config/theme.dart';
import '../utils/constants.dart';
import '../utils/icon_utils.dart';
import 'add_transaction_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  List<TransactionModel> _searchResults = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(String query, DataProvider dataProvider) {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    final allTransactions = dataProvider.transactions;
    final lowerQuery = query.toLowerCase();

    setState(() {
      _searchResults = allTransactions.where((transaction) {
        final category = dataProvider.getCategory(transaction.categoryId);
        final categoryName = category?.name.toLowerCase() ?? '';
        final notes = transaction.notes.toLowerCase();
        final amount = transaction.amount.toString();
        final paymentMethod = transaction.paymentMethod.toLowerCase();

        return categoryName.contains(lowerQuery) ||
            notes.contains(lowerQuery) ||
            amount.contains(lowerQuery) ||
            paymentMethod.contains(lowerQuery);
      }).toList();

      _searchResults.sort((a, b) => b.date.compareTo(a.date));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search transactions...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.grey),
          ),
          onChanged: (value) {
            final dataProvider = Provider.of<DataProvider>(
              context,
              listen: false,
            );
            _performSearch(value, dataProvider);
          },
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchResults = [];
                });
              },
            ),
        ],
      ),
      body: Consumer<DataProvider>(
        builder: (context, dataProvider, _) {
          if (_searchController.text.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Search by category, amount, or notes',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          if (_searchResults.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No results found',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _searchResults.length,
            itemBuilder: (context, index) {
              final transaction = _searchResults[index];
              return _buildTransactionCard(context, transaction, dataProvider);
            },
          );
        },
      ),
    );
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
              DateFormat('MMM dd, yyyy • hh:mm a').format(transaction.date),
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
}
