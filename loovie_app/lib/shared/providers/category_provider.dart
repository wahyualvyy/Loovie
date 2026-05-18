import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loovie_app/core/models/category.dart';
import 'package:loovie_app/core/repositories/category_repository.dart';
import 'auth_provider.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return CategoryRepository(apiClient);
});

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repo = ref.watch(categoryRepositoryProvider);
  return repo.getCategories();
});

final categoriesByTypeProvider =
    FutureProvider.family<List<Category>, String>((ref, type) async {
  final repo = ref.watch(categoryRepositoryProvider);
  return repo.getCategoriesByType(type);
});
