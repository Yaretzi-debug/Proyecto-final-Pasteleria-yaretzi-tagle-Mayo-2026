import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme.dart';
import '../../data/services/firebase_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  bool _isSeeding = false;

  Future<void> _runSeed({bool force = false}) async {
    if (force) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('⚠️ Re-sembrar Base de Datos', style: TextStyle(color: AppColors.textPrimary)),
          content: const Text(
            '¿Estás seguro? Esto BORRARÁ todos los datos actuales y los reemplazará con datos semilla nuevos.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              child: const Text('Borrar y Re-sembrar'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    setState(() => _isSeeding = true);
    try {
      await _firebaseService.seedDatabase(forceSeed: force);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Base de datos sembrada con éxito! ♥'), backgroundColor: AppColors.success),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al sembrar base de datos: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isSeeding = false);
    }
  }

  Widget _buildDashboardCard(BuildContext context, String title, IconData icon, Color color, List<Map<String, dynamic>> collections) {
    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: AppColors.textDisabled),
            ...collections.map((col) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(col['icon'] as IconData, color: AppColors.accentPink, size: 20),
              title: Text(col['label'] as String, style: const TextStyle(color: AppColors.textPrimary)),
              trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.textDisabled, size: 14),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminCrudScreen(
                      collectionName: col['name'] as String,
                      label: col['label'] as String,
                      schema: col['schema'] as Map<String, dynamic>,
                    ),
                  ),
                );
              },
            )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Panel de Control Admin 👑'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Database seeding card
            Card(
              color: AppColors.accentPinkLight,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.storage, color: AppColors.textOnPink, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Configuración de Datos Semilla',
                            style: TextStyle(color: AppColors.textOnPink, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            'Genera automáticamente categorías, productos, tipos de evento y opiniones de muestra.',
                            style: TextStyle(color: AppColors.textOnPink.withValues(alpha: 0.8), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _isSeeding
                      ? const CircularProgressIndicator(color: AppColors.textOnPink)
                      : ElevatedButton(
                          onPressed: _runSeed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accentPink,
                            foregroundColor: AppColors.textOnPink,
                            shape: const StadiumBorder(),
                          ),
                          child: const Text('Sembrar'),
                        ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Gestión de Colecciones',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildDashboardCard(context, 'Catálogo', Icons.cake, AppColors.accentPink, [
              {
                'name': 'categoria',
                'label': 'Categorías',
                'icon': Icons.category,
                'schema': {'nombre': 'text', 'descripcion': 'text', 'imagen_url': 'text', 'activo': 'bool'}
              },
              {
                'name': 'producto',
                'label': 'Productos',
                'icon': Icons.bakery_dining,
                'schema': {'nombre': 'text', 'categoria_id': 'relation:categoria', 'descripcion': 'text', 'precio_venta': 'number', 'imagen_url': 'text', 'disponible': 'bool', 'activo': 'bool'}
              },
            ]),
            const SizedBox(height: 16),
            _buildDashboardCard(context, 'Pedidos y Clientes', Icons.shopping_cart, AppColors.accentPink, [
              {
                'name': 'pedido',
                'label': 'Pedidos',
                'icon': Icons.receipt_long,
                'schema': {'cliente_id': 'text', 'estado': 'dropdown:nuevo,produccion,listo,entregado,cancelado', 'subtotal': 'number', 'costo_envio': 'number', 'total': 'number', 'notas': 'text'}
              },
              {
                'name': 'cliente',
                'label': 'Clientes',
                'icon': Icons.people,
                'schema': {'nombre': 'text', 'email': 'text', 'telefono': 'text', 'direccion': 'text', 'notas': 'text'}
              },
            ]),
            const SizedBox(height: 16),
            _buildDashboardCard(context, 'Eventos', Icons.event, AppColors.accentPink, [
              {
                'name': 'tipo_evento',
                'label': 'Tipos de Evento',
                'icon': Icons.party_mode,
                'schema': {'nombre': 'text', 'descripcion': 'text', 'imagen_url': 'text'}
              },
              {
                'name': 'evento',
                'label': 'Reservaciones de Eventos',
                'icon': Icons.calendar_month,
                'schema': {'cliente_id': 'text', 'tipo_evento_id': 'relation:tipo_evento', 'fecha_evento': 'date', 'hora_evento': 'text', 'num_personas': 'number', 'direccion_entrega': 'text', 'estado': 'dropdown:solicitado,confirmado,cancelado', 'notas': 'text'}
              },
            ]),
            const SizedBox(height: 16),
            _buildDashboardCard(context, 'Interacciones', Icons.rate_review, AppColors.accentPink, [
              {
                'name': 'opinion',
                'label': 'Opiniones y Reseñas',
                'icon': Icons.reviews,
                'schema': {'cliente_id': 'text', 'calificacion': 'number', 'comentario': 'text', 'likes': 'number', 'visible': 'bool'}
              },
              {
                'name': 'promocion',
                'label': 'Promociones',
                'icon': Icons.discount,
                'schema': {'titulo': 'text', 'descripcion': 'text', 'descuento_pct': 'number', 'descuento_monto': 'number', 'imagen_url': 'text', 'activa': 'bool'}
              },
            ]),
            const SizedBox(height: 16),
            _buildDashboardCard(context, 'Personal', Icons.admin_panel_settings, AppColors.accentPink, [
              {
                'name': 'usuario',
                'label': 'Usuarios del Sistema',
                'icon': Icons.badge,
                'schema': {'nombre': 'text', 'email': 'text', 'rol': 'dropdown:admin,vendedor,produccion', 'activo': 'bool'}
              },
            ]),
          ],
        ),
      ),
    );
  }
}

