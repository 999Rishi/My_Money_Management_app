import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../providers/data_provider.dart';
import '../models/transaction_model.dart';
import '../config/theme.dart';
import '../utils/constants.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: Consumer<DataProvider>(
        builder: (context, dataProvider, _) {
          final transactions = dataProvider.transactions;

          // Get transactions for selected day
          final selectedDayTransactions = _selectedDay != null
              ? transactions.where((t) {
                  return t.date.year == _selectedDay!.year &&
                      t.date.month == _selectedDay!.month &&
                      t.date.day == _selectedDay!.day;
                }).toList()
              : <TransactionModel>[];

          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime(2000),
                lastDay: DateTime(2100),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                calendarStyle: CalendarStyle(
                  selectedDecoration: const BoxDecoration(
                    color: AppTheme.lightPrimary,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: AppTheme.lightPrimary.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: AppTheme.incomeColor,
                    shape: BoxShape.circle,
                  ),
                ),
                eventLoader: (day) {
                  return transactions.where((t) {
                    return t.date.year == day.year &&
                        t.date.month == day.month &&
                        t.date.day == day.day;
                  }).toList();
                },
              ),
              const Divider(),
              if (_selectedDay != null) ...[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    DateFormat('MMMM dd, yyyy').format(_selectedDay!),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
              Expanded(
                child: selectedDayTransactions.isEmpty
                    ? Center(
                        child: Text(
                          _selectedDay == null
                              ? 'Select a date to view transactions'
                              : 'No transactions on this date',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: selectedDayTransactions.length,
                        itemBuilder: (context, index) {
                          final transaction = selectedDayTransactions[index];
                          final category = dataProvider.getCategory(
                            transaction.categoryId,
                          );
                          final isIncome =
                              transaction.type == AppConstants.typeIncome;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isIncome
                                      ? AppTheme.incomeColor.withValues(
                                          alpha: 0.1,
                                        )
                                      : AppTheme.expenseColor.withValues(
                                          alpha: 0.1,
                                        ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  category != null
                                      ? IconData(
                                          category.iconCode,
                                          fontFamily: 'MaterialIcons',
                                        )
                                      : Icons.category,
                                  color: isIncome
                                      ? AppTheme.incomeColor
                                      : AppTheme.expenseColor,
                                ),
                              ),
                              title: Text(
                                category?.name ?? 'Unknown',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                DateFormat('hh:mm a').format(transaction.date),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                              trailing: Text(
                                '${isIncome ? '+' : '-'}${dataProvider.currencySymbol}${NumberFormat('#,##0.00').format(transaction.amount)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isIncome
                                      ? AppTheme.incomeColor
                                      : AppTheme.expenseColor,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
