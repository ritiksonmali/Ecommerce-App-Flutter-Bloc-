import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ecommerce_bloc/data/repositories/product_repository.dart';
import 'package:ecommerce_bloc/data/datasources/product_data_source.dart';
import 'package:ecommerce_bloc/data/models/product.dart';
import 'package:ecommerce_bloc/data/models/category.dart';
import 'package:ecommerce_bloc/core/exceptions/app_exceptions.dart';

class MockProductDataSource extends Mock implements ProductDataSource {}

void main() {
  late ProductRepository repository;
  late MockProductDataSource mockDataSource;

  setUp(() {
    mockDataSource = MockProductDataSource();
    repository = ProductRepositoryImpl(mockDataSource);
  });

  group('ProductRepository', () {
    const testCategory1 = Category(
      id: 1,
      name: 'Electronics',
      slug: 'electronics',
      image: 'https://example.com/category1.jpg',
    );

    const testCategory2 = Category(
      id: 2,
      name: 'Clothing',
      slug: 'clothing',
      image: 'https://example.com/category2.jpg',
    );

    final testProducts = [
      const Product(
        id: 1, // Changed from String to int
        title: 'Test Product 1', // Changed from name to title
        slug: 'test-product-1',
        description: 'Test Description 1',
        price: 10.99,
        images: ['https://example.com/image1.jpg'], // Changed from imageUrl to images array
        category: testCategory1, // Changed from String to Category object
      ),
      const Product(
        id: 2, // Changed from String to int
        title: 'Test Product 2', // Changed from name to title
        slug: 'test-product-2',
        description: 'Test Description 2',
        price: 20.99,
        images: ['https://example.com/image2.jpg'], // Changed from imageUrl to images array
        category: testCategory2, // Changed from String to Category object
      ),
    ];

    group('getProducts', () {
      test('should return list of products when call to data source is successful', () async {
        // arrange
        when(() => mockDataSource.getProducts(offset: any(named: 'offset'), limit: any(named: 'limit')))
            .thenAnswer((_) async => testProducts);

        // act
        final result = await repository.getProducts();

        // assert
        expect(result, testProducts);
        verify(() => mockDataSource.getProducts(offset: any(named: 'offset'), limit: any(named: 'limit'))).called(1);
      });

      test('should throw ServerException when call to data source fails', () async {
        // arrange
        when(() => mockDataSource.getProducts(offset: any(named: 'offset'), limit: any(named: 'limit')))
            .thenThrow(Exception('Network error'));

        // act & assert
        expect(() => repository.getProducts(), throwsA(isA<ServerException>()));
        verify(() => mockDataSource.getProducts(offset: any(named: 'offset'), limit: any(named: 'limit'))).called(1);
      });
    });

    group('getProductsByCategory', () {
      test('should return filtered products when call to data source is successful', () async {
        // arrange
        const categoryId = 1; // Changed from String to int
        final filteredProducts = [testProducts[0]];
        when(() => mockDataSource.getProductsByCategory(categoryId, offset: any(named: 'offset'), limit: any(named: 'limit')))
            .thenAnswer((_) async => filteredProducts);

        // act
        final result = await repository.getProductsByCategory(categoryId);

        // assert
        expect(result, filteredProducts);
        verify(() => mockDataSource.getProductsByCategory(categoryId, offset: any(named: 'offset'), limit: any(named: 'limit'))).called(1);
      });

      test('should throw ServerException when call to data source fails', () async {
        // arrange
        const categoryId = 1; // Changed from String to int
        when(() => mockDataSource.getProductsByCategory(categoryId, offset: any(named: 'offset'), limit: any(named: 'limit')))
            .thenThrow(Exception('Network error'));

        // act & assert
        expect(() => repository.getProductsByCategory(categoryId), throwsA(isA<ServerException>()));
        verify(() => mockDataSource.getProductsByCategory(categoryId, offset: any(named: 'offset'), limit: any(named: 'limit'))).called(1);
      });
    });

    group('getProductById', () {
      test('should return product when call to data source is successful', () async {
        // arrange
        const productId = 1; // Changed from String to int
        final product = testProducts[0];
        when(() => mockDataSource.getProductById(productId))
            .thenAnswer((_) async => product);

        // act
        final result = await repository.getProductById(productId);

        // assert
        expect(result, product);
        verify(() => mockDataSource.getProductById(productId)).called(1);
      });

      test('should throw ProductNotFoundException when product is not found', () async {
        // arrange
        const productId = 999; // Changed from String to int
        when(() => mockDataSource.getProductById(productId))
            .thenThrow(Exception('Product not found'));

        // act & assert
        expect(() => repository.getProductById(productId), throwsA(isA<ProductNotFoundException>()));
        verify(() => mockDataSource.getProductById(productId)).called(1);
      });
    });

    group('searchProducts', () {
      test('should return matching products when query is valid', () async {
        // arrange
        const query = 'Test';
        when(() => mockDataSource.searchProducts(query))
            .thenAnswer((_) async => testProducts);

        // act
        final result = await repository.searchProducts(query);

        // assert
        expect(result, testProducts);
        verify(() => mockDataSource.searchProducts(query)).called(1);
      });

      test('should return empty list when query is empty', () async {
        // arrange
        const query = '';

        // act
        final result = await repository.searchProducts(query);

        // assert
        expect(result, isEmpty);
        verifyNever(() => mockDataSource.searchProducts(any()));
      });

      test('should return empty list when query is only whitespace', () async {
        // arrange
        const query = '   ';

        // act
        final result = await repository.searchProducts(query);

        // assert
        expect(result, isEmpty);
        verifyNever(() => mockDataSource.searchProducts(any()));
      });

      test('should throw ServerException when call to data source fails', () async {
        // arrange
        const query = 'Test';
        when(() => mockDataSource.searchProducts(query))
            .thenThrow(Exception('Network error'));

        // act & assert
        expect(() => repository.searchProducts(query), throwsA(isA<ServerException>()));
        verify(() => mockDataSource.searchProducts(query)).called(1);
      });
    });

    group('getCategories', () {
      test('should return list of categories when call to data source is successful', () async {
        // arrange
        final testCategories = [testCategory1, testCategory2];
        when(() => mockDataSource.getCategories())
            .thenAnswer((_) async => testCategories);

        // act
        final result = await repository.getCategories();

        // assert
        expect(result, testCategories);
        verify(() => mockDataSource.getCategories()).called(1);
      });

      test('should throw ServerException when call to data source fails', () async {
        // arrange
        when(() => mockDataSource.getCategories())
            .thenThrow(Exception('Network error'));

        // act & assert
        expect(() => repository.getCategories(), throwsA(isA<ServerException>()));
        verify(() => mockDataSource.getCategories()).called(1);
      });
    });

    group('getRelatedProducts', () {
      test('should return related products when call to data source is successful', () async {
        // arrange
        const productId = 1;
        final relatedProducts = [testProducts[1]];
        when(() => mockDataSource.getRelatedProducts(productId))
            .thenAnswer((_) async => relatedProducts);

        // act
        final result = await repository.getRelatedProducts(productId);

        // assert
        expect(result, relatedProducts);
        verify(() => mockDataSource.getRelatedProducts(productId)).called(1);
      });

      test('should throw ServerException when call to data source fails', () async {
        // arrange
        const productId = 1;
        when(() => mockDataSource.getRelatedProducts(productId))
            .thenThrow(Exception('Network error'));

        // act & assert
        expect(() => repository.getRelatedProducts(productId), throwsA(isA<ServerException>()));
        verify(() => mockDataSource.getRelatedProducts(productId)).called(1);
      });
    });

    group('getProductBySlug', () {
      test('should return product when call to data source is successful', () async {
        // arrange
        const slug = 'test-product-1';
        final product = testProducts[0];
        when(() => mockDataSource.getProductBySlug(slug))
            .thenAnswer((_) async => product);

        // act
        final result = await repository.getProductBySlug(slug);

        // assert
        expect(result, product);
        verify(() => mockDataSource.getProductBySlug(slug)).called(1);
      });

      test('should throw ProductNotFoundException when product is not found', () async {
        // arrange
        const slug = 'non-existent-slug';
        when(() => mockDataSource.getProductBySlug(slug))
            .thenThrow(Exception('Product not found'));

        // act & assert
        expect(() => repository.getProductBySlug(slug), throwsA(isA<ProductNotFoundException>()));
        verify(() => mockDataSource.getProductBySlug(slug)).called(1);
      });
    });
  });
}
