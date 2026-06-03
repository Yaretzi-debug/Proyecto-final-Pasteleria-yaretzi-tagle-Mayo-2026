import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../data/models/database_models.dart';
import '../../data/services/firebase_service.dart';
import '../../providers/auth_provider.dart';
import 'login_screen.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  TipoEvento? _selectedTipo;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final TextEditingController _personsController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _personsController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitReservation() async {
    if (_selectedTipo == null || _selectedDate == null || _selectedTime == null || _personsController.text.isEmpty || _addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, completa todos los campos requeridos')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final clienteId = authProvider.user?.uid ?? 'dummy_cliente_id';

      final eventoData = {
        'cliente_id': clienteId,
        'tipo_evento_id': _selectedTipo!.id,
        'fecha_evento': _selectedDate,
        'hora_evento': '${_selectedTime!.hour}:${_selectedTime!.minute}',
        'num_personas': int.tryParse(_personsController.text) ?? 0,
        'direccion_entrega': _addressController.text,
        'notas': _notesController.text,
        'estado': 'solicitado',
        'created_at': DateTime.now(),
      };

      await _firebaseService.addDocument('evento', eventoData);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Te contactaremos pronto ♥')),
      );

      // Clear form
      setState(() {
        _selectedTipo = null;
        _selectedDate = null;
        _selectedTime = null;
        _personsController.clear();
        _addressController.clear();
        _notesController.clear();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al solicitar reservación: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Eventos 🎊'),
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
                const Icon(Icons.event_note, color: AppColors.textDisabled, size: 80),
                const SizedBox(height: 24),
                const Text(
                  'Inicia sesión para solicitar una reservación de evento',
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Eventos 🎊'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selecciona el tipo de evento para el cual deseas hacer una reservación.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            FutureBuilder<List<TipoEvento>>(
              future: _firebaseService.getCollection('tipo_evento').then((snap) => snap.docs.map((doc) => TipoEvento.fromFirestore(doc)).toList()),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.accentPink));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Text('No hay tipos de evento disponibles', style: TextStyle(color: AppColors.textSecondary));
                }

                final tipos = snapshot.data!;
                return RadioGroup<TipoEvento>(
                  groupValue: _selectedTipo,
                  onChanged: (val) => setState(() => _selectedTipo = val),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tipos.length,
                    itemBuilder: (context, index) {
                      final tipo = tipos[index];
                      final isSelected = _selectedTipo?.id == tipo.id;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedTipo = tipo),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          height: 120,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? AppColors.accentPink : Colors.transparent,
                              width: 3,
                            ),
                            image: DecorationImage(
                              image: tipo.imagenUrl != null ? NetworkImage(tipo.imagenUrl!) : const AssetImage('assets/placeholder_event.jpg') as ImageProvider,
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Container(
                                color: Colors.black.withValues(alpha: 0.4),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    tipo.nombre,
                                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 16,
                                top: 16,
                                child: Radio<TipoEvento>(
                                  value: tipo,
                                  activeColor: AppColors.accentPink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            if (_selectedTipo != null) ...[
              const SizedBox(height: 32),
              Text(
                'Detalles de reservación',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _buildDateField(),
              const SizedBox(height: 16),
              _buildTimeField(),
              const SizedBox(height: 16),
              _buildTextField(_personsController, 'Número aprox. de personas', Icons.people),
              const SizedBox(height: 16),
              _buildTextField(_addressController, 'Dirección de entrega / lugar del evento', Icons.location_on),
              const SizedBox(height: 16),
              _buildTextField(_notesController, 'Notas adicionales', Icons.note, maxLines: 3),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitReservation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentPink,
                    foregroundColor: AppColors.textOnPink,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                    ? const CircularProgressIndicator(color: AppColors.textOnPink)
                    : const Text('Solicitar reservación ♥', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: AppColors.textPrimary, size: 20),
            const SizedBox(width: 12),
            Text(
              _selectedDate == null
                ? 'Seleccionar fecha...'
                : DateFormat('dd/MM/yyyy').format(_selectedDate!),
              style: TextStyle(color: _selectedDate == null ? AppColors.textDisabled : AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeField() {
    return InkWell(
      onTap: _pickTime,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time, color: AppColors.textPrimary, size: 20),
            const SizedBox(width: 12),
            Text(
              _selectedTime == null
                ? 'Seleccionar hora...'
                : _selectedTime!.format(context),
              style: TextStyle(color: _selectedTime == null ? AppColors.textDisabled : AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.textSecondary),
        prefixIcon: Icon(icon, color: AppColors.accentPink),
        filled: true,
        fillColor: AppColors.surfaceLight,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}
