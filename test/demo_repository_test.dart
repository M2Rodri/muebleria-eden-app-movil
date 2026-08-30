import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto_final_360/models/registro.dart';
import 'package:proyecto_final_360/repositories/demo_registro_repository.dart';

void main() {
  test('CRUD demo funciona', () async {
    final repository = DemoRegistroRepository();
    final before = await repository.fetchAll();

    await repository.create(
      const Registro(
        titulo: 'Prueba',
        descripcion: 'Creado desde test',
        estado: 'pendiente',
      ),
    );

    final afterCreate = await repository.fetchAll();
    expect(afterCreate.length, before.length + 1);

    final created = afterCreate.first;
    await repository.update(
      created.copyWith(titulo: 'Modificado'),
    );

    final afterUpdate = await repository.fetchAll();
    expect(afterUpdate.first.titulo, 'Modificado');

    await repository.delete(afterUpdate.first.id!);
    final afterDelete = await repository.fetchAll();
    expect(afterDelete.length, before.length);
  });
}
