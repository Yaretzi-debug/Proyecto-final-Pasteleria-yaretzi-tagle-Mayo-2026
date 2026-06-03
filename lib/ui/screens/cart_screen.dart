import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/cart_provider.dart';
import '../../data/services/firebase_service.dart';
import '../../providers/auth_provider.dart';
import 'login_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  void _startCheckout(double total) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final user = auth.user;
    
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor inicia sesión para realizar tu pedido'),
          backgroundColor: AppColors.error,
        ),
      );
      Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
      return;
    }

    // 1. Dirección de entrega
    String? address = await _showAddressDialog(context);
    if (address == null) return;

    if (!mounted) return;

    // 2. Método de pago
    String? paymentMethod = await _showPaymentDialog(context);
    if (paymentMethod == null) return;

    if (!mounted) return;

    // 3. Procesar pedido
    try {
      final cart = Provider.of<CartProvider>(context, listen: false);
      final items = cart.items;

      final String clienteId = user.uid;

      final pedidoData = {
        'cliente_id': clienteId,
        'subtotal': total - 50.0,
        'costo_envio': 50.0,
        'total': total,
        'estado': 'nuevo',
        'notas': address,
        'fecha_pedido': DateTime.now(),
      };

      final pedidoRef = await _firebaseService.addDocument('pedido', pedidoData);
      final pedidoId = pedidoRef.id;

      final detalles = items.map((item) => {
        'pedido_id': pedidoId,
        'producto_id': item.productoId,
        'cantidad': item.cantidad,
        'precio_unitario': item.precioUnitario / 100,
        'personalizacion': item.personalizacion,
      }).toList();

      for (var detalle in detalles) {
        await _firebaseService.addDocument('pedido_detalle', detalle);
      }

      await _firebaseService.addDocument('pago', {
        'pedido_id': pedidoId,
        'monto': total,
        'metodo_pago': paymentMethod,
        'fecha': DateTime.now(),
      });

      cart.clearCart();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Pedido confirmado con éxito! ♥')),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al procesar pedido: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  Future<String?> _showAddressDialog(BuildContext context) async {
    String address = '';
    return await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Dirección de Entrega', style: TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          onChanged: (val) => address = val,
          style: TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Escribe tu dirección completa...',
            hintStyle: TextStyle(color: AppColors.textDisabled),
            filled: true,
            fillColor: AppColors.surfaceLight,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, null), child: Text('Cancelar', style: TextStyle(color: AppColors.textSecondary))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, address),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentPink),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }

  Future<String?> _showPaymentDialog(BuildContext context) async {
    return await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Método de Pago', style: TextStyle(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Efectivo', style: TextStyle(color: AppColors.textPrimary)),
              leading: const Icon(Icons.money, color: AppColors.accentPink),
              onTap: () => Navigator.pop(context, 'efectivo'),
            ),
            ListTile(
              title: const Text('Transferencia', style: TextStyle(color: AppColors.textPrimary)),
              leading: const Icon(Icons.account_balance, color: AppColors.accentPink),
              onTap: () => Navigator.pop(context, 'transferencia'),
            ),
            ListTile(
              title: const Text('Tarjeta', style: TextStyle(color: AppColors.textPrimary)),
              leading: const Icon(Icons.credit_card, color: AppColors.accentPink),
              onTap: () => Navigator.pop(context, 'tarjeta'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final double subtotal = cart.total - (cart.items.isEmpty ? 0 : 50.0);
    final double shipping = cart.items.isEmpty ? 0 : 50.0;
    final double total = cart.total;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.accentPinkLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_offer, color: AppColors.textOnPink),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '¡Aprovecha nuestras promociones de semana!',
                    style: TextStyle(color: AppColors.textOnPink, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Navigate to promotions
                  },
                  child: const Text('Ver ofertas', style: TextStyle(color: AppColors.textOnPink, decoration: TextDecoration.underline)),
                ),
              ],
            ),
          ),
          Expanded(
            child: cart.items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.shopping_cart_outlined, color: AppColors.textDisabled, size: 64),
                        const SizedBox(height: 16),
                        Text('Tu carrito está vacío', style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return Card(
                        color: AppColors.surface,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(item.imagenUrl, width: 60, height: 60, fit: BoxFit.cover),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.nombre, style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                                    Text('\$${(item.precioUnitario / 100).toStringAsFixed(2)}', style: TextStyle(color: AppColors.accentPink)),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, color: AppColors.textPrimary),
                                    onPressed: () => cart.updateQuantity(item.productoId, item.cantidad - 1),
                                  ),
                                  Text('${item.cantidad}', style: TextStyle(color: AppColors.textPrimary)),
                                  IconButton(
                                    icon: const Icon(Icons.add, color: AppColors.textPrimary),
                                    onPressed: () => cart.updateQuantity(item.productoId, item.cantidad + 1),
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                onPressed: () => cart.removeItem(item.productoId),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Subtotal', style: TextStyle(color: AppColors.textSecondary)),
                    Text('\$${subtotal.toStringAsFixed(2)}', style: TextStyle(color: AppColors.textPrimary)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Envío', style: TextStyle(color: AppColors.textSecondary)),
                    Text('\$${shipping.toStringAsFixed(2)}', style: TextStyle(color: AppColors.textPrimary)),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(color: AppColors.textDisabled),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                    Text('\$${total.toStringAsFixed(2)}', style: TextStyle(color: AppColors.accentPink, fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: cart.items.isEmpty ? null : () => _startCheckout(total),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentPink,
                      foregroundColor: AppColors.textOnPink,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Confirmar? ♥', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
