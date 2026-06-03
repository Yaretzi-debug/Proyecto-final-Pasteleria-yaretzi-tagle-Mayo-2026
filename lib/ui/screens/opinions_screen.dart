import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme.dart';
import '../../data/models/database_models.dart';
import '../../data/services/firebase_service.dart';
import '../../providers/auth_provider.dart';
import 'login_screen.dart';

class OpinionsScreen extends StatefulWidget {
  const OpinionsScreen({super.key});

  @override
  State<OpinionsScreen> createState() => _OpinionsScreenState();
}

class _OpinionsScreenState extends State<OpinionsScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  int _currentRating = 0;
  final TextEditingController _commentController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<bool> _checkDeliveredOrders(String userId) async {
    try {
      final snap = await _firebaseService.getCollection(
        'pedido',
        whereField: ['cliente_id'],
        whereValue: userId,
      );
      return snap.docs.any((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return data['estado'] == 'entregado';
      });
    } catch (e) {
      debugPrint('Error checking delivered orders: $e');
      return false;
    }
  }

  Future<void> _submitOpinion(String userId) async {
    if (_currentRating == 0 || _commentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecciona una calificación y escribe un comentario')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _firebaseService.addDocument('opinion', {
        'cliente_id': userId,
        'calificacion': _currentRating,
        'comentario': _commentController.text,
        'likes': 0,
        'fecha': DateTime.now(),
        'visible': true,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Gracias por tu opinión! ♥')),
      );

      setState(() {
        _currentRating = 0;
        _commentController.clear();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al enviar opinión: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Opiniones'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Review Card conditionally shown
            Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                final user = authProvider.user;
                if (user == null) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Inicia sesión para dejar una reseña',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen())),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accentPink,
                            foregroundColor: AppColors.textOnPink,
                            shape: const StadiumBorder(),
                          ),
                          child: const Text('Iniciar sesión'),
                        ),
                      ],
                    ),
                  );
                }

                return FutureBuilder<bool>(
                  future: _checkDeliveredOrders(user.uid),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: AppColors.accentPink));
                    }
                    
                    final hasDelivered = snapshot.data ?? false;
                    if (!hasDelivered) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          'Solo los clientes con al menos un pedido entregado pueden dejar una reseña. ¡Haz tu primer pedido hoy! ♥',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Déjanos tu reseña',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (index) {
                              return IconButton(
                                icon: Icon(
                                  index < _currentRating ? Icons.star : Icons.star_outline,
                                  color: AppColors.accentPink,
                                  size: 32,
                                ),
                                onPressed: () => setState(() => _currentRating = index + 1),
                              );
                            }),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _commentController,
                            maxLines: 3,
                            style: const TextStyle(color: AppColors.textPrimary),
                            decoration: InputDecoration(
                              hintText: 'Escribe tu opinión aquí...',
                              hintStyle: const TextStyle(color: AppColors.textDisabled),
                              filled: true,
                              fillColor: AppColors.surfaceLight,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : () => _submitOpinion(user.uid),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accentPink,
                                foregroundColor: AppColors.textOnPink,
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: _isLoading
                                ? const CircularProgressIndicator(color: AppColors.textOnPink)
                                : const Text('Enviar Opinión', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 32),
            Text(
              'Lo que dicen nuestros clientes',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Opinion>>(
              future: _firebaseService.getCollection('opinion', whereField: ['visible'], whereValue: true)
                  .then((snap) => snap.docs.map((doc) => Opinion.fromFirestore(doc)).toList()),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.accentPink));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Text('No hay opiniones aún', style: TextStyle(color: AppColors.textSecondary));
                }

                final opinions = snapshot.data!;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: opinions.length,
                  itemBuilder: (context, index) {
                    final op = opinions[index];
                    return _buildOpinionCard(context, op);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpinionCard(BuildContext context, Opinion op) {
    return FutureBuilder<DocumentSnapshot>(
      future: _firebaseService.getDocument('cliente', op.clienteId),
      builder: (context, snapshot) {
        String name = 'Usuario Anónimo';
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>?;
          name = data?['nombre'] ?? 'Usuario';
        } else if (op.clienteId.startsWith('anonimo_')) {
          name = 'Cliente Satisfecho';
        }

        final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.accentPink,
                    child: Text(
                      initial,
                      style: const TextStyle(color: AppColors.textOnPink, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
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
              const SizedBox(height: 12),
              Text(
                '"${op.comentario}"',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.favorite, color: AppColors.accentPink, size: 20),
                    onPressed: () async {
                      try {
                        await _firebaseService.updateDocument('opinion', op.id, {
                          'likes': op.likes + 1,
                        });
                        setState(() {}); // Recargar la lista
                      } catch (e) {
                        debugPrint('Error al dar like: $e');
                      }
                    },
                  ),
                  Text('${op.likes}', style: const TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
