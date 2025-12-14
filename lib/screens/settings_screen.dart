import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import '../providers/data_provider.dart';
import '../providers/theme_provider.dart';
import '../services/security_service.dart';
import '../utils/constants.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import '../models/note_model.dart';
import 'pin_screen.dart';

// Conditional import for web-specific functionality

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<DataProvider, ThemeProvider>(
      builder: (context, dataProvider, themeProvider, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Appearance Section
            const Text(
              'Appearance',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: SwitchListTile(
                title: const Text('Dark Mode'),
                subtitle: const Text('Toggle dark/light theme'),
                secondary: Icon(
                  themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                ),
                value: themeProvider.isDarkMode,
                onChanged: (value) => themeProvider.toggleTheme(),
              ),
            ),
            const SizedBox(height: 24),

            // Currency Section
            const Text(
              'Currency',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.attach_money),
                title: const Text('Currency'),
                subtitle: Text(
                  'Current: ${dataProvider.currency} (${dataProvider.currencySymbol})',
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showCurrencyPicker(context, dataProvider),
              ),
            ),
            const SizedBox(height: 24),

            // Security Section
            const Text(
              'Security',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  FutureBuilder<bool>(
                    future: SecurityService().isPinSet(),
                    builder: (context, snapshot) {
                      final isPinSet = snapshot.data ?? false;
                      return ListTile(
                        leading: const Icon(Icons.lock),
                        title: Text(isPinSet ? 'Change PIN' : 'Set PIN'),
                        subtitle: Text(
                          isPinSet
                              ? 'Update your security PIN'
                              : 'Protect your app with a PIN',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isPinSet)
                              IconButton(
                                icon: const Icon(Icons.delete, size: 20),
                                color: Colors.red,
                                onPressed: () => _removePin(context),
                              ),
                            const Icon(Icons.arrow_forward_ios, size: 16),
                          ],
                        ),
                        onTap: () => _setupPin(context),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  FutureBuilder<bool>(
                    future: SecurityService().isBiometricAvailable(),
                    builder: (context, snapshot) {
                      if (snapshot.data != true) {
                        return const SizedBox.shrink();
                      }

                      return ListTile(
                        leading: const Icon(Icons.fingerprint),
                        title: const Text('Biometric Authentication'),
                        subtitle: const Text('Use fingerprint/face ID'),
                        trailing: Switch(
                          value: SecurityService().isBiometricEnabled(),
                          onChanged: (value) async {
                            await SecurityService().setBiometricEnabled(value);
                            (context as Element).markNeedsBuild();
                          },
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  FutureBuilder<bool>(
                    future: SecurityService().isPinSet(),
                    builder: (context, snapshot) {
                      if (snapshot.data != true) {
                        return const SizedBox.shrink();
                      }

                      return ListTile(
                        leading: const Icon(Icons.timer),
                        title: const Text('Auto-Lock'),
                        subtitle: Text(
                          'Lock after ${SecurityService().getAutoLockDuration()} minutes of inactivity',
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _showAutoLockDialog(context),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Data Management Section
            const Text(
              'Data Management',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.backup, color: Colors.blue),
                    title: const Text('Export Data'),
                    subtitle: const Text('Backup your data as JSON'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _exportData(context, dataProvider),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.restore, color: Colors.green),
                    title: const Text('Import Data'),
                    subtitle: const Text('Restore from backup file'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _importData(context, dataProvider),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.download, color: Colors.purple),
                    title: const Text('Export as CSV'),
                    subtitle: const Text('Export transactions to CSV'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _exportCSV(context, dataProvider),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Danger Zone
            const Text(
              'Danger Zone',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text(
                  'Clear All Data',
                  style: TextStyle(color: Colors.red),
                ),
                subtitle: const Text('Delete all transactions and data'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showClearDataDialog(context, dataProvider),
              ),
            ),
            const SizedBox(height: 24),

            // About Section
            const Text(
              'About',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.info),
                    title: const Text('Version'),
                    subtitle: Text(AppConstants.appVersion),
                  ),
                  const Divider(height: 1),
                  const ListTile(
                    leading: Icon(Icons.developer_mode),
                    title: Text('Developed by'),
                    subtitle: Text('Money POV Team'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showCurrencyPicker(
    BuildContext context,
    DataProvider dataProvider,
  ) async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Currency'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: AppConstants.currencies.keys.map((currency) {
                final symbol = AppConstants.currencies[currency]!;
                final isSelected = dataProvider.currency == currency;

                return ListTile(
                  leading: Icon(
                    isSelected ? Icons.check_circle : Icons.circle_outlined,
                    color: isSelected ? Colors.green : null,
                  ),
                  title: Text(currency),
                  subtitle: Text(symbol),
                  onTap: () async {
                    await dataProvider.setCurrency(currency);
                    if (context.mounted) Navigator.pop(context);
                  },
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAutoLockDialog(BuildContext context) async {
    final currentDuration = SecurityService().getAutoLockDuration();
    int? selectedDuration = currentDuration;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Auto-Lock Timer'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<int>(
                    title: const Text('Immediately'),
                    value: 0,
                    groupValue: selectedDuration,
                    onChanged: (value) {
                      setState(() {
                        selectedDuration = value;
                      });
                    },
                  ),
                  RadioListTile<int>(
                    title: const Text('1 minute'),
                    value: 1,
                    groupValue: selectedDuration,
                    onChanged: (value) {
                      setState(() {
                        selectedDuration = value;
                      });
                    },
                  ),
                  RadioListTile<int>(
                    title: const Text('5 minutes'),
                    value: 5,
                    groupValue: selectedDuration,
                    onChanged: (value) {
                      setState(() {
                        selectedDuration = value;
                      });
                    },
                  ),
                  RadioListTile<int>(
                    title: const Text('15 minutes'),
                    value: 15,
                    groupValue: selectedDuration,
                    onChanged: (value) {
                      setState(() {
                        selectedDuration = value;
                      });
                    },
                  ),
                  RadioListTile<int>(
                    title: const Text('30 minutes'),
                    value: 30,
                    groupValue: selectedDuration,
                    onChanged: (value) {
                      setState(() {
                        selectedDuration = value;
                      });
                    },
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (selectedDuration != null) {
                  await SecurityService().setAutoLockDuration(
                    selectedDuration!,
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Auto-lock timer updated')),
                    );
                    (context as Element).markNeedsBuild();
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _setupPin(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PinScreen(
          isSetup: true,
          onSuccess: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('PIN set successfully')),
            );
            // Refresh the settings screen
            (context as Element).markNeedsBuild();
          },
        ),
      ),
    );
  }

  Future<void> _removePin(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove PIN'),
        content: const Text(
          'Are you sure you want to remove your PIN? '
          'This will disable PIN authentication.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await SecurityService().removePin();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PIN removed successfully')),
        );
        // Refresh the settings screen
        (context as Element).markNeedsBuild();
      }
    }
  }

  Future<void> _showSetPinDialog(BuildContext context) async {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Set PIN'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: pinController,
                decoration: const InputDecoration(
                  labelText: 'Enter PIN',
                  hintText: '4-6 digits',
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
                obscureText: true,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: confirmController,
                decoration: const InputDecoration(labelText: 'Confirm PIN'),
                keyboardType: TextInputType.number,
                maxLength: 6,
                obscureText: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (pinController.text == confirmController.text &&
                    pinController.text.length >= 4) {
                  await SecurityService().setPin(pinController.text);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('PIN set successfully')),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('PINs do not match or too short'),
                    ),
                  );
                }
              },
              child: const Text('Set PIN'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _exportData(
    BuildContext context,
    DataProvider dataProvider,
  ) async {
    try {
      final data = {
        'transactions': dataProvider.transactions
            .map((t) => t.toJson())
            .toList(),
        'categories': dataProvider.categories.map((c) => c.toJson()).toList(),
        'budgets': dataProvider.budgets.map((b) => b.toJson()).toList(),
        'notes': dataProvider.notes.map((n) => n.toJson()).toList(),
        'exportDate': DateTime.now().toIso8601String(),
      };

      final jsonString = const JsonEncoder.withIndent('  ').convert(data);
      final fileName =
          'money_backup_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.json';

      // For native platforms, use file picker
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Backup',
        fileName: fileName,
      );

      if (result != null) {
        final file = File(result);
        await file.writeAsString(jsonString);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data exported successfully')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    }
  }

  Future<void> _importData(
    BuildContext context,
    DataProvider dataProvider,
  ) async {
    try {
      // For native platforms, use the existing file approach
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final jsonString = await file.readAsString();
        final data = jsonDecode(jsonString) as Map<String, dynamic>;

        // Import transactions
        if (data['transactions'] != null) {
          for (var json in data['transactions']) {
            final transaction = TransactionModel.fromJson(json);
            await dataProvider.addTransaction(transaction);
          }
        }

        // Import categories (skip default ones)
        if (data['categories'] != null) {
          for (var json in data['categories']) {
            final category = CategoryModel.fromJson(json);
            if (!category.isDefault) {
              await dataProvider.addCategory(category);
            }
          }
        }

        // Import budgets
        if (data['budgets'] != null) {
          for (var json in data['budgets']) {
            final budget = BudgetModel.fromJson(json);
            await dataProvider.addBudget(budget);
          }
        }

        // Import notes
        if (data['notes'] != null) {
          for (var json in data['notes']) {
            final note = NoteModel.fromJson(json);
            await dataProvider.addNote(note);
          }
        }

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data imported successfully')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Import failed: $e')));
      }
    }
  }

  Future<void> _exportCSV(
    BuildContext context,
    DataProvider dataProvider,
  ) async {
    try {
      final transactions = dataProvider.transactions;

      final csvData = StringBuffer();
      csvData.writeln('Date,Type,Category,Amount,Payment Method,Notes');

      for (var transaction in transactions) {
        final category = dataProvider.getCategory(transaction.categoryId);
        csvData.writeln(
          '"${DateFormat('yyyy-MM-dd HH:mm').format(transaction.date)}",'
          '"${transaction.type}",'
          '"${category?.name ?? 'Unknown'}",'
          '${transaction.amount},'
          '"${transaction.paymentMethod}",'
          '"${transaction.notes}"',
        );
      }

      final fileName =
          'transactions_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';

      // For native platforms, use file picker
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Save CSV',
        fileName: fileName,
      );

      if (result != null) {
        final file = File(result);
        await file.writeAsString(csvData.toString());

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('CSV exported successfully')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('CSV export failed: $e')));
      }
    }
  }

  Future<void> _showClearDataDialog(
    BuildContext context,
    DataProvider dataProvider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will delete all your transactions, budgets, and notes. '
          'This action cannot be undone. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await dataProvider.clearAllData();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('All data cleared')));
    }
  }
}
