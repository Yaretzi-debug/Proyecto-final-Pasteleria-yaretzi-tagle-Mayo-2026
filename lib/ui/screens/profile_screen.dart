import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import 'login_screen.dart';
import 'admin_screen.dart';
import 'orders_reservations_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final user = auth.user;
        final cliente = auth.cliente;
        final isAdmin = auth.isAdmin;

        if (user == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_outline, color: AppColors.textDisabled, size: 80),
                  const SizedBox(height: 24),
                  Text(
                    'Inicia sesión para gestionar tu perfil',
                    style: TextStyle(color: AppColors.textSecondary),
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
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Mi Perfil'),
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.accentPink,
                    child: Text(
                      (cliente?.nombre ?? user.email ?? 'U')[0].toUpperCase(),
                      style: TextStyle(color: AppColors.textOnPink, fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  cliente?.nombre ?? 'Usuario',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  user.email ?? '',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 32),
                _buildProfileSection(
                  context,
                  Icons.shopping_bag,
                  'Mis Pedidos',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const OrdersReservationsScreen(initialTab: 0)),
                  ),
                ),
                _buildProfileSection(
                  context,
                  Icons.event,
                  'Mis Reservaciones',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const OrdersReservationsScreen(initialTab: 1)),
                  ),
                ),
                if (isAdmin)
                  _buildProfileSection(
                    context,
                    Icons.admin_panel_settings,
                    'Panel de Administrador',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AdminScreen()),
                      );
                    },
                  ),
                const Divider(color: AppColors.textDisabled),
                _buildProfileSection(context, Icons.logout, 'Cerrar Sesión', onTap: () {
                  auth.signOut();
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileSection(BuildContext context, IconData icon, String label, {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: AppColors.accentPink),
      title: Text(label, style: TextStyle(color: AppColors.textPrimary)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textDisabled),
      onTap: onTap ?? () {
        // Navigate to orders or reservations
      },
    );
  }
}
