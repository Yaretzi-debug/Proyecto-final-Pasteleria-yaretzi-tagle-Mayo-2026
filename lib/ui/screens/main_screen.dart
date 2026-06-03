import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import 'home_screen.dart';
import 'history_screen.dart';
import 'contact_screen.dart';
import 'opinions_screen.dart';
import 'events_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'login_screen.dart';
import 'orders_reservations_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomeScreen(),
    const SearchScreen(),
    const CartScreen(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Fresh Tarts',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      drawer: Drawer(
        backgroundColor: AppColors.surface,
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            final isLoggedIn = authProvider.user != null;
            return Column(
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(color: AppColors.accentPink),
                  child: Center(
                    child: Text(
                      'Fresh Tarts',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: AppColors.textOnPink,
                          ),
                    ),
                  ),
                ),
                _buildDrawerItem(context, Icons.home, 'Home', 0),
                _buildDrawerItem(context, Icons.history, 'Nuestra Historia', null, route: const HistoryScreen()),
                _buildDrawerItem(context, Icons.event, 'Eventos', null, route: const EventsScreen()),
                _buildDrawerItem(context, Icons.rate_review, 'Opiniones', null, route: const OpinionsScreen()),
                _buildDrawerItem(context, Icons.contact_mail, 'Contacto', null, route: const ContactScreen()),
                const Divider(color: AppColors.textDisabled),
                if (isLoggedIn)
                  _buildDrawerItem(
                    context,
                    Icons.shopping_bag,
                    'Mis Pedidos',
                    null,
                    route: const OrdersReservationsScreen(initialTab: 0),
                  ),
                _buildDrawerItem(
                  context,
                  isLoggedIn ? Icons.logout : Icons.login,
                  isLoggedIn ? 'Cerrar Sesión' : 'Iniciar Sesión',
                  null,
                ),
              ],
            );
          },
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF3A2F2F),
        selectedItemColor: AppColors.accentPink,
        unselectedItemColor: AppColors.textDisabled,
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          const BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          const BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
          const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String label, int? index, {Widget? route}) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textPrimary),
      title: Text(label, style: TextStyle(color: AppColors.textPrimary)),
      onTap: () {
        Navigator.pop(context);
        if (index != null) {
          setState(() {
            _selectedIndex = index;
          });
        } else if (route != null) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => route));
        } else {
          if (label == 'Cerrar Sesión') {
            Provider.of<AuthProvider>(context, listen: false).signOut();
          } else if (label == 'Iniciar Sesión') {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
          }
        }
      },
    );
  }
}
