import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/group.dart';
import '../models/expense.dart';
import '../models/category.dart';
import '../models/member.dart';
import 'glass_card.dart';

class AddExpenseCard extends StatefulWidget {
  final Group group;
  final String userId;
  final Function(Expense) onExpenseAdded;

  const AddExpenseCard({
    super.key,
    required this.group,
    required this.userId,
    required this.onExpenseAdded,
  });

  @override
  State<AddExpenseCard> createState() => _AddExpenseCardState();
}

class _AddExpenseCardState extends State<AddExpenseCard> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  
  ExpenseCategory _selectedCategory = ExpenseCategory.categories.first;
  bool _isPersonal = false;
  bool _paidByGroupBudget = false;
  List<PayerInput> _payers = [];
  Set<String> _selectedParticipants = {};
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _resetForm();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _descriptionController.clear();
    _amountController.clear();
    _selectedCategory = ExpenseCategory.categories.first;
    _isPersonal = false;
    _paidByGroupBudget = false;
    _payers = [];
    _selectedParticipants.clear();
    _isExpanded = false;
  }

  void _addExpense() {
    if (!_formKey.currentState!.validate()) return;
    
    final description = _descriptionController.text.trim();
    final amount = double.parse(_amountController.text);
    
    List<Payer> payers;
    List<String> participantIds;
    
    if (_isPersonal) {
      payers = [Payer(id: widget.userId, amount: amount)];
      participantIds = [widget.userId];
    } else if (_paidByGroupBudget) {
      final amountPerMember = amount / widget.group.members.length;
      payers = widget.group.members.map((m) => 
          Payer(id: m.id, amount: amountPerMember)).toList();
      participantIds = _selectedParticipants.toList();
    } else {
      payers = _payers.where((p) => p.memberId.isNotEmpty && p.amount > 0)
          .map((p) => Payer(id: p.memberId, amount: p.amount))
          .toList();
      participantIds = _selectedParticipants.toList();
    }
    
    if (participantIds.isEmpty) {
      _showError('Please select at least one participant');
      return;
    }
    
    final expense = Expense.create(
      description: description,
      amount: amount,
      category: _selectedCategory.name,
      isPersonal: _isPersonal,
      paidByGroupEqually: _paidByGroupBudget,
      payers: payers,
      participantIds: participantIds,
    );
    
    widget.onExpenseAdded(expense);
    _resetForm();
    setState(() {});
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return GlassCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.add_circle_outline,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Add Expense',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _isExpanded = !_isExpanded;
                    });
                  },
                  icon: Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
            if (_isExpanded) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'What did you spend on?',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.description),
                ),
                validator: (value) => value?.trim().isEmpty == true 
                    ? 'Description is required' 
                    : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Amount',
                        hintText: '0.00',
                        prefixText: '\$ ',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value?.trim().isEmpty == true) return 'Amount required';
                        final amount = double.tryParse(value!);
                        if (amount == null || amount <= 0) return 'Invalid amount';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<ExpenseCategory>(
                      value: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: ExpenseCategory.categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Row(
                            children: [
                              Text(category.icon, style: const TextStyle(fontSize: 18)),
                              const SizedBox(width: 8),
                              Text(category.name),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (category) {
                        setState(() {
                          _selectedCategory = category!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildExpenseOptions(theme),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _addExpense,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Add Expense'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildExpenseOptions(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckboxListTile(
          title: const Text('Personal expense'),
          subtitle: const Text('Only for you'),
          value: _isPersonal,
          onChanged: (value) {
            setState(() {
              _isPersonal = value ?? false;
              if (_isPersonal) {
                _paidByGroupBudget = false;
              }
            });
          },
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
        ),
        if (!_isPersonal) ...[
          CheckboxListTile(
            title: const Text('Paid by Group Budget'),
            subtitle: const Text('Split equally among all members'),
            value: _paidByGroupBudget,
            onChanged: (value) {
              setState(() {
                _paidByGroupBudget = value ?? false;
              });
            },
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
          ),
          if (!_paidByGroupBudget) _buildPayersSection(theme),
          _buildParticipantsSection(theme),
        ],
      ],
    );
  }

  Widget _buildPayersSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          'Who paid?',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        if (_payers.isEmpty) ...[
          TextButton.icon(
            onPressed: () {
              setState(() {
                _payers.add(PayerInput());
              });
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Payer'),
          ),
        ] else ...[
          ..._payers.asMap().entries.map((entry) {
            final index = entry.key;
            final payer = entry.value;
            return _buildPayerRow(index, payer, theme);
          }),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _payers.add(PayerInput());
              });
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Another Payer'),
          ),
        ],
      ],
    );
  }

  Widget _buildPayerRow(int index, PayerInput payer, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: DropdownButtonFormField<String>(
              value: payer.memberId.isEmpty ? null : payer.memberId,
              decoration: InputDecoration(
                hintText: 'Select member',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                isDense: true,
              ),
              items: widget.group.members.map((member) {
                return DropdownMenuItem(
                  value: member.id,
                  child: Text(member.name),
                );
              }).toList(),
              onChanged: (memberId) {
                setState(() {
                  _payers[index].memberId = memberId ?? '';
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              initialValue: payer.amount > 0 ? payer.amount.toString() : '',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                hintText: '0.00',
                prefixText: '\$ ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                isDense: true,
              ),
              onChanged: (value) {
                setState(() {
                  _payers[index].amount = double.tryParse(value) ?? 0.0;
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          if (_payers.length > 1)
            IconButton(
              onPressed: () {
                setState(() {
                  _payers.removeAt(index);
                });
              },
              icon: Icon(
                Icons.remove_circle,
                color: theme.colorScheme.error,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildParticipantsSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'Who is sharing this expense?',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: widget.group.members.map((member) {
            final isSelected = _selectedParticipants.contains(member.id);
            return FilterChip(
              label: Text(member.name),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedParticipants.add(member.id);
                  } else {
                    _selectedParticipants.remove(member.id);
                  }
                });
              },
              backgroundColor: theme.colorScheme.surface,
              selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
              checkmarkColor: theme.colorScheme.primary,
            );
          }).toList(),
        ),
      ],
    );
  }
}

class PayerInput {
  String memberId = '';
  double amount = 0.0;

  PayerInput({this.memberId = '', this.amount = 0.0});
}