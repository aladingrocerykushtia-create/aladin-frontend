import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/category_icon.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/category.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../ui/app_widgets.dart';
import 'cart_screen.dart';

class ProductsScreen extends StatefulWidget {
  final Category category;

  const ProductsScreen({super.key, required this.category});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  bool _isLoading = true;
  String? _error;
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );
    setState(() {
      _isLoading = !productProvider.hasLoadedAll;
      _error = null;
    });

    try {
      await productProvider.fetchProducts(force: false);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category.nameBn,
          style: GoogleFonts.notoSansBengali(fontWeight: FontWeight.w600),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CartScreen()),
                  );
                },
              ),
              if (cart.itemCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '${cart.itemCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Container(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? AppErrorView(
                title: 'পণ্য লোড করা যায়নি',
                details: _error,
                onRetry: _loadProducts,
              )
            : Consumer<ProductProvider>(
                builder: (context, productProvider, _) {
                  final theme = Theme.of(context);
                  final products = productProvider.productsByCategory(
                    widget.category.id,
                  );

                  if (products.isEmpty) {
                    return AppEmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'এই ক্যাটাগরিতে কোনো পণ্য নেই',
                      subtitle: 'পরে আবার চেষ্টা করুন',
                      action: FilledButton(
                        onPressed: _loadProducts,
                        child: Text(
                          'Reload',
                          style: GoogleFonts.notoSansBengali(),
                        ),
                      ),
                    );
                  }

                  final q = _query.trim().toLowerCase();
                  final filtered = q.isEmpty
                      ? products
                      : products.where((p) {
                          return p.nameBn.toLowerCase().contains(q) ||
                              p.nameEn.toLowerCase().contains(q);
                        }).toList();

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: SearchBar(
                          controller: _searchController,
                          onChanged: (value) => setState(() => _query = value),
                          hintText: 'পণ্য খুঁজুন…',
                          leading: const Icon(Icons.search),
                          trailing: [
                            if (_query.trim().isNotEmpty)
                              IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: filtered.isEmpty
                            ? AppEmptyState(
                                icon: Icons.search_off,
                                title: 'কোনো ফলাফল পাওয়া যায়নি',
                                subtitle: 'অন্য কীওয়ার্ড দিয়ে চেষ্টা করুন',
                              )
                            : RefreshIndicator(
                                onRefresh: _loadProducts,
                                child: ListView.separated(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, index) {
                                    final product = filtered[index];
                                    final cartIndex = cart.items.indexWhere(
                                      (item) => item.product.id == product.id,
                                    );
                                    final inCart = cartIndex >= 0;
                                    final cartItem = inCart
                                        ? cart.items[cartIndex]
                                        : null;

                                    return Card(
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                        side: BorderSide(
                                          color:
                                              theme.colorScheme.outlineVariant,
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 48,
                                              height: 48,
                                              decoration: BoxDecoration(
                                                color: theme.colorScheme.primary
                                                    .withValues(alpha: 0.08),
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                              child: Icon(
                                                // use category-specific icon
                                                categoryIcon(
                                                  product.categoryId,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    product.nameBn,
                                                    style:
                                                        GoogleFonts.notoSansBengali(
                                                          fontWeight:
                                                              FontWeight.w900,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '${product.unit} • ${product.price.toInt()} টাকা',
                                                    style:
                                                        GoogleFonts.notoSansBengali(
                                                          color: theme
                                                              .colorScheme
                                                              .onSurfaceVariant,
                                                          fontSize: 12,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            AnimatedSwitcher(
                                              duration: const Duration(
                                                milliseconds: 200,
                                              ),
                                              child: inCart
                                                  ? Row(
                                                      key: ValueKey(
                                                        'stepper_${product.id}',
                                                      ),
                                                      children: [
                                                        IconButton(
                                                          onPressed: () {
                                                            if (cartItem!
                                                                    .quantity >
                                                                1) {
                                                              cart.updateQuantity(
                                                                product.id,
                                                                cartItem.quantity -
                                                                    1,
                                                              );
                                                            } else {
                                                              cart.removeItem(
                                                                product.id,
                                                              );
                                                            }
                                                          },
                                                          icon: const Icon(
                                                            Icons
                                                                .remove_circle_outline,
                                                          ),
                                                        ),
                                                        Text(
                                                          '${cartItem!.quantity}',
                                                          style:
                                                              GoogleFonts.notoSansBengali(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w900,
                                                              ),
                                                        ),
                                                        IconButton(
                                                          onPressed: () => cart
                                                              .updateQuantity(
                                                                product.id,
                                                                cartItem.quantity +
                                                                    1,
                                                              ),
                                                          icon: const Icon(
                                                            Icons
                                                                .add_circle_outline,
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : FilledButton(
                                                      key: ValueKey(
                                                        'add_${product.id}',
                                                      ),
                                                      onPressed: () =>
                                                          cart.addItem(product),
                                                      child: Text(
                                                        'Add',
                                                        style:
                                                            GoogleFonts.notoSansBengali(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                            ),
                                                      ),
                                                    ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
