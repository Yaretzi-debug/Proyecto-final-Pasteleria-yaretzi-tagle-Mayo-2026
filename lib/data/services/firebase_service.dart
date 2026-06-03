import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Auth
  Stream<User?> get userStream => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signUp(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Firestore Generic Wrappers
  Future<DocumentSnapshot> getDocument(String collection, String id) async {
    return await _firestore.collection(collection).doc(id).get();
  }

  Future<QuerySnapshot> getCollection(String collection, {List<String>? whereField, dynamic whereValue, String? orderByField, bool descending = true}) async {
    Query query = _firestore.collection(collection);
    if (whereField != null && whereValue != null) {
      query = query.where(whereField[0], isEqualTo: whereValue);
    }
    if (orderByField != null) {
      query = query.orderBy(orderByField, descending: descending);
    }
    return await query.get();
  }

  Future<void> setData(String collection, String id, Map<String, dynamic> data) async {
    await _firestore.collection(collection).doc(id).set(data, SetOptions(merge: true));
  }

  Future<DocumentReference> addDocument(String collection, Map<String, dynamic> data) async {
    return await _firestore.collection(collection).add(data);
  }

  Future<void> updateDocument(String collection, String id, Map<String, dynamic> data) async {
    await _firestore.collection(collection).doc(id).update(data);
  }

  Future<void> deleteDocument(String collection, String id) async {
    await _firestore.collection(collection).doc(id).delete();
  }

  // Storage
  Future<String> uploadFile(String path, Uint8List fileBytes) async {
    Reference ref = FirebaseStorage.instance.ref().child(path);
    UploadTask uploadTask = ref.putData(fileBytes);
    TaskSnapshot snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  // ═══════════════════════════════════════════
  // Database Seeding — Datos Semilla Completos
  // Cubre TODAS las tablas del DATABASE_SCHEMA.md
  // ═══════════════════════════════════════════

  /// Borra todas las colecciones de la base de datos.
  Future<void> clearDatabase() async {
    final collections = [
      'categoria', 'producto', 'receta', 'receta_ingrediente',
      'proveedor', 'ingrediente', 'movimiento_inventario',
      'cliente', 'pedido', 'pedido_detalle',
      'tipo_evento', 'evento',
      'opinion', 'opinion_like',
      'pago', 'gasto',
      'promocion', 'usuario', 'sugerencia',
    ];
    for (var col in collections) {
      final snap = await _firestore.collection(col).get();
      final batch = _firestore.batch();
      for (var doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  /// Siembra la base de datos con datos de ejemplo.
  /// [forceSeed] = true borra todo y re-siembra.
  Future<void> seedDatabase({bool forceSeed = false}) async {
    // Verificar si ya está sembrado
    if (!forceSeed) {
      final categoriesSnap = await _firestore.collection('categoria').limit(1).get();
      if (categoriesSnap.docs.isNotEmpty) {
        return; // Ya existe data
      }
    } else {
      await clearDatabase();
    }

    // ═══════════════════════════════════════════
    // 1. CATEGORÍAS
    // ═══════════════════════════════════════════
    final Map<String, String> categoryIds = {};
    final categories = [
      {
        'nombre': 'Tartas',
        'descripcion': 'Deliciosas tartas artesanales hechas a mano con frutas frescas y cremas finas.',
        'imagen_url': 'https://images.unsplash.com/photo-1519869325930-281384150729?w=600',
        'activo': true,
      },
      {
        'nombre': 'Pasteles',
        'descripcion': 'Pasteles premium con decoraciones románticas y sabores inolvidables.',
        'imagen_url': 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=600',
        'activo': true,
      },
      {
        'nombre': 'Galletas',
        'descripcion': 'Galletas artesanales crujientes por fuera y suaves por dentro.',
        'imagen_url': 'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?w=600',
        'activo': true,
      },
      {
        'nombre': 'Macarons',
        'descripcion': 'Macarons franceses tradicionales con ganaches de sabores intensos.',
        'imagen_url': 'https://images.unsplash.com/photo-1569864358642-9d1684040f43?w=600',
        'activo': true,
      },
      {
        'nombre': 'Cupcakes',
        'descripcion': 'Cupcakes decorados con betún artístico y sabores variados.',
        'imagen_url': 'https://images.unsplash.com/photo-1486427944544-d2c246c4df14?w=600',
        'activo': true,
      },
    ];

    for (var cat in categories) {
      final docRef = await _firestore.collection('categoria').add(cat);
      categoryIds[cat['nombre'] as String] = docRef.id;
    }

    // ═══════════════════════════════════════════
    // 2. PRODUCTOS
    // ═══════════════════════════════════════════
    final Map<String, String> productIds = {};
    final products = [
      // Tartas
      {
        'categoria_key': 'Tartas',
        'nombre': 'Tarta de Limón',
        'descripcion': 'Tarta de pasta suculenta, crema de limón intensa y merengue italiano tostado. Una explosión cítrica que conquista desde el primer bocado.',
        'precio_venta': 120.00,
        'imagen_url': 'https://images.unsplash.com/photo-1519869325930-281384150729?w=600',
        'disponible': true,
        'activo': true,
      },
      {
        'categoria_key': 'Tartas',
        'nombre': 'Tarta de Fresa',
        'descripcion': 'Base crujiente de mantequilla rellena con crema pastelera de vainilla y fresas frescas de temporada.',
        'precio_venta': 130.00,
        'imagen_url': 'https://images.unsplash.com/photo-1464305795204-6f5bfee7bb81?w=600',
        'disponible': true,
        'activo': true,
      },
      {
        'categoria_key': 'Tartas',
        'nombre': 'Tarta de Chocolate Belga',
        'descripcion': 'Base de galleta de chocolate, ganache triple de chocolate belga y virutas de cacao.',
        'precio_venta': 150.00,
        'imagen_url': 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=600',
        'disponible': true,
        'activo': true,
      },
      // Pasteles
      {
        'categoria_key': 'Pasteles',
        'nombre': 'Pastel Red Velvet',
        'descripcion': 'Pastel suave de cacao rojo con tres capas y betún cremoso de queso crema importado.',
        'precio_venta': 350.00,
        'imagen_url': 'https://images.unsplash.com/photo-1586985289688-ca9cf499194a?w=600',
        'disponible': true,
        'activo': true,
      },
      {
        'categoria_key': 'Pasteles',
        'nombre': 'Pastel Coquette',
        'descripcion': 'Nuestra especialidad romántica decorada con listones rosas de fondant, perlas de azúcar y flores comestibles.',
        'precio_venta': 450.00,
        'imagen_url': 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=600',
        'disponible': true,
        'activo': true,
      },
      {
        'categoria_key': 'Pasteles',
        'nombre': 'Pastel de Zanahoria',
        'descripcion': 'Bizcocho húmedo de zanahoria con nuez pecana, cubierto de frosting de queso crema y canela.',
        'precio_venta': 320.00,
        'imagen_url': 'https://images.unsplash.com/photo-1621303837174-89787a7d4729?w=600',
        'disponible': true,
        'activo': true,
      },
      {
        'categoria_key': 'Pasteles',
        'nombre': 'Pastel Tres Leches',
        'descripcion': 'Clásico bizcocho empapado en mezcla de tres leches, cubierto con crema batida y canela.',
        'precio_venta': 280.00,
        'imagen_url': 'https://images.unsplash.com/photo-1562440499-64c9a111f713?w=600',
        'disponible': true,
        'activo': true,
      },
      // Galletas
      {
        'categoria_key': 'Galletas',
        'nombre': 'Galleta Choco Chips',
        'descripcion': 'Galleta de mantequilla dorada con trozos grandes de chocolate semi-amargo belga.',
        'precio_venta': 30.00,
        'imagen_url': 'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?w=600',
        'disponible': true,
        'activo': true,
      },
      {
        'categoria_key': 'Galletas',
        'nombre': 'Galleta Red Velvet',
        'descripcion': 'Galleta horneada al punto con chocolate blanco y textura suave tipo brownie.',
        'precio_venta': 35.00,
        'imagen_url': 'https://images.unsplash.com/photo-1558961309-dbdf000a1291?w=600',
        'disponible': true,
        'activo': true,
      },
      {
        'categoria_key': 'Galletas',
        'nombre': 'Galleta de Avena y Pasas',
        'descripcion': 'Galleta crujiente de avena integral con pasas y toque de canela.',
        'precio_venta': 25.00,
        'imagen_url': 'https://images.unsplash.com/photo-1590080875515-8a3a8dc5735e?w=600',
        'disponible': true,
        'activo': true,
      },
      // Macarons
      {
        'categoria_key': 'Macarons',
        'nombre': 'Macaron de Frambuesa',
        'descripcion': 'Macaron crujiente relleno con una reducción de frambuesas silvestres.',
        'precio_venta': 40.00,
        'imagen_url': 'https://images.unsplash.com/photo-1569864358642-9d1684040f43?w=600',
        'disponible': true,
        'activo': true,
      },
      {
        'categoria_key': 'Macarons',
        'nombre': 'Macaron de Pistache',
        'descripcion': 'Macaron tradicional relleno de crema untuosa de pistaches tostados.',
        'precio_venta': 40.00,
        'imagen_url': 'https://images.unsplash.com/photo-1569864358642-9d1684040f43?w=600',
        'disponible': true,
        'activo': true,
      },
      {
        'categoria_key': 'Macarons',
        'nombre': 'Macaron de Chocolate',
        'descripcion': 'Macaron de cacao intenso relleno de ganache de chocolate oscuro 70%.',
        'precio_venta': 40.00,
        'imagen_url': 'https://images.unsplash.com/photo-1558326567-98ae2405596b?w=600',
        'disponible': true,
        'activo': true,
      },
      // Cupcakes
      {
        'categoria_key': 'Cupcakes',
        'nombre': 'Cupcake de Vainilla',
        'descripcion': 'Cupcake esponjoso de vainilla natural con betún de mantequilla rosa.',
        'precio_venta': 45.00,
        'imagen_url': 'https://images.unsplash.com/photo-1486427944544-d2c246c4df14?w=600',
        'disponible': true,
        'activo': true,
      },
      {
        'categoria_key': 'Cupcakes',
        'nombre': 'Cupcake de Chocolate',
        'descripcion': 'Cupcake de cacao belga con frosting de chocolate con leche y sprinkles artesanales.',
        'precio_venta': 50.00,
        'imagen_url': 'https://images.unsplash.com/photo-1587668178277-295251f900ce?w=600',
        'disponible': true,
        'activo': true,
      },
    ];

    for (var prod in products) {
      final catKey = prod['categoria_key'] as String;
      final catId = categoryIds[catKey];
      if (catId != null) {
        final prodData = Map<String, dynamic>.from(prod)..remove('categoria_key');
        prodData['categoria_id'] = catId;
        prodData['created_at'] = FieldValue.serverTimestamp();
        final docRef = await _firestore.collection('producto').add(prodData);
        productIds[prod['nombre'] as String] = docRef.id;
      }
    }

    // ═══════════════════════════════════════════
    // 3. PROVEEDORES
    // ═══════════════════════════════════════════
    final Map<String, String> proveedorIds = {};
    final proveedores = [
      {
        'nombre': 'Distribuidora La Central',
        'contacto': 'Carlos Mendoza',
        'telefono': '555-123-4567',
        'email': 'ventas@lacentral.mx',
        'direccion': 'Av. Insurgentes Sur 1234, CDMX',
      },
      {
        'nombre': 'Chocolates Belga MX',
        'contacto': 'María López',
        'telefono': '555-987-6543',
        'email': 'pedidos@chocolatesbelga.mx',
        'direccion': 'Col. Roma Norte 567, CDMX',
      },
      {
        'nombre': 'Frutas Selectas del Valle',
        'contacto': 'Jorge Ramírez',
        'telefono': '555-456-7890',
        'email': 'info@frutasselectas.com',
        'direccion': 'Central de Abastos, Nave B-45',
      },
      {
        'nombre': 'Lácteos Premium del Norte',
        'contacto': 'Laura García',
        'telefono': '555-321-9876',
        'email': 'pedidos@lacteospremium.mx',
        'direccion': 'Parque Industrial Querétaro, Nave 12',
      },
    ];

    for (var prov in proveedores) {
      final docRef = await _firestore.collection('proveedor').add(prov);
      proveedorIds[prov['nombre'] as String] = docRef.id;
    }

    // ═══════════════════════════════════════════
    // 4. INGREDIENTES
    // ═══════════════════════════════════════════
    final Map<String, String> ingredienteIds = {};
    final ingredientes = [
      {
        'proveedor_key': 'Distribuidora La Central',
        'nombre': 'Harina de trigo',
        'stock_actual': 25.0,
        'stock_minimo': 5.0,
        'unidad_medida': 'kg',
        'costo_unitario': 18.50,
      },
      {
        'proveedor_key': 'Distribuidora La Central',
        'nombre': 'Azúcar refinada',
        'stock_actual': 15.0,
        'stock_minimo': 3.0,
        'unidad_medida': 'kg',
        'costo_unitario': 22.00,
      },
      {
        'proveedor_key': 'Distribuidora La Central',
        'nombre': 'Mantequilla sin sal',
        'stock_actual': 10.0,
        'stock_minimo': 2.0,
        'unidad_medida': 'kg',
        'costo_unitario': 85.00,
      },
      {
        'proveedor_key': 'Distribuidora La Central',
        'nombre': 'Huevo (pieza)',
        'stock_actual': 120.0,
        'stock_minimo': 30.0,
        'unidad_medida': 'piezas',
        'costo_unitario': 3.50,
      },
      {
        'proveedor_key': 'Chocolates Belga MX',
        'nombre': 'Chocolate semi-amargo belga',
        'stock_actual': 5.0,
        'stock_minimo': 1.0,
        'unidad_medida': 'kg',
        'costo_unitario': 280.00,
      },
      {
        'proveedor_key': 'Frutas Selectas del Valle',
        'nombre': 'Fresas frescas',
        'stock_actual': 8.0,
        'stock_minimo': 2.0,
        'unidad_medida': 'kg',
        'costo_unitario': 65.00,
      },
      {
        'proveedor_key': 'Frutas Selectas del Valle',
        'nombre': 'Limones',
        'stock_actual': 5.0,
        'stock_minimo': 1.0,
        'unidad_medida': 'kg',
        'costo_unitario': 35.00,
      },
      {
        'proveedor_key': 'Frutas Selectas del Valle',
        'nombre': 'Frambuesas',
        'stock_actual': 3.0,
        'stock_minimo': 1.0,
        'unidad_medida': 'kg',
        'costo_unitario': 180.00,
      },
      {
        'proveedor_key': 'Lácteos Premium del Norte',
        'nombre': 'Crema para batir',
        'stock_actual': 12.0,
        'stock_minimo': 3.0,
        'unidad_medida': 'l',
        'costo_unitario': 45.00,
      },
      {
        'proveedor_key': 'Lácteos Premium del Norte',
        'nombre': 'Queso crema',
        'stock_actual': 6.0,
        'stock_minimo': 2.0,
        'unidad_medida': 'kg',
        'costo_unitario': 72.00,
      },
      {
        'proveedor_key': 'Lácteos Premium del Norte',
        'nombre': 'Leche entera',
        'stock_actual': 20.0,
        'stock_minimo': 5.0,
        'unidad_medida': 'l',
        'costo_unitario': 25.00,
      },
      {
        'proveedor_key': 'Distribuidora La Central',
        'nombre': 'Vainilla natural',
        'stock_actual': 2.0,
        'stock_minimo': 0.5,
        'unidad_medida': 'l',
        'costo_unitario': 320.00,
      },
    ];

    for (var ing in ingredientes) {
      final provKey = ing['proveedor_key'] as String;
      final ingData = Map<String, dynamic>.from(ing)..remove('proveedor_key');
      ingData['proveedor_id'] = proveedorIds[provKey];
      final docRef = await _firestore.collection('ingrediente').add(ingData);
      ingredienteIds[ing['nombre'] as String] = docRef.id;
    }

    // ═══════════════════════════════════════════
    // 5. RECETAS + RECETA_INGREDIENTE (pivote)
    // ═══════════════════════════════════════════
    final recetas = [
      {
        'producto_key': 'Tarta de Limón',
        'nombre': 'Receta Tarta de Limón Clásica',
        'porciones': 8,
        'tiempo_prep_min': 90,
        'instrucciones': '1. Preparar la base de pasta quebrada con harina, mantequilla y azúcar.\n2. Hornear la base a 180°C por 15 min.\n3. Preparar la crema de limón con jugo de limón, azúcar, huevos y mantequilla.\n4. Rellenar la base y refrigerar 2h.\n5. Preparar merengue italiano y decorar.',
        'ingredientes': [
          {'key': 'Harina de trigo', 'cantidad': 0.250, 'unidad': 'kg'},
          {'key': 'Mantequilla sin sal', 'cantidad': 0.150, 'unidad': 'kg'},
          {'key': 'Azúcar refinada', 'cantidad': 0.200, 'unidad': 'kg'},
          {'key': 'Huevo (pieza)', 'cantidad': 4.0, 'unidad': 'piezas'},
          {'key': 'Limones', 'cantidad': 0.300, 'unidad': 'kg'},
        ],
      },
      {
        'producto_key': 'Tarta de Fresa',
        'nombre': 'Receta Tarta de Fresa Artesanal',
        'porciones': 8,
        'tiempo_prep_min': 75,
        'instrucciones': '1. Preparar base de mantequilla.\n2. Hornear a 175°C por 18 min.\n3. Preparar crema pastelera de vainilla.\n4. Rellenar y decorar con fresas frescas cortadas.\n5. Glasear con mermelada de chabacano.',
        'ingredientes': [
          {'key': 'Harina de trigo', 'cantidad': 0.250, 'unidad': 'kg'},
          {'key': 'Mantequilla sin sal', 'cantidad': 0.120, 'unidad': 'kg'},
          {'key': 'Azúcar refinada', 'cantidad': 0.150, 'unidad': 'kg'},
          {'key': 'Huevo (pieza)', 'cantidad': 3.0, 'unidad': 'piezas'},
          {'key': 'Fresas frescas', 'cantidad': 0.500, 'unidad': 'kg'},
          {'key': 'Leche entera', 'cantidad': 0.500, 'unidad': 'l'},
          {'key': 'Vainilla natural', 'cantidad': 0.010, 'unidad': 'l'},
        ],
      },
      {
        'producto_key': 'Pastel Red Velvet',
        'nombre': 'Receta Red Velvet Premium',
        'porciones': 12,
        'tiempo_prep_min': 120,
        'instrucciones': '1. Mezclar ingredientes secos: harina, cacao, sal.\n2. Batir mantequilla con azúcar, agregar huevos.\n3. Alternar ingredientes secos con buttermilk.\n4. Añadir colorante rojo y vinagre.\n5. Hornear 3 capas a 170°C por 25 min.\n6. Preparar frosting de queso crema.\n7. Ensamblar y decorar.',
        'ingredientes': [
          {'key': 'Harina de trigo', 'cantidad': 0.400, 'unidad': 'kg'},
          {'key': 'Azúcar refinada', 'cantidad': 0.350, 'unidad': 'kg'},
          {'key': 'Mantequilla sin sal', 'cantidad': 0.250, 'unidad': 'kg'},
          {'key': 'Huevo (pieza)', 'cantidad': 4.0, 'unidad': 'piezas'},
          {'key': 'Queso crema', 'cantidad': 0.500, 'unidad': 'kg'},
          {'key': 'Chocolate semi-amargo belga', 'cantidad': 0.050, 'unidad': 'kg'},
        ],
      },
      {
        'producto_key': 'Galleta Choco Chips',
        'nombre': 'Receta Galletas Choco Chips (docena)',
        'porciones': 12,
        'tiempo_prep_min': 30,
        'instrucciones': '1. Cremar mantequilla con azúcar.\n2. Agregar huevo y vainilla.\n3. Incorporar harina y polvo para hornear.\n4. Mezclar chispas de chocolate.\n5. Porcionar y hornear a 180°C por 12 min.',
        'ingredientes': [
          {'key': 'Harina de trigo', 'cantidad': 0.200, 'unidad': 'kg'},
          {'key': 'Mantequilla sin sal', 'cantidad': 0.100, 'unidad': 'kg'},
          {'key': 'Azúcar refinada', 'cantidad': 0.120, 'unidad': 'kg'},
          {'key': 'Huevo (pieza)', 'cantidad': 1.0, 'unidad': 'piezas'},
          {'key': 'Chocolate semi-amargo belga', 'cantidad': 0.150, 'unidad': 'kg'},
          {'key': 'Vainilla natural', 'cantidad': 0.005, 'unidad': 'l'},
        ],
      },
    ];

    for (var receta in recetas) {
      final productoKey = receta['producto_key'] as String;
      final productoId = productIds[productoKey];
      if (productoId == null) continue;

      final recetaData = {
        'producto_id': productoId,
        'nombre': receta['nombre'],
        'porciones': receta['porciones'],
        'tiempo_prep_min': receta['tiempo_prep_min'],
        'instrucciones': receta['instrucciones'],
      };
      final recetaRef = await _firestore.collection('receta').add(recetaData);

      // Crear receta_ingrediente (pivote)
      final ingredientesReceta = receta['ingredientes'] as List<Map<String, dynamic>>;
      for (var ri in ingredientesReceta) {
        final ingId = ingredienteIds[ri['key'] as String];
        if (ingId != null) {
          await _firestore.collection('receta_ingrediente').add({
            'receta_id': recetaRef.id,
            'ingrediente_id': ingId,
            'cantidad': ri['cantidad'],
            'unidad_medida': ri['unidad'],
          });
        }
      }
    }

    // ═══════════════════════════════════════════
    // 6. TIPOS DE EVENTO
    // ═══════════════════════════════════════════
    final Map<String, String> tipoEventoIds = {};
    final eventTypes = [
      {
        'nombre': 'XV Años',
        'descripcion': 'Haz que tus quince años sean mágicos con nuestras mesas de postres y pasteles monumentales.',
        'imagen_url': 'https://images.unsplash.com/photo-1549417229-aa67d3263c09?w=600',
      },
      {
        'nombre': 'Boda',
        'descripcion': 'Diseños florales, románticos y clásicos para el día más especial de tu vida.',
        'imagen_url': 'https://images.unsplash.com/photo-1515934751635-c81c6bc9a2d8?w=600',
      },
      {
        'nombre': 'Bautizo',
        'descripcion': 'Mesas de repostería con colores pastel y sabores familiares para bendecir este bello momento.',
        'imagen_url': 'https://images.unsplash.com/photo-1519741497674-611481863552?w=600',
      },
      {
        'nombre': 'Cumpleaños',
        'descripcion': '¡Festeja tu día especial con decoraciones coquette personalizadas y deliciosas!',
        'imagen_url': 'https://images.unsplash.com/photo-1530103862676-de8c9debad1d?w=600',
      },
      {
        'nombre': 'Baby Shower',
        'descripcion': 'Celebra la llegada de tu bebé con postres tiernos y decoraciones adorables.',
        'imagen_url': 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?w=600',
      },
    ];

    for (var et in eventTypes) {
      final docRef = await _firestore.collection('tipo_evento').add(et);
      tipoEventoIds[et['nombre'] as String] = docRef.id;
    }

    // ═══════════════════════════════════════════
    // 7. CLIENTES DEMO
    // ═══════════════════════════════════════════
    final Map<String, String> clienteIds = {};
    final clientes = [
      {
        'nombre': 'Ana Martínez',
        'telefono': '656-111-2233',
        'email': 'ana.martinez@email.com',
        'direccion': 'Calle Nogal 123, Col. Centro, Cd. Juárez',
        'fecha_registro': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 90))),
        'notas': 'Prefiere pasteles sin nuez.',
      },
      {
        'nombre': 'Roberto Sánchez',
        'telefono': '656-444-5566',
        'email': 'roberto.sanchez@email.com',
        'direccion': 'Av. Tecnológico 456, Col. Partido Romero',
        'fecha_registro': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 60))),
        'notas': null,
      },
      {
        'nombre': 'Lucía Hernández',
        'telefono': '656-777-8899',
        'email': 'lucia.hdz@email.com',
        'direccion': 'Blvd. Zaragoza 789, Col. Gómez Morín',
        'fecha_registro': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 45))),
        'notas': 'Alergia al cacahuate.',
      },
      {
        'nombre': 'Diego Flores',
        'telefono': '656-222-3344',
        'email': 'diego.flores@email.com',
        'direccion': 'Calle Durango 321, Col. Altavista',
        'fecha_registro': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 30))),
        'notas': null,
      },
      {
        'nombre': 'María del Carmen López',
        'telefono': '656-555-6677',
        'email': 'maricarmen@email.com',
        'direccion': 'Paseo Triunfo de la República 1500',
        'fecha_registro': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 120))),
        'notas': 'Cliente frecuente. Ordena para eventos empresariales.',
      },
    ];

    for (var cli in clientes) {
      final docRef = await _firestore.collection('cliente').add(cli);
      clienteIds[cli['nombre'] as String] = docRef.id;
    }

    // ═══════════════════════════════════════════
    // 8. PEDIDOS + PEDIDO_DETALLE + PAGOS
    // ═══════════════════════════════════════════
    final pedidos = [
      {
        'cliente_key': 'Ana Martínez',
        'fecha_pedido': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5))),
        'fecha_entrega': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 3))),
        'estado': 'entregado',
        'subtotal': 480.00,
        'costo_envio': 50.00,
        'total': 530.00,
        'notas': 'Entregar en la puerta.',
        'detalles': [
          {'producto_key': 'Pastel Coquette', 'cantidad': 1, 'precio_unitario': 450.00, 'personalizacion': 'Feliz Cumpleaños Ana ♥'},
          {'producto_key': 'Galleta Choco Chips', 'cantidad': 1, 'precio_unitario': 30.00},
        ],
        'pago': {'monto': 530.00, 'metodo_pago': 'transferencia', 'referencia': 'SPEI-20260528-001'},
      },
      {
        'cliente_key': 'Roberto Sánchez',
        'fecha_pedido': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 3))),
        'fecha_entrega': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 1))),
        'estado': 'entregado',
        'subtotal': 200.00,
        'costo_envio': 50.00,
        'total': 250.00,
        'notas': null,
        'detalles': [
          {'producto_key': 'Macaron de Frambuesa', 'cantidad': 3, 'precio_unitario': 40.00},
          {'producto_key': 'Macaron de Pistache', 'cantidad': 2, 'precio_unitario': 40.00},
        ],
        'pago': {'monto': 250.00, 'metodo_pago': 'efectivo', 'referencia': null},
      },
      {
        'cliente_key': 'Lucía Hernández',
        'fecha_pedido': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 1))),
        'fecha_entrega': null,
        'estado': 'produccion',
        'subtotal': 480.00,
        'costo_envio': 0.00,
        'total': 480.00,
        'notas': 'Recoger en tienda. Pastel SIN NUEZ.',
        'detalles': [
          {'producto_key': 'Pastel Red Velvet', 'cantidad': 1, 'precio_unitario': 350.00},
          {'producto_key': 'Tarta de Fresa', 'cantidad': 1, 'precio_unitario': 130.00},
        ],
        'pago': {'monto': 480.00, 'metodo_pago': 'tarjeta', 'referencia': 'VISA-****-1234'},
      },
      {
        'cliente_key': 'María del Carmen López',
        'fecha_pedido': Timestamp.fromDate(DateTime.now()),
        'fecha_entrega': null,
        'estado': 'nuevo',
        'subtotal': 1050.00,
        'costo_envio': 0.00,
        'total': 1050.00,
        'notas': 'Evento empresarial. 3 pasteles. Recoger en tienda.',
        'detalles': [
          {'producto_key': 'Pastel Coquette', 'cantidad': 1, 'precio_unitario': 450.00},
          {'producto_key': 'Pastel de Zanahoria', 'cantidad': 1, 'precio_unitario': 320.00},
          {'producto_key': 'Pastel Tres Leches', 'cantidad': 1, 'precio_unitario': 280.00},
        ],
        'pago': {'monto': 1050.00, 'metodo_pago': 'transferencia', 'referencia': 'SPEI-20260602-003'},
      },
      {
        'cliente_key': 'Diego Flores',
        'fecha_pedido': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 15))),
        'fecha_entrega': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 14))),
        'estado': 'cancelado',
        'subtotal': 120.00,
        'costo_envio': 50.00,
        'total': 170.00,
        'notas': 'Cancelado por el cliente.',
        'detalles': [
          {'producto_key': 'Tarta de Limón', 'cantidad': 1, 'precio_unitario': 120.00},
        ],
        'pago': null,
      },
    ];

    for (var pedido in pedidos) {
      final clienteKey = pedido['cliente_key'] as String;
      final clienteId = clienteIds[clienteKey];
      if (clienteId == null) continue;

      final pedidoData = {
        'cliente_id': clienteId,
        'fecha_pedido': pedido['fecha_pedido'],
        'fecha_entrega': pedido['fecha_entrega'],
        'estado': pedido['estado'],
        'subtotal': pedido['subtotal'],
        'costo_envio': pedido['costo_envio'],
        'total': pedido['total'],
        'notas': pedido['notas'],
        'evento_id': null,
      };
      final pedidoRef = await _firestore.collection('pedido').add(pedidoData);

      // Detalles
      final detalles = pedido['detalles'] as List<Map<String, dynamic>>;
      for (var det in detalles) {
        final prodId = productIds[det['producto_key'] as String];
        if (prodId != null) {
          await _firestore.collection('pedido_detalle').add({
            'pedido_id': pedidoRef.id,
            'producto_id': prodId,
            'cantidad': det['cantidad'],
            'precio_unitario': det['precio_unitario'],
            'personalizacion': det['personalizacion'],
          });
        }
      }

      // Pago
      final pagoData = pedido['pago'] as Map<String, dynamic>?;
      if (pagoData != null) {
        await _firestore.collection('pago').add({
          'pedido_id': pedidoRef.id,
          'monto': pagoData['monto'],
          'metodo_pago': pagoData['metodo_pago'],
          'fecha': pedido['fecha_pedido'],
          'referencia': pagoData['referencia'],
        });
      }
    }

    // ═══════════════════════════════════════════
    // 9. EVENTOS (reservaciones de ejemplo)
    // ═══════════════════════════════════════════
    final eventos = [
      {
        'cliente_key': 'Ana Martínez',
        'tipo_key': 'Cumpleaños',
        'fecha_evento': Timestamp.fromDate(DateTime.now().add(const Duration(days: 14))),
        'hora_evento': '16:00',
        'num_personas': 30,
        'direccion_entrega': 'Salón Los Arcos, Calle Reforma 800',
        'notas': 'Mesa de postres completa con pastel de 3 pisos.',
        'estado': 'confirmado',
      },
      {
        'cliente_key': 'María del Carmen López',
        'tipo_key': 'Boda',
        'fecha_evento': Timestamp.fromDate(DateTime.now().add(const Duration(days: 45))),
        'hora_evento': '18:00',
        'num_personas': 150,
        'direccion_entrega': 'Hacienda San José, Km 15 Carr. Juárez-Casas Grandes',
        'notas': 'Pastel de 5 pisos blanco y dorado. Mesa de macarons y cupcakes.',
        'estado': 'solicitado',
      },
      {
        'cliente_key': 'Lucía Hernández',
        'tipo_key': 'Baby Shower',
        'fecha_evento': Timestamp.fromDate(DateTime.now().add(const Duration(days: 21))),
        'hora_evento': '14:00',
        'num_personas': 25,
        'direccion_entrega': 'Domicilio particular — Blvd. Zaragoza 789',
        'notas': 'Tema: ositos. Colores: beige y rosa. SIN NUEZ.',
        'estado': 'confirmado',
      },
    ];

    for (var evento in eventos) {
      final clienteId = clienteIds[evento['cliente_key'] as String];
      final tipoId = tipoEventoIds[evento['tipo_key'] as String];
      if (clienteId == null || tipoId == null) continue;

      await _firestore.collection('evento').add({
        'cliente_id': clienteId,
        'tipo_evento_id': tipoId,
        'fecha_evento': evento['fecha_evento'],
        'hora_evento': evento['hora_evento'],
        'num_personas': evento['num_personas'],
        'direccion_entrega': evento['direccion_entrega'],
        'notas': evento['notas'],
        'estado': evento['estado'],
        'created_at': FieldValue.serverTimestamp(),
      });
    }

    // ═══════════════════════════════════════════
    // 10. OPINIONES
    // ═══════════════════════════════════════════
    final opinions = [
      {
        'cliente_id': clienteIds['Ana Martínez'] ?? 'anonimo_1',
        'calificacion': 5,
        'comentario': '¡El pastel Coquette es la obra de arte más deliciosa que he probado! Todo Fresh Tarts tiene un sabor de ensueño. Mi familia quedó encantada.',
        'likes': 18,
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 3))),
        'visible': true,
      },
      {
        'cliente_id': clienteIds['Roberto Sánchez'] ?? 'anonimo_2',
        'calificacion': 5,
        'comentario': 'Las galletas de choco chips con cacao belga son adictivas, crujientes y suaves. ¡No puedo dejar de pedirlas! Los macarons también son espectaculares.',
        'likes': 12,
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 1))),
        'visible': true,
      },
      {
        'cliente_id': clienteIds['Lucía Hernández'] ?? 'anonimo_3',
        'calificacion': 4,
        'comentario': 'Excelente tarta de limón, balance perfecto entre ácido y dulce. Las reservaciones para mi cumpleaños fueron un éxito. Muy buena atención.',
        'likes': 5,
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 7))),
        'visible': true,
      },
      {
        'cliente_id': clienteIds['Diego Flores'] ?? 'anonimo_4',
        'calificacion': 5,
        'comentario': 'Los macarons de frambuesa son increíbles. El sabor intenso y la textura crujiente por fuera es perfecta. Volveré por más.',
        'likes': 9,
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 10))),
        'visible': true,
      },
      {
        'cliente_id': clienteIds['María del Carmen López'] ?? 'anonimo_5',
        'calificacion': 4,
        'comentario': 'La tarta de fresa fue el hit de mi fiesta de oficina. Todos preguntaron de dónde era. ¡100% recomendado para eventos corporativos!',
        'likes': 7,
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 14))),
        'visible': true,
      },
      {
        'cliente_id': 'anonimo_6',
        'calificacion': 5,
        'comentario': 'Pedí el pastel tres leches para el cumpleaños de mi mamá y estuvo divino. La textura húmeda y el sabor casero son inigualables.',
        'likes': 14,
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 20))),
        'visible': true,
      },
      {
        'cliente_id': 'anonimo_7',
        'calificacion': 3,
        'comentario': 'Los cupcakes estaban ricos pero me hubiera gustado más variedad de sabores. El servicio fue amable y puntual.',
        'likes': 2,
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 25))),
        'visible': true,
      },
    ];

    for (var op in opinions) {
      await _firestore.collection('opinion').add(op);
    }

    // ═══════════════════════════════════════════
    // 11. PROMOCIONES
    // ═══════════════════════════════════════════
    final promotions = [
      {
        'titulo': 'Descuento de Temporada',
        'descripcion': '10% de descuento en la compra de cualquier pastel completo. Válido para pasteles de catálogo.',
        'descuento_pct': 10.00,
        'descuento_monto': 0.00,
        'fecha_inicio': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5))),
        'fecha_fin': Timestamp.fromDate(DateTime.now().add(const Duration(days: 30))),
        'imagen_url': 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?w=600',
        'activa': true,
      },
      {
        'titulo': 'Envío Gratis en Ciudad',
        'descripcion': 'Disfruta de envío gratis en pedidos superiores a \$500.00 pesos dentro de la zona urbana.',
        'descuento_pct': 0.00,
        'descuento_monto': 50.00,
        'fecha_inicio': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5))),
        'fecha_fin': Timestamp.fromDate(DateTime.now().add(const Duration(days: 60))),
        'imagen_url': 'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?w=600',
        'activa': true,
      },
      {
        'titulo': '2x1 en Macarons',
        'descripcion': 'Compra una caja de 6 macarons y llévate otra gratis. Válido solo en tienda.',
        'descuento_pct': 50.00,
        'descuento_monto': 0.00,
        'fecha_inicio': Timestamp.fromDate(DateTime.now()),
        'fecha_fin': Timestamp.fromDate(DateTime.now().add(const Duration(days: 15))),
        'imagen_url': 'https://images.unsplash.com/photo-1569864358642-9d1684040f43?w=600',
        'activa': true,
      },
      {
        'titulo': 'Paquete XV Años',
        'descripcion': 'Contrata tu mesa de postres para XV Años y recibe 15% de descuento en el pastel principal.',
        'descuento_pct': 15.00,
        'descuento_monto': 0.00,
        'fecha_inicio': Timestamp.fromDate(DateTime.now()),
        'fecha_fin': Timestamp.fromDate(DateTime.now().add(const Duration(days: 90))),
        'imagen_url': 'https://images.unsplash.com/photo-1549417229-aa67d3263c09?w=600',
        'activa': true,
      },
    ];

    for (var promo in promotions) {
      await _firestore.collection('promocion').add(promo);
    }

    // ═══════════════════════════════════════════
    // 12. GASTOS
    // ═══════════════════════════════════════════
    final gastos = [
      {
        'concepto': 'Renta del local - Junio 2026',
        'monto': 12000.00,
        'categoria': 'renta',
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 2))),
        'comprobante': null,
      },
      {
        'concepto': 'Luz y agua - Mayo 2026',
        'monto': 2800.00,
        'categoria': 'servicios',
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 10))),
        'comprobante': null,
      },
      {
        'concepto': 'Cajas de empaque personalizadas',
        'monto': 3500.00,
        'categoria': 'empaques',
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 7))),
        'comprobante': null,
      },
      {
        'concepto': 'Compra ingredientes - Distribuidora La Central',
        'monto': 4200.00,
        'categoria': 'ingredientes',
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 4))),
        'comprobante': null,
      },
      {
        'concepto': 'Mantenimiento horno industrial',
        'monto': 1800.00,
        'categoria': 'mantenimiento',
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 15))),
        'comprobante': null,
      },
      {
        'concepto': 'Nómina quincenal - Mayo 2a quincena',
        'monto': 18500.00,
        'categoria': 'nomina',
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 17))),
        'comprobante': null,
      },
    ];

    for (var gasto in gastos) {
      await _firestore.collection('gasto').add(gasto);
    }

    // ═══════════════════════════════════════════
    // 13. USUARIO ADMIN
    // ═══════════════════════════════════════════
    await _firestore.collection('usuario').doc('admin_seed').set({
      'nombre': 'Administrador Fresh Tarts',
      'email': 'admin@freshtarts.com',
      'rol': 'admin',
      'activo': true,
      'created_at': FieldValue.serverTimestamp(),
    });

    // Agregar un vendedor de ejemplo
    await _firestore.collection('usuario').doc('vendedor_seed').set({
      'nombre': 'Laura Vendedora',
      'email': 'laura@freshtarts.com',
      'rol': 'vendedor',
      'activo': true,
      'created_at': FieldValue.serverTimestamp(),
    });

    // Agregar un usuario de producción
    await _firestore.collection('usuario').doc('produccion_seed').set({
      'nombre': 'Pedro Producción',
      'email': 'pedro@freshtarts.com',
      'rol': 'produccion',
      'activo': true,
      'created_at': FieldValue.serverTimestamp(),
    });

    // ═══════════════════════════════════════════
    // 14. SUGERENCIAS (tabla extra del SCREENS.md)
    // ═══════════════════════════════════════════
    final sugerencias = [
      {
        'cliente_id': clienteIds['Ana Martínez'],
        'texto': '¡Me encantaría ver opciones veganas en el menú!',
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5))),
        'leida': false,
      },
      {
        'cliente_id': null,
        'texto': 'Sería genial poder pagar con PayPal o Mercado Pago.',
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 12))),
        'leida': true,
      },
    ];

    for (var sug in sugerencias) {
      await _firestore.collection('sugerencia').add(sug);
    }

    // ═══════════════════════════════════════════
    // 15. MOVIMIENTOS DE INVENTARIO (ejemplo)
    // ═══════════════════════════════════════════
    final movimientos = [
      {
        'ingrediente_id': ingredienteIds['Harina de trigo'],
        'usuario_id': 'admin_seed',
        'tipo': 'entrada',
        'cantidad': 25.0,
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 3))),
        'referencia': 'Compra a Distribuidora La Central — Factura #F-2026-145',
      },
      {
        'ingrediente_id': ingredienteIds['Chocolate semi-amargo belga'],
        'usuario_id': 'admin_seed',
        'tipo': 'entrada',
        'cantidad': 5.0,
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 3))),
        'referencia': 'Compra a Chocolates Belga MX — Factura #CB-891',
      },
      {
        'ingrediente_id': ingredienteIds['Harina de trigo'],
        'usuario_id': 'produccion_seed',
        'tipo': 'salida',
        'cantidad': 2.5,
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 1))),
        'referencia': 'Producción — Lote pasteles Red Velvet x3',
      },
      {
        'ingrediente_id': ingredienteIds['Fresas frescas'],
        'usuario_id': 'produccion_seed',
        'tipo': 'salida',
        'cantidad': 1.5,
        'fecha': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 1))),
        'referencia': 'Producción — Tartas de fresa x4',
      },
    ];

    for (var mov in movimientos) {
      if (mov['ingrediente_id'] != null) {
        await _firestore.collection('movimiento_inventario').add(mov);
      }
    }
  }
}
