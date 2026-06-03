import 'package:cloud_firestore/cloud_firestore.dart';

// ═══════════════════════════════════════════
// Module: Catálogo
// ═══════════════════════════════════════════

class Categoria {
  final String id;
  final String nombre;
  final String? descripcion;
  final String? imagenUrl;
  final bool activo;

  Categoria({required this.id, required this.nombre, this.descripcion, this.imagenUrl, this.activo = true});

  factory Categoria.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Categoria(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      descripcion: data['descripcion'],
      imagenUrl: data['imagen_url'],
      activo: data['activo'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'nombre': nombre,
    'descripcion': descripcion,
    'imagen_url': imagenUrl,
    'activo': activo,
  };
}

class Producto {
  final String id;
  final String categoriaId;
  final String nombre;
  final String? descripcion;
  final double precioVenta;
  final String? imagenUrl;
  final bool disponible;
  final bool activo;
  final DateTime? createdAt;

  Producto({required this.id, required this.categoriaId, required this.nombre, this.descripcion, required this.precioVenta, this.imagenUrl, this.disponible = true, this.activo = true, this.createdAt});

  factory Producto.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Producto(
      id: doc.id,
      categoriaId: data['categoria_id'] ?? '',
      nombre: data['nombre'] ?? '',
      descripcion: data['descripcion'],
      precioVenta: (data['precio_venta'] as num?)?.toDouble() ?? 0.0,
      imagenUrl: data['imagen_url'],
      disponible: data['disponible'] ?? true,
      activo: data['activo'] ?? true,
      createdAt: (data['created_at'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'categoria_id': categoriaId,
    'nombre': nombre,
    'descripcion': descripcion,
    'precio_venta': precioVenta,
    'imagen_url': imagenUrl,
    'disponible': disponible,
    'activo': activo,
    'created_at': createdAt ?? FieldValue.serverTimestamp(),
  };
}

class Receta {
  final String id;
  final String productoId;
  final String nombre;
  final int porciones;
  final int tiempoPrepMin;
  final String? instrucciones;

  Receta({required this.id, required this.productoId, required this.nombre, required this.porciones, required this.tiempoPrepMin, this.instrucciones});

  factory Receta.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Receta(
      id: doc.id,
      productoId: data['producto_id'] ?? '',
      nombre: data['nombre'] ?? '',
      porciones: data['porciones'] ?? 0,
      tiempoPrepMin: data['tiempo_prep_min'] ?? 0,
      instrucciones: data['instrucciones'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'producto_id': productoId,
    'nombre': nombre,
    'porciones': porciones,
    'tiempo_prep_min': tiempoPrepMin,
    'instrucciones': instrucciones,
  };
}

class RecetaIngrediente {
  final String recetaId;
  final String ingredienteId;
  final double cantidad;
  final String unidadMedida;

  RecetaIngrediente({required this.recetaId, required this.ingredienteId, required this.cantidad, required this.unidadMedida});

  factory RecetaIngrediente.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return RecetaIngrediente(
      recetaId: data['receta_id'] ?? '',
      ingredienteId: data['ingrediente_id'] ?? '',
      cantidad: (data['cantidad'] as num?)?.toDouble() ?? 0.0,
      unidadMedida: data['unidad_medida'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() => {
    'receta_id': recetaId,
    'ingrediente_id': ingredienteId,
    'cantidad': cantidad,
    'unidad_medida': unidadMedida,
  };
}

// ═══════════════════════════════════════════
// Module: Inventario
// ═══════════════════════════════════════════

class Proveedor {
  final String id;
  final String nombre;
  final String? contacto;
  final String? telefono;
  final String? email;
  final String? direccion;

  Proveedor({required this.id, required this.nombre, this.contacto, this.telefono, this.email, this.direccion});

  factory Proveedor.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Proveedor(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      contacto: data['contacto'],
      telefono: data['telefono'],
      email: data['email'],
      direccion: data['direccion'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'nombre': nombre,
    'contacto': contacto,
    'telefono': telefono,
    'email': email,
    'direccion': direccion,
  };
}

class Ingrediente {
  final String id;
  final String? proveedorId;
  final String nombre;
  final double stockActual;
  final double stockMinimo;
  final String unidadMedida;
  final double costoUnitario;

  Ingrediente({required this.id, this.proveedorId, required this.nombre, this.stockActual = 0, this.stockMinimo = 0, required this.unidadMedida, this.costoUnitario = 0});

  factory Ingrediente.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Ingrediente(
      id: doc.id,
      proveedorId: data['proveedor_id'],
      nombre: data['nombre'] ?? '',
      stockActual: (data['stock_actual'] as num?)?.toDouble() ?? 0,
      stockMinimo: (data['stock_minimo'] as num?)?.toDouble() ?? 0,
      unidadMedida: data['unidad_medida'] ?? '',
      costoUnitario: (data['costo_unitario'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'proveedor_id': proveedorId,
    'nombre': nombre,
    'stock_actual': stockActual,
    'stock_minimo': stockMinimo,
    'unidad_medida': unidadMedida,
    'costo_unitario': costoUnitario,
  };
}

class MovimientoInventario {
  final String id;
  final String ingredienteId;
  final String usuarioId;
  final String tipo; // 'entrada', 'salida', 'ajuste'
  final double cantidad;
  final DateTime fecha;
  final String? referencia;

  MovimientoInventario({required this.id, required this.ingredienteId, required this.usuarioId, required this.tipo, required this.cantidad, required this.fecha, this.referencia});

  factory MovimientoInventario.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return MovimientoInventario(
      id: doc.id,
      ingredienteId: data['ingrediente_id'] ?? '',
      usuarioId: data['usuario_id'] ?? '',
      tipo: data['tipo'] ?? 'entrada',
      cantidad: (data['cantidad'] as num?)?.toDouble() ?? 0,
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      referencia: data['referencia'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'ingrediente_id': ingredienteId,
    'usuario_id': usuarioId,
    'tipo': tipo,
    'cantidad': cantidad,
    'fecha': fecha,
    'referencia': referencia,
  };
}

// ═══════════════════════════════════════════
// Module: Clientes y Ventas
// ═══════════════════════════════════════════

class Cliente {
  final String id; // Firebase UID
  final String nombre;
  final String? telefono;
  final String email;
  final String? direccion;
  final DateTime? fechaRegistro;
  final String? notas;

  Cliente({required this.id, required this.nombre, this.telefono, required this.email, this.direccion, this.fechaRegistro, this.notas});

  factory Cliente.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Cliente(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      telefono: data['telefono'],
      email: data['email'] ?? '',
      direccion: data['direccion'],
      fechaRegistro: (data['fecha_registro'] as Timestamp?)?.toDate(),
      notas: data['notas'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'nombre': nombre,
    'telefono': telefono,
    'email': email,
    'direccion': direccion,
    'fecha_registro': fechaRegistro ?? FieldValue.serverTimestamp(),
    'notas': notas,
  };
}

class Pedido {
  final String id;
  final String clienteId;
  final String? usuarioId;
  final DateTime fechaPedido;
  final DateTime? fechaEntrega;
  final String estado; // 'nuevo', 'produccion', 'listo', 'entregado', 'cancelado'
  final double subtotal;
  final double costoEnvio;
  final double total;
  final String? notas;
  final String? eventoId;

  Pedido({required this.id, required this.clienteId, this.usuarioId, required this.fechaPedido, this.fechaEntrega, required this.estado, required this.subtotal, required this.costoEnvio, required this.total, this.notas, this.eventoId});

  factory Pedido.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Pedido(
      id: doc.id,
      clienteId: data['cliente_id'] ?? '',
      usuarioId: data['usuario_id'],
      fechaPedido: (data['fecha_pedido'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fechaEntrega: (data['fecha_entrega'] as Timestamp?)?.toDate(),
      estado: data['estado'] ?? 'nuevo',
      subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0,
      costoEnvio: (data['costo_envio'] as num?)?.toDouble() ?? 0,
      total: (data['total'] as num?)?.toDouble() ?? 0,
      notas: data['notas'],
      eventoId: data['evento_id'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'cliente_id': clienteId,
    'usuario_id': usuarioId,
    'fecha_pedido': fechaPedido,
    'fecha_entrega': fechaEntrega,
    'estado': estado,
    'subtotal': subtotal,
    'costo_envio': costoEnvio,
    'total': total,
    'notas': notas,
    'evento_id': eventoId,
  };
}

class PedidoDetalle {
  final String id;
  final String pedidoId;
  final String productoId;
  final int cantidad;
  final double precioUnitario;
  final String? personalizacion;

  PedidoDetalle({required this.id, required this.pedidoId, required this.productoId, required this.cantidad, required this.precioUnitario, this.personalizacion});

  factory PedidoDetalle.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return PedidoDetalle(
      id: doc.id,
      pedidoId: data['pedido_id'] ?? '',
      productoId: data['producto_id'] ?? '',
      cantidad: data['cantidad'] ?? 0,
      precioUnitario: (data['precio_unitario'] as num?)?.toDouble() ?? 0,
      personalizacion: data['personalizacion'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'pedido_id': pedidoId,
    'producto_id': productoId,
    'cantidad': cantidad,
    'precio_unitario': precioUnitario,
    'personalizacion': personalizacion,
  };
}

// ═══════════════════════════════════════════
// Module: Eventos y Reservaciones
// ═══════════════════════════════════════════

class TipoEvento {
  final String id;
  final String nombre;
  final String? descripcion;
  final String? imagenUrl;

  TipoEvento({required this.id, required this.nombre, this.descripcion, this.imagenUrl});

  factory TipoEvento.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return TipoEvento(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      descripcion: data['descripcion'],
      imagenUrl: data['imagen_url'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'nombre': nombre,
    'descripcion': descripcion,
    'imagen_url': imagenUrl,
  };
}

class Evento {
  final String id;
  final String clienteId;
  final String tipoEventoId;
  final DateTime fechaEvento;
  final String? horaEvento;
  final int numPersonas;
  final String direccionEntrega;
  final String? notas;
  final String estado; // 'solicitado', 'confirmado', 'cancelado'
  final DateTime? createdAt;

  Evento({required this.id, required this.clienteId, required this.tipoEventoId, required this.fechaEvento, this.horaEvento, required this.numPersonas, required this.direccionEntrega, this.notas, required this.estado, this.createdAt});

  factory Evento.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Evento(
      id: doc.id,
      clienteId: data['cliente_id'] ?? '',
      tipoEventoId: data['tipo_evento_id'] ?? '',
      fechaEvento: (data['fecha_evento'] as Timestamp?)?.toDate() ?? DateTime.now(),
      horaEvento: data['hora_evento'],
      numPersonas: data['num_personas'] ?? 0,
      direccionEntrega: data['direccion_entrega'] ?? '',
      notas: data['notas'],
      estado: data['estado'] ?? 'solicitado',
      createdAt: (data['created_at'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'cliente_id': clienteId,
    'tipo_evento_id': tipoEventoId,
    'fecha_evento': fechaEvento,
    'hora_evento': horaEvento,
    'num_personas': numPersonas,
    'direccion_entrega': direccionEntrega,
    'notas': notas,
    'estado': estado,
    'created_at': createdAt ?? FieldValue.serverTimestamp(),
  };
}

// ═══════════════════════════════════════════
// Module: Opiniones
// ═══════════════════════════════════════════

class Opinion {
  final String id;
  final String clienteId;
  final int calificacion;
  final String comentario;
  final int likes;
  final DateTime fecha;
  final bool visible;

  Opinion({required this.id, required this.clienteId, required this.calificacion, required this.comentario, required this.likes, required this.fecha, this.visible = true});

  factory Opinion.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Opinion(
      id: doc.id,
      clienteId: data['cliente_id'] ?? '',
      calificacion: data['calificacion'] ?? 0,
      comentario: data['comentario'] ?? '',
      likes: data['likes'] ?? 0,
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      visible: data['visible'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'cliente_id': clienteId,
    'calificacion': calificacion,
    'comentario': comentario,
    'likes': likes,
    'fecha': fecha,
    'visible': visible,
  };
}

// ═══════════════════════════════════════════
// Module: Finanzas
// ═══════════════════════════════════════════

class Pago {
  final String id;
  final String pedidoId;
  final double monto;
  final String metodoPago; // 'efectivo', 'transferencia', 'tarjeta'
  final DateTime fecha;
  final String? referencia;

  Pago({required this.id, required this.pedidoId, required this.monto, required this.metodoPago, required this.fecha, this.referencia});

  factory Pago.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Pago(
      id: doc.id,
      pedidoId: data['pedido_id'] ?? '',
      monto: (data['monto'] as num?)?.toDouble() ?? 0,
      metodoPago: data['metodo_pago'] ?? 'efectivo',
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      referencia: data['referencia'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'pedido_id': pedidoId,
    'monto': monto,
    'metodo_pago': metodoPago,
    'fecha': fecha,
    'referencia': referencia,
  };
}

class Gasto {
  final String id;
  final String concepto;
  final double monto;
  final String? categoria;
  final DateTime fecha;
  final String? comprobante;

  Gasto({required this.id, required this.concepto, required this.monto, this.categoria, required this.fecha, this.comprobante});

  factory Gasto.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Gasto(
      id: doc.id,
      concepto: data['concepto'] ?? '',
      monto: (data['monto'] as num?)?.toDouble() ?? 0,
      categoria: data['categoria'],
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      comprobante: data['comprobante'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'concepto': concepto,
    'monto': monto,
    'categoria': categoria,
    'fecha': fecha,
    'comprobante': comprobante,
  };
}

// ═══════════════════════════════════════════
// Module: Promociones
// ═══════════════════════════════════════════

class Promocion {
  final String id;
  final String titulo;
  final String? descripcion;
  final double descuentoPct;
  final double descuentoMonto;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;
  final String? imagenUrl;
  final bool activa;

  Promocion({required this.id, required this.titulo, this.descripcion, this.descuentoPct = 0, this.descuentoMonto = 0, this.fechaInicio, this.fechaFin, this.imagenUrl, this.activa = true});

  factory Promocion.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Promocion(
      id: doc.id,
      titulo: data['titulo'] ?? '',
      descripcion: data['descripcion'],
      descuentoPct: (data['descuento_pct'] as num?)?.toDouble() ?? 0,
      descuentoMonto: (data['descuento_monto'] as num?)?.toDouble() ?? 0,
      fechaInicio: (data['fecha_inicio'] as Timestamp?)?.toDate(),
      fechaFin: (data['fecha_fin'] as Timestamp?)?.toDate(),
      imagenUrl: data['imagen_url'],
      activa: data['activa'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'titulo': titulo,
    'descripcion': descripcion,
    'descuento_pct': descuentoPct,
    'descuento_monto': descuentoMonto,
    'fecha_inicio': fechaInicio,
    'fecha_fin': fechaFin,
    'imagen_url': imagenUrl,
    'activa': activa,
  };
}

// ═══════════════════════════════════════════
// Module: Administración
// ═══════════════════════════════════════════

class Usuario {
  final String id; // Firebase Auth UID
  final String nombre;
  final String email;
  final String rol; // 'admin', 'vendedor', 'produccion'
  final bool activo;
  final DateTime? createdAt;

  Usuario({required this.id, required this.nombre, required this.email, required this.rol, this.activo = true, this.createdAt});

  factory Usuario.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Usuario(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      email: data['email'] ?? '',
      rol: data['rol'] ?? 'vendedor',
      activo: data['activo'] ?? true,
      createdAt: (data['created_at'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'nombre': nombre,
    'email': email,
    'rol': rol,
    'activo': activo,
    'created_at': createdAt ?? FieldValue.serverTimestamp(),
  };
}
