import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/customer.dart';
import '../../data/models/order_line.dart';
import '../../data/models/product.dart';
import '../../providers/app_state.dart';
import '../../shared/widgets/product_image.dart';

class RecordOrderScreen extends StatefulWidget {
  const RecordOrderScreen({super.key, this.preselectedProduct});

  final Product? preselectedProduct;

  @override
  State<RecordOrderScreen> createState() => _RecordOrderScreenState();
}

class _LineDraft {
  _LineDraft({required this.product}) : quantity = 1;

  final Product product;
  int quantity;
}

class _RecordOrderScreenState extends State<RecordOrderScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  final _lines = <_LineDraft>[];
  Customer? _selectedCustomer;
  bool _useExistingCustomer = true;

  @override
  void initState() {
    super.initState();
    if (widget.preselectedProduct != null) {
      _lines.add(_LineDraft(product: widget.preselectedProduct!));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double get _total =>
      _lines.fold(0, (sum, l) => sum + l.product.price * l.quantity);

  Future<void> _addProduct(BuildContext context) async {
    final state = context.read<AppState>();
    final available = state.products.where((p) => !p.isOutOfStock).toList();
    if (available.isEmpty) return;

    final picked = await showModalBottomSheet<Product>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Add product')),
            for (final p in available)
              ListTile(
                leading: _ProductThumb(product: p),
                title: Text(p.name),
                subtitle: Text('${formatMoney(p.price)} - Stock ${p.stock}'),
                onTap: () => Navigator.pop(ctx, p),
              ),
          ],
        ),
      ),
    );

    if (picked != null) {
      setState(() => _lines.add(_LineDraft(product: picked)));
    }
  }

  Future<void> _submit(BuildContext context) async {
    final state = context.read<AppState>();
    final canUseExisting = state.customers.isNotEmpty && _useExistingCustomer;
    final usingExisting = canUseExisting && _selectedCustomer != null;
    if (canUseExisting && _selectedCustomer == null) {
      _snack(context, 'Choose a customer or switch to New');
      return;
    }
    if (!usingExisting && _nameController.text.trim().isEmpty) {
      _snack(context, 'Enter customer name');
      return;
    }
    if (_lines.isEmpty) {
      _snack(context, 'Add at least one product');
      return;
    }

    final customer = usingExisting
        ? _selectedCustomer!
        : await state.business.findOrCreateCustomer(
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
          );

    final orderLines = _lines
        .map(
          (l) => OrderLine(
            productId: l.product.id,
            productName: l.product.name,
            unitPrice: l.product.price,
            quantity: l.quantity,
            notes: '',
          ),
        )
        .toList();

    await state.business.createOrder(
      customerId: customer.id,
      lines: orderLines,
      notes: _notesController.text.trim(),
    );
    await state.refresh();

    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order recorded')),
      );
    }
  }

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final hasCustomers = state.customers.isNotEmpty;
        final useExisting = hasCustomers && _useExistingCustomer;

        return Scaffold(
          appBar: AppBar(title: const Text('Record order')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.people_outline),
                    label: Text('Current'),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.person_add_outlined),
                    label: Text('New'),
                  ),
                ],
                selected: {useExisting},
                onSelectionChanged: hasCustomers
                    ? (value) {
                        setState(() {
                          _useExistingCustomer = value.first;
                          if (!_useExistingCustomer) _selectedCustomer = null;
                        });
                      }
                    : null,
              ),
              const SizedBox(height: 12),
              if (useExisting)
                DropdownButtonFormField<Customer>(
                  value: _selectedCustomer,
                  decoration: const InputDecoration(
                    labelText: 'Choose customer *',
                  ),
                  items: [
                    for (final customer in state.customers)
                      DropdownMenuItem(
                        value: customer,
                        child: Text(customer.name),
                      ),
                  ],
                  onChanged: (customer) {
                    setState(() => _selectedCustomer = customer);
                  },
                )
              else ...[
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Customer name *'),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Phone (optional)'),
                  keyboardType: TextInputType.phone,
                ),
              ],
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Items',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              TextButton.icon(
                onPressed: () => _addProduct(context),
                icon: const Icon(Icons.add),
                label: const Text('Add item'),
              ),
            ],
          ),
          if (_lines.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No items yet. Tap Add item.'),
              ),
            )
          else
            ..._lines.asMap().entries.map((entry) {
              final i = entry.key;
              final line = entry.value;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _ProductThumb(product: line.product),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  line.product.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(formatMoney(line.product.price)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () =>
                                setState(() => _lines.removeAt(i)),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: line.quantity > 1
                                ? () => setState(() => line.quantity--)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('${line.quantity}'),
                          IconButton(
                            onPressed: line.quantity < line.product.stock
                                ? () => setState(() => line.quantity++)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                          const Spacer(),
                          Text(formatMoney(line.product.price * line.quantity)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            decoration: const InputDecoration(labelText: 'Order notes'),
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          Text(
            'Total: ${formatMoney(_total)}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: () => _submit(context),
                child: const Text('Save order'),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProductThumb extends StatelessWidget {
  const _ProductThumb({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 52,
      height: 52,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: ProductImage(product: product),
      ),
    );
  }
}
