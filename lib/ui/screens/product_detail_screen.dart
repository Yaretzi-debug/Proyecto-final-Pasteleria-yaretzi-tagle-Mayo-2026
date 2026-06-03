import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme.dart';
import '../../data/models/database_models.dart';
import '../../data/services/firebase_service.dart';
import '../../providers/cart_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  int _quantity = 1;
  final TextEditingController _customizationController = TextEditingController();

  @override
  void dispose() {
    _customizationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<DocumentSnapshot>(
        future: _firebaseService.getDocument('producto', widget.productId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.accentPink));
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Error al cargar producto', style: TextStyle(color: AppColors.error)));
          }

          final product = Producto.fromFirestore(snapshot.data!);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: AppColors.background,
                leading: BackButton(color: AppColors.textPrimary),
                flexibleSpace: FlexibleSpaceBar(
                  background: product.imagenUrl != null
                      ? Image.network(product.imagenUrl!, fit: BoxFit.cover)
                      : Container(
                          color: AppColors.surfaceLight,
                          child: const Icon(Icons.cake, color: AppColors.textDisabled, size: 64),
                        ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.nombre,
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '\$${product.precioVenta.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.accentPink),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        product.descripcion ?? 'Sin descripción disponible',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Personalización (Opcional)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _customizationController,
                        style: TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Ej: "Feliz Cumpleaños Ana"',
                          hintStyle: TextStyle(color: AppColors.textDisabled),
                          filled: true,
                          fillColor: AppColors.surfaceLight,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cantidad',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, color: AppColors.accentPink),
                                    onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                                  ),
                                  Text(
                                    '$_quantity',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add, color: AppColors.accentPink),
                                    onPressed: () => setState(() => _quantity++),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(
                            width: 200,
                            child: ElevatedButton(
                              onPressed: () {
                                final cart = Provider.of<CartProvider>(context, listen: false);
                                cart.addItem(
                                  CartItem(
                                    productoId: product.id,
                                    nombre: product.nombre,
                                    precioUnitario: product.precioVenta * 100, // stored in cents
                                    cantidad: _quantity,
                                    imagenUrl: product.imagenUrl ?? '',
                                    personalizacion: _customizationController.text,
                                  ),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('¡Agregado al carrito! ♥')),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accentPink,
                                foregroundColor: AppColors.textOnPink,
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: const Text('Agregar al carrito ♥'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      Text(
                        'Opiniones',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      _buildOpinionsSection(),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOpinionsSection() {
    return FutureBuilder<List<Opinion>>(
      future: _firebaseService.getCollection('opinion', whereField: ['visible'], whereValue: true)
          .then((snap) => snap.docs.map((doc) => Opinion.fromFirestore(doc)).toList().take(3).toList()),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.accentPink));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No hay opiniones aún', style: TextStyle(color: AppColors.textSecondary));
        }

        final opinions = snapshot.data!;
        return Column(
          children: opinions.map((op) => Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Cliente',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Row(
                        children: List.generate(5, (i) => Icon(
                          i < op.calificacion ? Icons.star : Icons.star_outline,
                          color: AppColors.accentPink,
                          size: 16,
                        )),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '"${op.comentario}"',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.favorite, color: AppColors.accentPink, size: 16),
                      const SizedBox(width: 4),
                      Text('${op.likes}', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
          )).toList(),
        );
      },
    );
  }
}
