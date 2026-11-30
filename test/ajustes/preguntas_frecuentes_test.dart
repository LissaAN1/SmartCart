import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/ajustes/presentation/widgets/preguntas_frecuentes.dart';

// Las preguntas frecuentes solo mandan a opciones que el perfil tiene: el
// repartidor, el comercio y el administrador no tienen "Ajustes de cuenta" y
// el administrador no envía quejas, las responde.

const _cambiarDatos = '¿Cómo cambio mis datos o mi contraseña?';
const _reportar = '¿Cómo reporto un problema?';

List<String> _preguntas(RolTema tema) =>
    [for (final p in PreguntasFrecuentes.de(tema)) p.pregunta];

void main() {
  group('Preguntas frecuentes por perfil', () {
    test('el cliente y el colaborador ven cómo cambiar sus datos', () {
      expect(_preguntas(RolTema.cliente), contains(_cambiarDatos));
      expect(_preguntas(RolTema.colaborador), contains(_cambiarDatos));
    });

    test('el comercio, el repartidor y el administrador no, porque no tienen '
        'Ajustes de cuenta', () {
      expect(_preguntas(RolTema.comercio), isNot(contains(_cambiarDatos)));
      expect(_preguntas(RolTema.repartidor), isNot(contains(_cambiarDatos)));
      expect(_preguntas(RolTema.admin), isNot(contains(_cambiarDatos)));
    });

    test('todos menos el administrador ven cómo enviar una queja', () {
      for (final tema in [
        RolTema.cliente,
        RolTema.colaborador,
        RolTema.comercio,
        RolTema.repartidor,
      ]) {
        expect(_preguntas(tema), contains(_reportar), reason: tema.name);
      }
      expect(_preguntas(RolTema.admin), isNot(contains(_reportar)));
    });

    test('cada perfil tiene al menos una pregunta', () {
      for (final tema in RolTema.values) {
        expect(_preguntas(tema), isNotEmpty, reason: tema.name);
      }
    });
  });
}
