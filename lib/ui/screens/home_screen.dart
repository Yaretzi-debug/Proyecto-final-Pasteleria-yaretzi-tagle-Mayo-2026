import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/models/database_models.dart';
import '../../data/services/firebase_service.dart';
import 'category_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  late Future<List<Categoria>> _categoriesFuture;
  late Future<List<Producto>> _featuredProductsFuture;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _fetchCategories();
    _featuredProductsFuture = _fetchFeaturedProducts();
  }

  Future<List<Categoria>> _fetchCategories() async {
    final snapshot = await _firebaseService.getCollection(
      'categoria',
      whereField: ['activo'],
      whereValue: true,
    );
    return snapshot.docs.map((doc) => Categoria.fromFirestore(doc)).toList();
  }

  Future<List<Producto>> _fetchFeaturedProducts() async {
    final snapshot = await _firebaseService.getCollection(
      'producto',
      whereField: ['disponible'],
      whereValue: true,
      descending: true,
    );
    return snapshot.docs
        .take(6)
        .map((doc) => Producto.fromFirestore(doc))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Galería',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                'Fotos de nuestro menú',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              FutureBuilder<List<Categoria>>(
                future: _categoriesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.accentPink));
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error al cargar categorías', style: TextStyle(color: AppColors.error)));
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No hay categorías disponibles', style: TextStyle(color: AppColors.textSecondary)));
                  }

                  final categories = snapshot.data!;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return _buildCategoryCard(context, category);
                    },
                  );
                },
              ),
              const SizedBox(height: 32),
              Text(
                'Productos Destacados',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              FutureBuilder<List<Producto>>(
                future: _featuredProductsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.accentPink));
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error al cargar productos', style: TextStyle(color: AppColors.error)));
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No hay productos destacados', style: TextStyle(color: AppColors.textSecondary)));
                  }

                  final products = snapshot.data!;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return _buildProductCard(context, product);
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, Categoria category) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => CategoryScreen(categoryId: category.id)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: category.imagenUrl != null
                    ? Image.network(category.imagenUrl!, fit: BoxFit.cover, width: double.infinity)
                    : Container(
                        color: AppColors.surfaceLight,
                        child: const Icon(Icons.image, color: AppColors.textDisabled, size: 48),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                category.nombre.toUpperCase(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textPrimary),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Producto product) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ProductDetailScreen(productId: product.id)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: product.imagenUrl != null
                    ? Image.network(product.imagenUrl!, fit: BoxFit.cover, width: double.infinity)
                    : Container(
                        color: AppColors.surfaceLight,
                        child: const Icon(Icons.cake, color: AppColors.textDisabled, size: 48),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Text(
                    product.nombre.toUpperCase(),
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    '\$${product.precioVenta.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.accentPink),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
