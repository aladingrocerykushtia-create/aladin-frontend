import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';
import '../ui/app_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  String? _error;
  late final TabController _tabController;
  String _orderStatusFilter = 'all';
  String _goodsQuery = '';
  // selected category while showing product form
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _load(force: false);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load({required bool force}) async {
    setState(() {
      _isLoading = force ? true : _isLoading;
      _error = null;
    });

    try {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final productProvider = Provider.of<ProductProvider>(
        context,
        listen: false,
      );
      await Future.wait([
        orderProvider.fetchOrders(force: force),
        productProvider.fetchProducts(force: force),
      ]);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(child: Text('You do not have admin privileges')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Admin Dashboard',
          style: GoogleFonts.notoSansBengali(fontWeight: FontWeight.w900),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Orders', icon: Icon(Icons.receipt_long_outlined)),
            Tab(text: 'Goods', icon: Icon(Icons.inventory_2_outlined)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => _load(force: true),
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => auth.signOut(),
          ),
        ],
      ),
      floatingActionButton: _tabController.index == 1
          ? FloatingActionButton.extended(
              onPressed: () => _showProductForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Good'),
            )
          : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? AppErrorView(
              title: 'Failed to load admin data',
              details: _error,
              onRetry: () => _load(force: true),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _OrdersTab(
                  statusFilter: _orderStatusFilter,
                  onChangeFilter: (v) => setState(() => _orderStatusFilter = v),
                ),
                _GoodsTab(
                  query: _goodsQuery,
                  onQueryChanged: (v) => setState(() => _goodsQuery = v),
                  onEdit: (p) => _showProductForm(context, product: p),
                  onAdd: () => _showProductForm(context),
                ),
              ],
            ),
    );
  }

  Future<void> _showProductForm(
    BuildContext context, {
    Product? product,
  }) async {
    final nameController = TextEditingController(text: product?.nameBn ?? '');
    final categoryController = TextEditingController(
      text: product?.categoryId ?? '',
    );
    final unitController = TextEditingController(text: product?.unit ?? '');
    final priceController = TextEditingController(
      text: product == null ? '' : product.price.toStringAsFixed(0),
    );
    bool available = product?.available ?? true;

    final formKey = GlobalKey<FormState>();

    // Initialize selected for form
    _selectedCategory = product != null && product.categoryId.trim().isNotEmpty
        ? product.categoryId
        : _selectedCategory;

    final shouldSave = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final bottom = MediaQuery.of(context).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: bottom + 16,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product == null ? 'Add Good' : 'Edit Good',
                        style: GoogleFonts.notoSansBengali(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context, false),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Name is required'
                      : null,
                ),
                const SizedBox(height: 10),
                // Category: dropdown with common options and an "Other" free-text input
                // Category: dropdown + optional custom input
                StatefulBuilder(
                  builder: (context, setLocal) {
                    final predefined = <String>[
                      'মুদিপণ্য',
                      'মসলা',
                      'কাচাবাজার',
                    ];

                    // Initialize local selection from outer state if unset
                    final localSelected = _selectedCategory;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButtonFormField<String>(
                          value:
                              localSelected != null &&
                                  predefined.contains(localSelected)
                              ? localSelected
                              : null,
                          hint: const Text('ক্যাটাগরি নির্বাচন করুন'),
                          items: [
                            ...predefined.map(
                              (p) => DropdownMenuItem(value: p, child: Text(p)),
                            ),
                          ],
                          onChanged: (v) {
                            setLocal(() {
                              _selectedCategory = v;
                              if (v != null) categoryController.text = v;
                            });
                          },
                          validator: (v) {
                            if ((_selectedCategory == null ||
                                    _selectedCategory!.trim().isEmpty) &&
                                (categoryController.text.trim().isEmpty)) {
                              return 'Category is required';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 8),
                        // Free-text custom category (admin can always provide this)
                        TextFormField(
                          controller: categoryController,
                          decoration: const InputDecoration(
                            labelText: 'কাস্টম ক্যাটাগরি (ঐচ্ছিক)',
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: unitController,
                        decoration: const InputDecoration(
                          labelText: 'Unit (e.g. 1 kg)',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Unit is required'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: priceController,
                        decoration: const InputDecoration(labelText: 'Price'),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          final val = double.tryParse((v ?? '').trim());
                          if (val == null || val <= 0)
                            return 'Valid price required';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                StatefulBuilder(
                  builder: (context, setLocal) => SwitchListTile(
                    value: available,
                    onChanged: (v) => setLocal(() => available = v),
                    title: const Text('Available'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final ok = formKey.currentState?.validate() ?? false;
                      if (!ok) return;
                      Navigator.pop(context, true);
                    },
                    child: Text(product == null ? 'Create' : 'Save'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    try {
      if (shouldSave != true || !context.mounted) return;

      final provider = Provider.of<ProductProvider>(context, listen: false);
      final parsedPrice = double.parse(priceController.text.trim());
      final next = Product(
        id: product?.id ?? '',
        categoryId: categoryController.text.trim().isNotEmpty
            ? categoryController.text.trim()
            : (_selectedCategory ?? ''),
        nameBn: nameController.text.trim(),
        nameEn: nameController.text.trim(),
        unit: unitController.text.trim(),
        price: parsedPrice,
        available: available,
      );

      if (product == null) {
        await provider.createProduct(next);
      } else {
        await provider.updateProduct(product.id, next);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(product == null ? 'Good created' : 'Good updated'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      nameController.dispose();
      categoryController.dispose();
      unitController.dispose();
      priceController.dispose();
    }
  }
}

class _OrdersTab extends StatelessWidget {
  final String statusFilter;
  final ValueChanged<String> onChangeFilter;

  const _OrdersTab({required this.statusFilter, required this.onChangeFilter});

  static const _filters = <String>[
    'all',
    'pending',
    'confirmed',
    'received',
    'cancelled',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a', 'bn_BD');

    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        final all = orderProvider.orders;
        final filtered = statusFilter == 'all'
            ? all
            : all.where((o) => o.status == statusFilter).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _filters.map((s) {
                  return FilterChip(
                    selected: statusFilter == s,
                    label: Text(
                      s.toUpperCase(),
                      style: GoogleFonts.inter(fontWeight: FontWeight.w800),
                    ),
                    onSelected: (_) => onChangeFilter(s),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? AppEmptyState(
                      icon: Icons.filter_alt_off,
                      title: 'No orders',
                      subtitle: 'Try changing the filter',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final order = filtered[index];
                        return Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Order #${order.id.length > 8 ? order.id.substring(0, 8) : order.id}',
                                        style: GoogleFonts.inter(
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                    _StatusPill(status: order.status),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      dateFormat.format(order.createdAt),
                                      style: GoogleFonts.inter(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.person_outline, size: 16),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        (order.userName != null &&
                                                order.userName.isNotEmpty)
                                            ? order.userName
                                            : (order.userEmail ?? ''),
                                        style: GoogleFonts.inter(
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        order.deliveryLocation,
                                        style: GoogleFonts.notoSansBengali(
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 20),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Total: ${order.totalAmount.toInt()} টাকা',
                                        style: GoogleFonts.notoSansBengali(
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                    DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _filters.contains(order.status)
                                            ? order.status
                                            : 'pending',
                                        items: const [
                                          DropdownMenuItem(
                                            value: 'pending',
                                            child: Text('pending'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'confirmed',
                                            child: Text('confirmed'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'received',
                                            child: Text('received'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'cancelled',
                                            child: Text('cancelled'),
                                          ),
                                        ],
                                        onChanged: (next) async {
                                          if (next == null ||
                                              next == order.status)
                                            return;
                                          try {
                                            await Provider.of<OrderProvider>(
                                              context,
                                              listen: false,
                                            ).updateOrderStatus(order.id, next);
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Order updated: $next',
                                                  ),
                                                ),
                                              );
                                            }
                                          } catch (e) {
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text('Error: $e'),
                                                ),
                                              );
                                            }
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _GoodsTab extends StatelessWidget {
  final String query;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<Product> onEdit;
  final VoidCallback onAdd;

  const _GoodsTab({
    required this.query,
    required this.onQueryChanged,
    required this.onEdit,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        final q = query.trim().toLowerCase();
        final products = q.isEmpty
            ? productProvider.products
            : productProvider.products.where((p) {
                return p.nameBn.toLowerCase().contains(q) ||
                    p.nameEn.toLowerCase().contains(q) ||
                    p.categoryId.toLowerCase().contains(q);
              }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: SearchBar(
                      hintText: 'Search goods',
                      onChanged: onQueryChanged,
                      leading: const Icon(Icons.search),
                      trailing: query.trim().isEmpty
                          ? null
                          : [
                              IconButton(
                                onPressed: () => onQueryChanged(''),
                                icon: const Icon(Icons.close),
                              ),
                            ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add),
                    label: const Text('Add'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: products.isEmpty
                  ? AppEmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'No goods',
                      subtitle: 'Try a different search',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      itemCount: products.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final p = products[index];
                        return Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            title: Text(
                              p.nameBn,
                              style: GoogleFonts.notoSansBengali(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            subtitle: Text(
                              '${p.categoryId} • ${p.unit} • ${p.price.toInt()} টাকা',
                              style: GoogleFonts.inter(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  p.available
                                      ? Icons.check_circle
                                      : Icons.block,
                                  color: p.available
                                      ? Colors.green
                                      : theme.colorScheme.error,
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  tooltip: 'Edit',
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => onEdit(p),
                                ),
                                IconButton(
                                  tooltip: 'Delete',
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () async {
                                    final confirmed = await showDialog<bool>(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text('Delete good?'),
                                        content: Text(
                                          'Delete "${p.nameBn}"? This cannot be undone.',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text('Cancel'),
                                          ),
                                          FilledButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            style: FilledButton.styleFrom(
                                              backgroundColor: Colors.red,
                                            ),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirmed == true && context.mounted) {
                                      try {
                                        await Provider.of<ProductProvider>(
                                          context,
                                          listen: false,
                                        ).deleteProduct(p.id);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text('Good deleted'),
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text('Error: $e'),
                                            ),
                                          );
                                        }
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;
  const _StatusPill({required this.status});

  Color _color(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'received':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _color(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
    );
  }
}
