import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme.dart';
import '../../data/models/database_models.dart';
import '../../data/services/firebase_service.dart';
import '../../providers/auth_provider.dart';
import 'login_screen.dart';

class OrdersReservationsScreen extends StatelessWidget {
  final int initialTab;
  const OrdersReservationsScreen({super.key, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Mi Historial'),
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.history_toggle_off, color: AppColors.textDisabled, size: 80),
                const SizedBox(height: 24),
                const Text(
                  'Inicia sesión para consultar tus pedidos y reservaciones',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: 200,
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen())),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentPink,
                      foregroundColor: AppColors.textOnPink,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text('Iniciar sesión'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return DefaultTabController(
      initialIndex: initialTab,
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Historial y Reservas 📅'),
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          bottom: TabBar(
            indicatorColor: AppColors.accentPink,
            labelColor: AppColors.accentPink,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: const [
              Tab(icon: Icon(Icons.shopping_bag_outlined), text: 'Mis Pedidos'),
              Tab(icon: Icon(Icons.celebration_outlined), text: 'Reservaciones'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OrdersTab(userId: user.uid),
            _ReservationsTab(userId: user.uid),
          ],
        ),
      ),
    );
  }
}

class _OrdersTab extends StatelessWidget {
  final String userId;
  _OrdersTab({required this.userId});

  final FirebaseService _firebaseService = FirebaseService();

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'nuevo':
        return AppColors.accentPink;
      case 'produccion':
        return Colors.orange;
      case 'listo':
        return Colors.lightGreen;
      case 'entregado':
        return Colors.teal;
      case 'cancelado':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuerySnapshot>(
      future: _firebaseService.getCollection(
        'pedido',
        whereField: ['cliente_id'],
        whereValue: userId,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.accentPink));
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error al cargar pedidos: ${snapshot.error}', style: const TextStyle(color: AppColors.error)));
        }

        final docs = snapshot.data?.docs ?? [];
        // Sort in memory by date descending since we don't have composite index ready
        final orders = docs.map((doc) => Pedido.fromFirestore(doc)).toList()
          ..sort((a, b) => b.fechaPedido.compareTo(a.fechaPedido));

        if (orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.shopping_bag_outlined, color: AppColors.textDisabled, size: 64),
                const SizedBox(height: 16),
                Text('Aún no has realizado pedidos', style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final pedido = orders[index];
            final formattedDate = DateFormat('dd/MM/yyyy HH:mm').format(pedido.fechaPedido);

            return Card(
              color: AppColors.surface,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ExpansionTile(
                iconColor: AppColors.accentPink,
                collapsedIconColor: AppColors.textSecondary,
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pedido #${pedido.id.substring(0, 6).toUpperCase()}',
                      style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
                    ),
                    _buildStatusBadge(pedido.estado),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(
                    '$formattedDate • Total: \$${pedido.total.toStringAsFixed(2)}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ),
                children: [
                  const Divider(color: AppColors.textDisabled, height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detalles de la compra:',
                          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        // Load order details
                        FutureBuilder<QuerySnapshot>(
                          future: _firebaseService.getCollection(
                            'pedido_detalle',
                            whereField: ['pedido_id'],
                            whereValue: pedido.id,
                          ),
                          builder: (context, detailSnapshot) {
                            if (detailSnapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentPink)));
                            }
                            final detailDocs = detailSnapshot.data?.docs ?? [];
                            final details = detailDocs.map((doc) => PedidoDetalle.fromFirestore(doc)).toList();

                            if (details.isEmpty) {
                              return const Text('Sin detalles de productos', style: TextStyle(color: AppColors.textSecondary));
                            }

                            return ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: details.length,
                              itemBuilder: (context, dIndex) {
                                final detail = details[dIndex];
                                final price = detail.precioUnitario;
                                final itemTotal = price * detail.cantidad;

                                return FutureBuilder<DocumentSnapshot>(
                                  future: _firebaseService.getDocument('producto', detail.productoId),
                                  builder: (context, prodSnapshot) {
                                    String prodName = 'Producto';
                                    if (prodSnapshot.hasData && prodSnapshot.data!.exists) {
                                      final prodData = prodSnapshot.data!.data() as Map<String, dynamic>?;
                                      prodName = prodData?['nombre'] ?? 'Producto';
                                    }

                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 10.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '$prodName x${detail.cantidad}',
                                                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                                                ),
                                              ),
                                              Text(
                                                '\$${itemTotal.toStringAsFixed(2)}',
                                                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                                              ),
                                            ],
                                          ),
                                          if (detail.personalizacion != null && detail.personalizacion!.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 2.0, left: 8.0),
                                              child: Text(
                                                'Personalización: "${detail.personalizacion}"',
                                                style: TextStyle(color: AppColors.accentPink, fontSize: 11, fontStyle: FontStyle.italic),
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        const Divider(color: AppColors.textDisabled, height: 1),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Subtotal:', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            Text('\$${pedido.subtotal.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Envío:', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            Text('\$${pedido.costoEnvio.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total:', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
                            Text('\$${pedido.total.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.accentPink, fontWeight: FontWeight.bold, fontSize: 14)),
                          ],
                        ),
                        if (pedido.notas != null && pedido.notas!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Text('Dirección de entrega / Notas:', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(pedido.notas!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ReservationsTab extends StatelessWidget {
  final String userId;
  _ReservationsTab({required this.userId});

  final FirebaseService _firebaseService = FirebaseService();

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'solicitado':
        return Colors.amber;
      case 'confirmado':
        return Colors.green;
      case 'cancelado':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuerySnapshot>(
      future: _firebaseService.getCollection(
        'evento',
        whereField: ['cliente_id'],
        whereValue: userId,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.accentPink));
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error al cargar reservaciones: ${snapshot.error}', style: const TextStyle(color: AppColors.error)));
        }

        final docs = snapshot.data?.docs ?? [];
        final events = docs.map((doc) => Evento.fromFirestore(doc)).toList()
          ..sort((a, b) => b.fechaEvento.compareTo(a.fechaEvento));

        if (events.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.celebration_outlined, color: AppColors.textDisabled, size: 64),
                const SizedBox(height: 16),
                Text('Aún no tienes reservaciones', style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: events.length,
          itemBuilder: (context, index) {
            final evento = events[index];
            final formattedDate = DateFormat('dd/MM/yyyy').format(evento.fechaEvento);

            return Card(
              color: AppColors.surface,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Load event type name
                        FutureBuilder<DocumentSnapshot>(
                          future: _firebaseService.getDocument('tipo_evento', evento.tipoEventoId),
                          builder: (context, typeSnapshot) {
                            String typeName = 'Reservación';
                            if (typeSnapshot.hasData && typeSnapshot.data!.exists) {
                              final typeData = typeSnapshot.data!.data() as Map<String, dynamic>?;
                              typeName = typeData?['nombre'] ?? 'Reservación';
                            }
                            return Text(
                              typeName,
                              style: GoogleFonts.playfairDisplay(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          },
                        ),
                        _buildStatusBadge(evento.estado),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, color: AppColors.accentPink, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          '$formattedDate • ${evento.horaEvento ?? "Hora no definida"}',
                          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.people_outline, color: AppColors.accentPink, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          '${evento.numPersonas} personas',
                          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined, color: AppColors.accentPink, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            evento.direccionEntrega,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    if (evento.notas != null && evento.notas!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'Notas adicionales:',
                        style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        evento.notas!,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