class AdminCrudScreen extends StatefulWidget {
  final String collectionName;
  final String label;
  final Map<String, dynamic> schema;

  const AdminCrudScreen({
    super.key,
    required this.collectionName,
    required this.label,
    required this.schema,
  });

  @override
  State<AdminCrudScreen> createState() => _AdminCrudScreenState();
}

class _AdminCrudScreenState extends State<AdminCrudScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  bool _isLoading = false;
  List<DocumentSnapshot> _documents = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final snap = await _firebaseService.getCollection(widget.collectionName);
      setState(() {
        _documents = snap.docs;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar datos: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteRecord(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Confirmar Eliminación', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('¿Estás seguro de que deseas eliminar este registro permanentemente?', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _firebaseService.deleteDocument(widget.collectionName, id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registro eliminado con éxito'), backgroundColor: AppColors.success),
        );
        _loadData();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar registro: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _openForm({DocumentSnapshot? document}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminFormScreen(
          collectionName: widget.collectionName,
          label: widget.label,
          schema: widget.schema,
          document: document,
        ),
      ),
    );

    if (result == true) {
      _loadData();
    }
  }

  String _getItemTitle(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    if (data.containsKey('nombre')) return data['nombre'] as String;
    if (data.containsKey('titulo')) return data['titulo'] as String;
    if (data.containsKey('concepto')) return data['concepto'] as String;
    return 'ID: ${doc.id.substring(0, 8)}...';
  }

  String _getItemSubtitle(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    if (widget.collectionName == 'producto' && data.containsKey('precio_venta')) {
      return '\$${(data['precio_venta'] as num).toStringAsFixed(2)}';
    }
    if (widget.collectionName == 'pedido' && data.containsKey('total')) {
      return 'Estado: ${data['estado']} • Total: \$${(data['total'] as num).toStringAsFixed(2)}';
    }
    if (data.containsKey('email')) return data['email'] as String;
    if (data.containsKey('descripcion')) return data['descripcion'] as String;
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.label),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accentPink))
          : _documents.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.hourglass_empty, color: AppColors.textDisabled, size: 64),
                      const SizedBox(height: 16),
                      Text('No hay registros en esta colección', style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _documents.length,
                  itemBuilder: (context, index) {
                    final doc = _documents[index];
                    return Card(
                      color: AppColors.surface,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        title: Text(_getItemTitle(doc), style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                        subtitle: Text(_getItemSubtitle(doc), style: const TextStyle(color: AppColors.textSecondary)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: AppColors.accentPink),
                              onPressed: () => _openForm(document: doc),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: AppColors.error),
                              onPressed: () => _deleteRecord(doc.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accentPink,
        foregroundColor: AppColors.textOnPink,
        child: const Icon(Icons.add),
        onPressed: () => _openForm(),
      ),
    );
  }
}

class AdminFormScreen extends StatefulWidget {
  final String collectionName;
  final String label;
  final Map<String, dynamic> schema;
  final DocumentSnapshot? document;

  const AdminFormScreen({
    super.key,
    required this.collectionName,
    required this.label,
    required this.schema,
    this.document,
  });

  @override
  State<AdminFormScreen> createState() => _AdminFormScreenState();
}

