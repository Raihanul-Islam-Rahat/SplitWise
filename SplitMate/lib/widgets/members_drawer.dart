import 'package:flutter/material.dart';
import '../models/group.dart';
import '../models/member.dart';
import 'glass_card.dart';

class MembersDrawer extends StatefulWidget {
  final Group group;
  final String userId;
  final Function(String) onAddMember;
  final Function(Member) onUpdateMember;
  final Function(String) onRemoveMember;

  const MembersDrawer({
    super.key,
    required this.group,
    required this.userId,
    required this.onAddMember,
    required this.onUpdateMember,
    required this.onRemoveMember,
  });

  @override
  State<MembersDrawer> createState() => _MembersDrawerState();
}

class _MembersDrawerState extends State<MembersDrawer> {
  final _addMemberController = TextEditingController();
  final _editControllers = <String, TextEditingController>{};
  String? _editingMemberId;

  @override
  void dispose() {
    _addMemberController.dispose();
    for (final controller in _editControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addMember() {
    final name = _addMemberController.text.trim();
    if (name.isNotEmpty) {
      widget.onAddMember(name);
      _addMemberController.clear();
    }
  }

  void _startEditing(Member member) {
    final controller = TextEditingController(text: member.name);
    _editControllers[member.id] = controller;
    setState(() {
      _editingMemberId = member.id;
    });
  }

  void _saveEdit(Member member) {
    final controller = _editControllers[member.id];
    if (controller != null) {
      final newName = controller.text.trim();
      if (newName.isNotEmpty && newName != member.name) {
        widget.onUpdateMember(member.copyWith(name: newName));
      }
      _editControllers.remove(member.id);
      controller.dispose();
      setState(() {
        _editingMemberId = null;
      });
    }
  }

  void _cancelEdit(String memberId) {
    final controller = _editControllers[memberId];
    if (controller != null) {
      controller.dispose();
      _editControllers.remove(memberId);
    }
    setState(() {
      _editingMemberId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  Icons.people,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  'Group Members',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Add member form
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _addMemberController,
                      decoration: InputDecoration(
                        hintText: 'Add member name',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.person_add),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _addMember(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _addMember,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16, 
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Add'),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Members list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: widget.group.members.length,
              itemBuilder: (context, index) {
                final member = widget.group.members[index];
                return _buildMemberCard(member, theme);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberCard(Member member, ThemeData theme) {
    final isEditing = _editingMemberId == member.id;
    final isCurrentUser = member.id == widget.userId;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.secondary,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  member.name.isNotEmpty 
                      ? member.name[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 12),
            
            // Name section
            Expanded(
              child: isEditing
                  ? TextField(
                      controller: _editControllers[member.id],
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _saveEdit(member),
                      autofocus: true,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              member.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (isCurrentUser) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8, 
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'You',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
            ),
            
            // Action buttons
            if (isEditing) ...[
              IconButton(
                onPressed: () => _saveEdit(member),
                icon: Icon(
                  Icons.check,
                  color: Colors.green[600],
                ),
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              ),
              IconButton(
                onPressed: () => _cancelEdit(member.id),
                icon: Icon(
                  Icons.close,
                  color: theme.colorScheme.error,
                ),
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              ),
            ] else ...[
              IconButton(
                onPressed: () => _startEditing(member),
                icon: Icon(
                  Icons.edit,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              ),
              if (widget.group.members.length > 1)
                IconButton(
                  onPressed: () => _showRemoveConfirmation(member),
                  icon: Icon(
                    Icons.remove_circle,
                    color: theme.colorScheme.error,
                  ),
                  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                ),
            ],
          ],
        ),
      ),
    );
  }

  void _showRemoveConfirmation(Member member) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Member'),
        content: Text('Are you sure you want to remove ${member.name} from the group?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onRemoveMember(member.id);
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}