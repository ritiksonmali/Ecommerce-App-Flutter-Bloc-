import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/product/product_bloc.dart';
import '../../blocs/product/product_event.dart';
import '../../blocs/product/product_state.dart';
import '../../widgets/product_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/app_scaffold.dart';
import '../../../core/constants/app_constants.dart';
import '../../../app/router/app_router.dart';
import '../../../data/models/category.dart';

class ProductPage extends StatefulWidget {
  final int? category;

  const ProductPage({super.key, this.category});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final TextEditingController _searchController = TextEditingController();
  int? _selectedCategory;
  List<Category> _categories = [];
  String _selectedCategoryName = 'All Products';

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.category;
    _loadProducts();
    _loadCategories();
  }

  void _loadProducts() {
    if (_selectedCategory != null) {
      context.read<ProductBloc>().add(LoadProductsByCategoryEvent(_selectedCategory!));
    } else {
      context.read<ProductBloc>().add(LoadProductsEvent());
    }
  }

  void _loadCategories() {
    context.read<ProductBloc>().add(LoadCategoriesEvent());
  }

  void _updateCategoriesFromState(ProductState state) {
    if (state is CategoriesLoaded) {
      setState(() {
        _categories = state.categories;
        if (_selectedCategory != null && _selectedCategoryName == 'All Products') {
          // Find the selected category name if we have a selected category
          final selectedCat = _categories.firstWhere(
            (cat) => cat.id == _selectedCategory,
            orElse: () => const Category(id: 0, name: 'Unknown', slug: '', image: ''),
          );
          if (selectedCat.id != 0) {
            _selectedCategoryName = selectedCat.name;
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: _selectedCategoryName,
      actions: [
        IconButton(
          icon: const Icon(Icons.shopping_cart),
          onPressed: () => context.go('/cart'),
        ),
      ],
      body: Column(
        children: [
          // Search and Filter Section
          Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _loadProducts();
                      },
                    ),
                  ),
                  onSubmitted: (query) {
                    if (query.isNotEmpty) {
                      context.read<ProductBloc>().add(SearchProductsEvent(query));
                    }
                  },
                ),
                const SizedBox(height: AppConstants.smallPadding),
                SizedBox(
                  height: 40,
                  child: BlocConsumer<ProductBloc, ProductState>(
                    listener: (context, state) {
                      _updateCategoriesFromState(state);
                    },
                    builder: (context, state) {
                      return ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildFilterChip('All', null, null),
                          ..._categories.map(
                            (category) => _buildFilterChip(category.name, category.id, category.name),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Products Grid
          Expanded(
            child: BlocBuilder<ProductBloc, ProductState>(
              builder: (context, state) {
                if (state is ProductLoading) {
                  return const LoadingWidget();
                }

                if (state is ProductError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          state.message,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadProducts,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                List<dynamic> products = [];
                if (state is ProductLoaded) {
                  products = state.products;
                } else if (state is ProductSearchResults) {
                  products = state.products;
                }

                if (products.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No products found',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        if (_selectedCategory != null || _searchController.text.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _selectedCategory = null;
                                _selectedCategoryName = 'All Products';
                              });
                              context.read<ProductBloc>().add(LoadProductsEvent());
                            },
                            child: const Text('Clear filters'),
                          ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    _loadProducts();
                  },
                  child: GridView.builder(
                    padding: const EdgeInsets.all(AppConstants.defaultPadding),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: AppConstants.defaultPadding,
                      mainAxisSpacing: AppConstants.defaultPadding,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return ProductCard(
                        product: product,
                        onTap: () => context.go('${AppRouter.products}/${product.id}'),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int? categoryId, String? categoryName) {
    final isSelected = _selectedCategory == categoryId;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCategory = selected ? categoryId : null;
            _selectedCategoryName = selected ? (categoryName ?? 'All Products') : 'All Products';
          });
          _loadProducts();
        },
        selectedColor: Theme.of(context).colorScheme.primaryContainer,
        labelStyle: TextStyle(
          color: isSelected 
            ? Theme.of(context).colorScheme.primary
            : null,
        ),
      ),
    );
  }
}