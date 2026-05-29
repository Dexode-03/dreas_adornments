import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/customer.dart';
import '../../providers/app_state.dart';
import '../../shared/widgets/empty_state.dart';
import 'customer_detail_screen.dart';

const _uuid = Uuid();

class CustomersScreen extends StatelessWidget {
  const CustomersScreen({super.key});

  Future<void> _openCustomerForm(
    BuildContext context, {
    Customer? customer,
  }) async {
    final draft = await showDialog<_CustomerDraft>(
      context: context,
      builder: (_) => _CustomerDialog(customer: customer),
    );

    if (draft == null || draft.name.isEmpty || !context.mounted) return;

    final state = context.read<AppState>();
    final next = Customer(
      id: customer?.id ?? _uuid.v4(),
      name: draft.name,
      phone: draft.phone,
      instagram: draft.instagram,
      createdAt: customer?.createdAt ?? DateTime.now(),
    );
    if (customer == null) {
      await state.business.addCustomer(next);
    } else {
      await state.business.updateCustomer(next);
    }
    await state.refresh();
  }

  Future<void> _deleteCustomer(BuildContext context, Customer customer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete customer?'),
        content: Text('Remove ${customer.name} from customers?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final state = context.read<AppState>();
    await state.business.deleteCustomer(customer.id);
    await state.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return Scaffold(
          floatingActionButton: FloatingActionButton(
            heroTag: 'customers-fab',
            onPressed: () => _openCustomerForm(context),
            child: const Icon(Icons.person_add_outlined),
          ),
          body: state.customers.isEmpty
              ? EmptyState(
                  icon: Icons.people_outline,
                  message: 'No customers yet.\nThey appear when you record orders.',
                  action: FilledButton(
                    onPressed: () => _openCustomerForm(context),
                    child: const Text('Add customer'),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: state.refresh,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth < 360 ? 1 : 2;
                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisExtent: 210,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: state.customers.length,
                        itemBuilder: (context, index) {
                          final customer = state.customers[index];
                          final orderCount = state.orders
                              .where((o) => o.customerId == customer.id)
                              .length;
                          return _CustomerCard(
                            customer: customer,
                            orderCount: orderCount,
                            onEdit: () => _openCustomerForm(
                              context,
                              customer: customer,
                            ),
                            onDelete: () => _deleteCustomer(context, customer),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CustomerDetailScreen(customer: customer),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
        );
      },
    );
  }
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({
    required this.customer,
    required this.orderCount,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Customer customer;
  final int orderCount;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: theme.dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.12),
                    child: Text(
                      customer.name.isEmpty
                          ? '?'
                          : customer.name[0].toUpperCase(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    customer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    customer.phone.isNotEmpty
                        ? customer.phone
                        : customer.instagram.isNotEmpty
                            ? customer.instagram
                            : 'No contact',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 36,
                    child: OutlinedButton(
                      onPressed: onTap,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.onSurface,
                        side: BorderSide(color: theme.dividerColor),
                        shape: const RoundedRectangleBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('$orderCount ORDER(S)'),
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                right: -8,
                top: -8,
                child: PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomerDraft {
  const _CustomerDraft({
    required this.name,
    required this.phone,
    required this.instagram,
  });

  final String name;
  final String phone;
  final String instagram;
}

class _CustomerDialog extends StatefulWidget {
  const _CustomerDialog({this.customer});

  final Customer? customer;

  @override
  State<_CustomerDialog> createState() => _CustomerDialogState();
}

class _CustomerDialogState extends State<_CustomerDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _igController;

  @override
  void initState() {
    super.initState();
    final customer = widget.customer;
    _nameController = TextEditingController(text: customer?.name ?? '');
    _phoneController = TextEditingController(text: customer?.phone ?? '');
    _igController = TextEditingController(text: customer?.instagram ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _igController.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.pop(
      context,
      _CustomerDraft(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        instagram: _igController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.customer == null ? 'New customer' : 'Edit customer'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name *'),
              textCapitalization: TextCapitalization.words,
            ),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: 'Phone'),
              keyboardType: TextInputType.phone,
            ),
            TextField(
              controller: _igController,
              decoration: const InputDecoration(labelText: 'Instagram'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
