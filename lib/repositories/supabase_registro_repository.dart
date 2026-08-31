import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/registro.dart';
import 'registro_repository.dart';

class SupabaseRegistroRepository implements RegistroRepository {
  SupabaseRegistroRepository(this.client);

  final SupabaseClient client;

  String get _userId {
    final user = client.auth.currentUser;
    if (user == null) {
      throw StateError('No existe una sesion autenticada.');
    }
    return user.id;
  }

  @override
  Future<List<Registro>> fetchAll() async {
    final rows = await client
        .from('registros_demo')
        .select()
        .order('created_at', ascending: false);

    return rows.map(Registro.fromMap).toList();
  }

  @override
  Future<void> create(Registro registro) async {
    final map = registro.toInsertMap(_userId);
    try {
      await client.from('registros_demo').insert(map);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST204' || e.message.contains('column')) {
        // Fallback intentando solo con columnas base si no se ha corrido la migración SQL aún
        final baseMap = <String, dynamic>{
          'user_id': _userId,
          'titulo': registro.titulo.trim(),
          'descripcion': registro.descripcion.trim(),
          'estado': registro.estado,
        };
        await client.from('registros_demo').insert(baseMap);
      } else {
        rethrow;
      }
    }
  }

  @override
  Future<void> update(Registro registro) async {
    final id = registro.id;
    if (id == null) {
      throw ArgumentError('El registro no tiene id.');
    }

    final map = registro.toUpdateMap();
    try {
      await client.from('registros_demo').update(map).eq('id', id);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST204' || e.message.contains('column')) {
        final baseMap = <String, dynamic>{
          'titulo': registro.titulo.trim(),
          'descripcion': registro.descripcion.trim(),
          'estado': registro.estado,
        };
        await client.from('registros_demo').update(baseMap).eq('id', id);
      } else {
        rethrow;
      }
    }
  }

  @override
  Future<void> delete(String id) async {
    await client.from('registros_demo').delete().eq('id', id);
  }
}
