import 'package:flutter_sheets_cms/core/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/sheets_repository.dart';
import '../domain/product.dart';

part 'catalog_provider.g.dart';

@riverpod
class CatalogNotifier extends _$CatalogNotifier {
  @override
  Future<List<Product>> build() async {
    final result = await ref.read(sheetsRepositoryProvider).fetchProducts();
    return switch (result) {
      Success(:final data) => data,
      Failure(:final error) => throw error,
    };
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> addProduct(Product product) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final writeResult = await ref.read(sheetsRepositoryProvider).addProduct(product);
      if (writeResult is Failure) throw writeResult.error;
      final fetchResult = await ref.read(sheetsRepositoryProvider).fetchProducts();
      return switch (fetchResult) {
        Success(:final data) => data,
        Failure(:final error) => throw error,
      };
    });
  }

  Future<void> updateProduct(Product product) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final writeResult = await ref.read(sheetsRepositoryProvider).updateProduct(product);
      if (writeResult is Failure) throw writeResult.error;
      final fetchResult = await ref.read(sheetsRepositoryProvider).fetchProducts();
      return switch (fetchResult) {
        Success(:final data) => data,
        Failure(:final error) => throw error,
      };
    });
  }

  Future<void> deleteProduct(String productId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final writeResult = await ref.read(sheetsRepositoryProvider).deleteProduct(productId);
      if (writeResult is Failure) throw writeResult.error;
      final fetchResult = await ref.read(sheetsRepositoryProvider).fetchProducts();
      return switch (fetchResult) {
        Success(:final data) => data,
        Failure(:final error) => throw error,
      };
    });
  }
}
