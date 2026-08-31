/// Modelo unificado de productos de Mueblería Edén
class ProductoEden {
  const ProductoEden({
    required this.id,
    required this.nombre,
    required this.sku,
    required this.precio,
    required this.descripcion,
    required this.categoria,
    required this.imagenUrl,
    this.stock = 5,
    this.stockMinimo = 2,
  });

  final int id;
  final String nombre;
  final String sku;
  final double precio;
  final String descripcion;
  final String categoria;
  final String imagenUrl;
  final int stock;
  final int stockMinimo;

  bool get esBajoStock => stock <= stockMinimo;
  bool get esAgotado => stock == 0;

  /// Catálogo oficial de los 12 productos de Mueblería Edén (Santa Cruz, Bolivia)
  static const List<ProductoEden> catalogo = <ProductoEden>[
    // ── Camas ─────────────────────────────────────────────
    ProductoEden(
      id: 1,
      nombre: 'Cama Box Spring King',
      sku: 'CAM-BS-KING-01',
      precio: 3500.0,
      descripcion: '2.00 × 1.90 m · Madera maciza · Base tapizada y cabecero',
      categoria: 'Camas',
      imagenUrl: 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=500&auto=format&fit=crop&q=80',
      stock: 1,
      stockMinimo: 2,
    ),
    ProductoEden(
      id: 2,
      nombre: 'Cama Box 2 Plazas',
      sku: 'CAM-BX-2P-02',
      precio: 2200.0,
      descripcion: '1.90 × 1.40 m · Madera tornillo · Estructura reforzada',
      categoria: 'Camas',
      imagenUrl: 'https://images.unsplash.com/photo-1540518614846-7ede433c4570?w=500&auto=format&fit=crop&q=80',
      stock: 3,
      stockMinimo: 2,
    ),
    ProductoEden(
      id: 3,
      nombre: 'Cama Box 1.5 Plazas',
      sku: 'CAM-BX-15P-03',
      precio: 1600.0,
      descripcion: '1.90 × 1.05 m · Madera seleccionada · Ideal individual',
      categoria: 'Camas',
      imagenUrl: 'https://images.unsplash.com/photo-1616046229478-9901c5536a45?w=500&auto=format&fit=crop&q=80',
      stock: 4,
      stockMinimo: 2,
    ),
    ProductoEden(
      id: 4,
      nombre: 'Cama Box Semidoble',
      sku: 'CAM-BX-SD-04',
      precio: 1350.0,
      descripcion: '1.90 × 1.20 m · Base con cajones organizadores',
      categoria: 'Camas',
      imagenUrl: 'https://images.unsplash.com/photo-1598928506311-c55ded91a20c?w=500&auto=format&fit=crop&q=80',
      stock: 0,
      stockMinimo: 2,
    ),

    // ── Colchones ─────────────────────────────────────────
    ProductoEden(
      id: 5,
      nombre: 'Colchón Ortopédico King',
      sku: 'COL-ORT-KG-01',
      precio: 2800.0,
      descripcion: '2.00 × 1.90 m · Resortes Pocket ensacados · 30 cm espesor',
      categoria: 'Colchones',
      imagenUrl: 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=500&auto=format&fit=crop&q=80',
      stock: 2,
      stockMinimo: 3,
    ),
    ProductoEden(
      id: 6,
      nombre: 'Colchón Ortopédico 2 Plazas',
      sku: 'COL-ORT-2P-02',
      precio: 1850.0,
      descripcion: '1.90 × 1.40 m · Resortes y espuma HR · Anti-ácaros',
      categoria: 'Colchones',
      imagenUrl: 'https://images.unsplash.com/photo-1582582621959-48d27397dc69?w=500&auto=format&fit=crop&q=80',
      stock: 4,
      stockMinimo: 3,
    ),
    ProductoEden(
      id: 7,
      nombre: 'Colchón Semidoble Espuma HR',
      sku: 'COL-HR-SD-03',
      precio: 950.0,
      descripcion: '1.90 × 1.20 m · Espuma alta densidad · Firmeza garantizada',
      categoria: 'Colchones',
      imagenUrl: 'https://images.unsplash.com/photo-1629949009765-40f75053f3e5?w=500&auto=format&fit=crop&q=80',
      stock: 5,
      stockMinimo: 3,
    ),
    ProductoEden(
      id: 8,
      nombre: 'Colchón Memory Foam 2 Plazas',
      sku: 'COL-MEM-2P-04',
      precio: 2400.0,
      descripcion: '1.90 × 1.40 m · Viscoelástico · Adaptación ergonómica',
      categoria: 'Colchones',
      imagenUrl: 'https://images.unsplash.com/photo-1631049552057-403cdb8f0658?w=500&auto=format&fit=crop&q=80',
      stock: 1,
      stockMinimo: 2,
    ),

    // ── Accesorios ────────────────────────────────────────
    ProductoEden(
      id: 9,
      nombre: 'Almohada Memory Foam',
      sku: 'ACC-ALM-MEM-01',
      precio: 180.0,
      descripcion: 'Cervical ergonómica · Funda lavable de bambú transpirable',
      categoria: 'Accesorios',
      imagenUrl: 'https://images.unsplash.com/photo-1584100936595-c0654b55a2e2?w=500&auto=format&fit=crop&q=80',
      stock: 2,
      stockMinimo: 5,
    ),
    ProductoEden(
      id: 10,
      nombre: 'Protector de Colchón Impermeable',
      sku: 'ACC-PROT-IMP-02',
      precio: 120.0,
      descripcion: '2 Plazas · 100% impermeable y transpirable · Hipoalergénico',
      categoria: 'Accesorios',
      imagenUrl: 'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?w=500&auto=format&fit=crop&q=80',
      stock: 0,
      stockMinimo: 4,
    ),
    ProductoEden(
      id: 11,
      nombre: 'Juego de Sábanas 300 Hilos',
      sku: 'ACC-SAB-300H-03',
      precio: 220.0,
      descripcion: '100% Algodón egipcio · Suave al tacto · Ajuste profundo',
      categoria: 'Accesorios',
      imagenUrl: 'https://images.unsplash.com/photo-1616627547584-bf28cee262db?w=500&auto=format&fit=crop&q=80',
      stock: 6,
      stockMinimo: 3,
    ),
    ProductoEden(
      id: 12,
      nombre: 'Frazada Sherpa Térmica King',
      sku: 'ACC-FRA-SHP-04',
      precio: 250.0,
      descripcion: 'Extra suave y abrigadora · Reversible · Lavable a máquina',
      categoria: 'Accesorios',
      imagenUrl: 'https://images.unsplash.com/photo-1580301762395-21ce84d00bc6?w=500&auto=format&fit=crop&q=80',
      stock: 3,
      stockMinimo: 2,
    ),
  ];
}
