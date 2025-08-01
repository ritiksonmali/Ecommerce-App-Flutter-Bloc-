import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ecommerce_bloc/presentation/blocs/product/product_bloc.dart';
import 'package:ecommerce_bloc/presentation/blocs/product/product_event.dart';
import 'package:ecommerce_bloc/presentation/blocs/product/product_state.dart';
import 'package:ecommerce_bloc/data/repositories/product_repository.dart';
import 'package:ecommerce_bloc/data/models/product.dart';
import 'package:ecommerce_bloc/data/models/category.dart';
import 'package:ecommerce_bloc/core/exceptions/app_exceptions.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late ProductBloc productBloc;
  late MockProductRepository mockProductRepository;

  setUp(() {
    mockProductRepository = MockProductRepository();
    productBloc = ProductBloc(mockProductRepository);
  });

  tearDown(() {
    productBloc.close();
  });

  group('ProductBloc', () {
    final testProducts = [
      Product(
        id: 1,
        title: 'Test Product 1',
        slug: 'test-product-1',
        description: 'Test Description 1',
        price: 10.99,
        images: ['https://example.com/image1.jpg'],
        category: const Category(
          id: 1,
          name: 'Electronics',
          slug: 'electronics',
          image: 'https://example.com/category1.jpg',
        ),
      ),
      Product(
        id: 2,
        title: 'Test Product 2',
        slug: 'test-product-2',
        description: 'Test Description 2',
        price: 20.99,
        images: ['https://example.com/image2.jpg'],
        category: const Category(
          id: 2,
          name: 'Clothing',
          slug: 'clothing',
          image: 'https://example.com/category2.jpg',
        ),
      ),
    ];

    const testProduct = Product(
      id: 1,
      title: 'Test Product',
      slug: 'test-product',
      description: 'Test Description',
      price: 10.99,
      images: ['https://example.com/image.jpg'],
      category: Category(
        id: 1,
        name: 'Electronics',
        slug: 'electronics',
        image: 'https://example.com/category.jpg',
      ),
    );

    test('initial state is ProductInitial', () {
      expect(productBloc.state, ProductInitial());
    });

    group('LoadProductsEvent', () {
      blocTest<ProductBloc, ProductState>(
        'emits [ProductLoading, ProductLoaded] when products are loaded successfully',
        build: () {
          when(() => mockProductRepository.getProducts())
              .thenAnswer((_) async => testProducts);
          return productBloc;
        },
        act: (bloc) => bloc.add(LoadProductsEvent()),
        expect: () => [
          ProductLoading(),
          ProductLoaded(testProducts),
        ],
        verify: (_) {
          verify(() => mockProductRepository.getProducts()).called(1);
        },
      );

      blocTest<ProductBloc, ProductState>(
        'emits [ProductLoading, ProductError] when loading products fails',
        build: () {
          when(() => mockProductRepository.getProducts())
              .thenThrow(const ServerException('Failed to load products'));
          return productBloc;
        },
        act: (bloc) => bloc.add(LoadProductsEvent()),
        expect: () => [
          ProductLoading(),
          ProductError('Failed to load products'),
        ],
      );

      blocTest<ProductBloc, ProductState>(
        'emits [ProductLoading, ProductError] when unexpected error occurs',
        build: () {
          when(() => mockProductRepository.getProducts())
              .thenThrow(Exception('Unexpected error'));
          return productBloc;
        },
        act: (bloc) => bloc.add(LoadProductsEvent()),
        expect: () => [
          ProductLoading(),
          ProductError('An unexpected error occurred'),
        ],
      );
    });

    group('LoadProductsByCategoryEvent', () {
      const category = 1;

      blocTest<ProductBloc, ProductState>(
        'emits [ProductLoading, ProductLoaded] when products are loaded by category successfully',
        build: () {
          when(() => mockProductRepository.getProductsByCategory(category))
              .thenAnswer((_) async => [testProducts[0]]);
          return productBloc;
        },
        act: (bloc) => bloc.add(LoadProductsByCategoryEvent(category)),
        expect: () => [
          ProductLoading(),
          ProductLoaded([testProducts[0]]),
        ],
        verify: (_) {
          verify(() => mockProductRepository.getProductsByCategory(category)).called(1);
        },
      );

      blocTest<ProductBloc, ProductState>(
        'emits [ProductLoading, ProductError] when loading products by category fails',
        build: () {
          when(() => mockProductRepository.getProductsByCategory(category))
              .thenThrow(const ServerException('Failed to load products by category'));
          return productBloc;
        },
        act: (bloc) => bloc.add(LoadProductsByCategoryEvent(category)),
        expect: () => [
          ProductLoading(),
          ProductError('Failed to load products by category'),
        ],
      );
    });

    group('LoadProductDetailsEvent', () {
      const productId = 1;

      blocTest<ProductBloc, ProductState>(
        'emits [ProductLoading, ProductDetailsLoaded] when product details are loaded successfully',
        build: () {
          when(() => mockProductRepository.getProductById(productId))
              .thenAnswer((_) async => testProduct);
          return productBloc;
        },
        act: (bloc) => bloc.add(LoadProductDetailsEvent(productId)),
        expect: () => [
          ProductLoading(),
          ProductDetailsLoaded(testProduct),
        ],
        verify: (_) {
          verify(() => mockProductRepository.getProductById(productId)).called(1);
        },
      );

      blocTest<ProductBloc, ProductState>(
        'emits [ProductLoading, ProductError] when product is not found',
        build: () {
          when(() => mockProductRepository.getProductById(productId))
              .thenThrow(const ProductNotFoundException());
          return productBloc;
        },
        act: (bloc) => bloc.add(LoadProductDetailsEvent(productId)),
        expect: () => [
          ProductLoading(),
          ProductError('Product not found'),
        ],
      );
    });

    group('SearchProductsEvent', () {
      const query = 'Test';

      blocTest<ProductBloc, ProductState>(
        'emits [ProductLoading, ProductSearchResults] when search is successful',
        build: () {
          when(() => mockProductRepository.searchProducts(query))
              .thenAnswer((_) async => testProducts);
          return productBloc;
        },
        act: (bloc) => bloc.add(SearchProductsEvent(query)),
        expect: () => [
          ProductLoading(),
          ProductSearchResults(testProducts, query),
        ],
        verify: (_) {
          verify(() => mockProductRepository.searchProducts(query)).called(1);
        },
      );

      blocTest<ProductBloc, ProductState>(
        'emits [ProductSearchResults] with empty list when query is empty',
        build: () => productBloc,
        act: (bloc) => bloc.add(SearchProductsEvent('')),
        expect: () => [
          ProductSearchResults([], ''),
        ],
        verify: (_) {
          verifyNever(() => mockProductRepository.searchProducts(any()));
        },
      );

      blocTest<ProductBloc, ProductState>(
        'emits [ProductSearchResults] with empty list when query is only whitespace',
        build: () => productBloc,
        act: (bloc) => bloc.add(SearchProductsEvent('   ')),
        expect: () => [
          ProductSearchResults([], '   '),
        ],
        verify: (_) {
          verifyNever(() => mockProductRepository.searchProducts(any()));
        },
      );

      blocTest<ProductBloc, ProductState>(
        'emits [ProductLoading, ProductError] when search fails',
        build: () {
          when(() => mockProductRepository.searchProducts(query))
              .thenThrow(const ServerException('Search failed'));
          return productBloc;
        },
        act: (bloc) => bloc.add(SearchProductsEvent(query)),
        expect: () => [
          ProductLoading(),
          ProductError('Search failed'),
        ],
      );
    });

    group('RefreshProductsEvent', () {
      blocTest<ProductBloc, ProductState>(
        'emits [ProductLoaded] when refresh is successful',
        build: () {
          when(() => mockProductRepository.getProducts())
              .thenAnswer((_) async => testProducts);
          return productBloc;
        },
        act: (bloc) => bloc.add(RefreshProductsEvent()),
        expect: () => [
          ProductLoaded(testProducts),
        ],
        verify: (_) {
          verify(() => mockProductRepository.getProducts()).called(1);
        },
      );

      blocTest<ProductBloc, ProductState>(
        'emits [ProductError] when refresh fails',
        build: () {
          when(() => mockProductRepository.getProducts())
              .thenThrow(const ServerException('Refresh failed'));
          return productBloc;
        },
        act: (bloc) => bloc.add(RefreshProductsEvent()),
        expect: () => [
          ProductError('Refresh failed'),
        ],
      );
    });
  });
}
