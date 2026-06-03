import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../widgets/tarts_button.dart';
import '../widgets/tarts_input.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacto', style: TextStyle(fontFamily: 'Playfair Display')),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¡Contáctanos!',
              style: TextStyle(
                color: AppColors.accentPink,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                fontFamily: 'Playfair Display',
              ),
            ),
            const Text(
              'Estamos felices de escucharte',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _socialButton(Icons.camera_alt, 'Instagram'),
                _socialButton(Icons.facebook, 'Facebook'),
                _socialButton(Icons.alternate_email, 'X'),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.phone, color: AppColors.accentPink),
                  const SizedBox(width: 8),
                  Text(
                    '+52 656-350-5708',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Text(
              '¡Sugerencias!',
              style: TextStyle(
                color: AppColors.accentPink,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFamily: 'Playfair Display',
              ),
            ),
            const SizedBox(height: 16),
            TartsInput(
              controller: _controller,
              hintText: 'Escribe tus dudas, sugerencias o comentarios...',
            ),
            const SizedBox(height: 24),
            Center(
              child: TartsButton(
                title: 'Enviar ♥',
                onPress: () {
                  // Implement Firebase Sugerencia insert here
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _socialButton(IconData icon, String label) {
    return Column(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.accentPink,
          child: Icon(icon, color: AppColors.textOnPink),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }
}