class _AdminFormScreenState extends State<AdminFormScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {};
  final Map<String, TextEditingController> _controllers = {};
  bool _isSaving = false;
  final Map<String, List<DropdownMenuItem<String>>> _relationOptions = {};

  @override
  void initState() {
    super.initState();
    // Populate form data if editing
    final docData = widget.document?.data() as Map<String, dynamic>? ?? {};

    widget.schema.forEach((key, type) {
      if (docData.containsKey(key)) {
        _formData[key] = docData[key];
      } else {
        if (type == 'bool') {
          _formData[key] = true;
        } else if (type == 'number') {
          _formData[key] = 0.0;
        } else if (type == 'date') {
          _formData[key] = DateTime.now();
        } else {
          _formData[key] = '';
        }
      }

      if (type == 'text' || type == 'number') {
        _controllers[key] = TextEditingController(text: _formData[key].toString());
      }
    });

    _loadRelations();
  }

  Future<void> _loadRelations() async {
    for (var key in widget.schema.keys) {
      final type = widget.schema[key] as String;
      if (type.startsWith('relation:')) {
        final relCollection = type.split(':')[1];
        try {
          final snap = await _firebaseService.getCollection(relCollection);
          final items = snap.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final name = data['nombre'] ?? data['titulo'] ?? doc.id;
            return DropdownMenuItem<String>(
              value: doc.id,
              child: Text(name as String, style: const TextStyle(color: AppColors.textPrimary)),
            );
          }).toList();

          setState(() {
            _relationOptions[key] = items;
          });
        } catch (e) {
          debugPrint('Error loading relations: $e');
        }
      }
    }
  }

  @override
  void dispose() {
    _controllers.forEach((_, controller) => controller.dispose());
    super.dispose();
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isSaving = true);

    try {
      // Process text/number controllers into _formData
      widget.schema.forEach((key, type) {
        if (type == 'text') {
          _formData[key] = _controllers[key]!.text;
        } else if (type == 'number') {
          _formData[key] = num.tryParse(_controllers[key]!.text) ?? 0.0;
        }
      });

      if (widget.document != null) {
        // Edit
        await _firebaseService.setData(widget.collectionName, widget.document!.id, _formData);
      } else {
        // Create
        // Generate random ID or use set
        await _firebaseService.addDocument(widget.collectionName, _formData);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Datos guardados con éxito ♥'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar datos: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildFieldInput(String key, String type) {
    if (type == 'text') {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: TextFormField(
          controller: _controllers[key],
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            labelText: key.toUpperCase().replaceAll('_', ' '),
            labelStyle: const TextStyle(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.surfaceLight,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          validator: (val) => (val == null || val.isEmpty) ? 'Campo requerido' : null,
        ),
      );
    }

    if (type == 'number') {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: TextFormField(
          controller: _controllers[key],
          style: const TextStyle(color: AppColors.textPrimary),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: key.toUpperCase().replaceAll('_', ' '),
            labelStyle: const TextStyle(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.surfaceLight,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          validator: (val) => (val == null || val.isEmpty) ? 'Campo requerido' : null,
        ),
      );
    }

    if (type == 'bool') {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: SwitchListTile(
          title: Text(key.toUpperCase().replaceAll('_', ' '), style: const TextStyle(color: AppColors.textPrimary)),
          value: _formData[key] as bool? ?? true,
          activeThumbColor: AppColors.accentPink,
          onChanged: (val) {
            setState(() {
              _formData[key] = val;
            });
          },
        ),
      );
    }

    if (type.startsWith('dropdown:')) {
      final options = type.split(':')[1].split(',');
      final currentVal = _formData[key]?.toString() ?? options.first;
      
      // Ensure current value is inside the options
      final dropdownValue = options.contains(currentVal) ? currentVal : options.first;

      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: DropdownButtonFormField<String>(
          initialValue: dropdownValue,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            labelText: key.toUpperCase().replaceAll('_', ' '),
            labelStyle: const TextStyle(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.surfaceLight,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          dropdownColor: AppColors.surface,
          items: options.map((opt) => DropdownMenuItem<String>(
            value: opt,
            child: Text(opt.toUpperCase(), style: const TextStyle(color: AppColors.textPrimary)),
          )).toList(),
          onChanged: (val) {
            setState(() {
              _formData[key] = val;
            });
          },
        ),
      );
    }

    if (type.startsWith('relation:')) {
      final items = _relationOptions[key] ?? [];
      final currentVal = _formData[key]?.toString() ?? '';
      
      String? dropdownValue;
      if (items.any((item) => item.value == currentVal)) {
        dropdownValue = currentVal;
      } else if (items.isNotEmpty) {
        dropdownValue = items.first.value;
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: DropdownButtonFormField<String>(
          initialValue: dropdownValue,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            labelText: key.toUpperCase().replaceAll('_', ' '),
            labelStyle: const TextStyle(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.surfaceLight,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
          dropdownColor: AppColors.surface,
          items: items,
          onChanged: (val) {
            setState(() {
              _formData[key] = val;
            });
          },
        ),
      );
    }

    if (type == 'date') {
      DateTime currentDate = _formData[key] is Timestamp 
          ? (_formData[key] as Timestamp).toDate() 
          : (_formData[key] as DateTime? ?? DateTime.now());

      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: currentDate,
              firstDate: DateTime.now().subtract(const Duration(days: 365)),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (picked != null) {
              setState(() {
                _formData[key] = picked;
              });
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${key.toUpperCase().replaceAll('_', ' ')}: ${currentDate.day}/${currentDate.month}/${currentDate.year}',
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
                const Icon(Icons.calendar_today, color: AppColors.accentPink),
              ],
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.document != null ? 'Editar Registro' : 'Nuevo Registro'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              ...widget.schema.keys.map((key) => _buildFieldInput(key, widget.schema[key] as String)),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentPink,
                    foregroundColor: AppColors.textOnPink,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: AppColors.textOnPink)
                      : const Text('Guardar Registro ♥', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
