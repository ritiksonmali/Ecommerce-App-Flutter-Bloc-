import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/dependency_injection.dart';
import '../../../core/utils/formatter.dart';
import '../../../data/models/product.dart';
import '../../blocs/product/product_bloc.dart';
import '../../blocs/product/product_event.dart';
import '../../blocs/product/product_state.dart';
import '../../blocs/cart/cart_bloc.dart';
import '../../blocs/cart/cart_event.dart';
import '../../blocs/cart/cart_state.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/app_scaffold.dart';

class ProductDetailsPage extends StatelessWidget {
  final int productId;
  final Product? product;

  const ProductDetailsPage({
    super.key,
    required this.productId,
    this.product,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ProductBloc>()),
        BlocProvider(create: (_) => getIt<CartBloc>()),
      ],
      child: ProductDetailsView(
        productId: productId,
        product: product,
      ),
    );
  }
}

class ProductDetailsView extends StatefulWidget {
  final int productId;
  final Product? product;

  const ProductDetailsView({
    super.key,
    required this.productId,
    this.product,
  });

  @override
  State<ProductDetailsView> createState() => _ProductDetailsViewState();
}

class _ProductDetailsViewState extends State<ProductDetailsView> {
  int selectedQuantity = 1;
  String? selectedSize;
  String? selectedColor;

  final List<String> sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
  final List<Color> colors = [
    Colors.black,
    Colors.white,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.grey,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.product == null) {
      context.read<ProductBloc>().add(LoadProductDetailsEvent(widget.productId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Product Details',
      actions: [
        IconButton(
          icon: const Icon(Icons.shopping_cart),
          onPressed: () => context.go('/cart'),
        ),
      ],
      body: BlocListener<CartBloc, CartState>(
        listener: (context, state) {
          if (state is CartItemAdded) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is CartError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: BlocBuilder<ProductBloc, ProductState>(
          builder: (context, state) {
            if (state is ProductLoading) {
              return const LoadingWidget();
            } else if (state is ProductDetailsLoaded) {
              return _buildProductDetails(context, state.product);
            } else if (state is ProductError) {
              return _buildError(context, state.message);
            } else if (widget.product != null) {
              return _buildProductDetails(context, widget.product!);
            }
            return const LoadingWidget();
          },
        ),
      ),
      bottomNavigationBar: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          Product? product;
          if (state is ProductDetailsLoaded) {
            product = state.product;
          } else if (widget.product != null) {
            product = widget.product!;
          }

          if (product == null) return const SizedBox.shrink();

          return _AddToCartButton(
            product: product,
            quantity: selectedQuantity,
            selectedSize: selectedSize,
            selectedColor: selectedColor,
          );
        },
      ),
    );
  }

  Widget _buildProductDetails(BuildContext context, Product product) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Container(
            height: 300,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[100],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: product.imageUrl, // This uses the getter which returns first image
                fit: BoxFit.cover,
                placeholder: (context, url) => const LoadingWidget(),
                errorWidget: (context, url, error) => const Icon(
                  Icons.broken_image,
                  size: 64,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Product Name
          Text(
            product.name, // This uses the getter which returns title
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Price and Rating
          Row(
            children: [
              Text(
                Formatter.formatCurrency(product.price),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 20),
                  const SizedBox(width: 4),
                  Text('${Formatter.formatRating(product.rating)} (${product.reviews})'),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Stock Status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: product.stock > 0 ? Colors.green : Colors.red,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              product.stock > 0 ? 'In Stock (${product.stock})' : 'Out of Stock',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Description
          Text(
            'Description',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          
          const SizedBox(height: 24),
          
          // Size Selection (for clothing items)
          if (product.category.name.toLowerCase() == 'clothing' || 
              product.category.name.toLowerCase() == 'clothes') ...[
            Text(
              'Size',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: sizes.map((size) => ChoiceChip(
                label: Text(size),
                selected: selectedSize == size,
                onSelected: (selected) {
                  setState(() {
                    selectedSize = selected ? size : null;
                  });
                },
              )).toList(),
            ),
            const SizedBox(height: 16),
          ],
          
          // Color Selection
          Text(
            'Color',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: colors.map((color) => GestureDetector(
              onTap: () {
                setState(() {
                  selectedColor = color.toString();
                });
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selectedColor == color.toString() 
                        ? Theme.of(context).primaryColor 
                        : Colors.grey,
                    width: selectedColor == color.toString() ? 3 : 1,
                  ),
                ),
              ),
            )).toList(),
          ),
          
          const SizedBox(height: 24),
          
          // Quantity Selection
          Row(
            children: [
              Text(
                'Quantity',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  IconButton(
                    onPressed: selectedQuantity > 1 ? () {
                      setState(() {
                        selectedQuantity--;
                      });
                    } : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      selectedQuantity.toString(),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: selectedQuantity < product.stock ? () {
                      setState(() {
                        selectedQuantity++;
                      });
                    } : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Error',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(message),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.read<ProductBloc>()
                .add(LoadProductDetailsEvent(widget.productId)),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _AddToCartButton extends StatelessWidget {
  final Product product;
  final int quantity;
  final String? selectedSize;
  final String? selectedColor;

  const _AddToCartButton({
    required this.product,
    required this.quantity,
    this.selectedSize,
    this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: product.stock > 0 ? () {
              context.read<CartBloc>().add(AddToCartEvent(
                product,
                quantity: quantity,
                selectedSize: selectedSize,
                selectedColor: selectedColor,
              ));
            } : null,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              product.stock > 0 ? 'Add to Cart' : 'Out of Stock',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}