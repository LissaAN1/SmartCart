import 'package:smartcart/core/ui/roles/roles_ui.dart';

class PreguntaFrecuente {
  final String pregunta;
  final String respuesta;

  const PreguntaFrecuente(this.pregunta, this.respuesta);
}

abstract final class PreguntasFrecuentes {
  // "Ajustes de cuenta" solo existe para el cliente y el colaborador.
  static const _cambiarDatos = PreguntaFrecuente(
    '¿Cómo cambio mis datos o mi contraseña?',
    'En Perfil → Ajustes de cuenta puedes editar tu nombre, tu teléfono y tu contraseña.',
  );

  // Todos envían quejas desde su Perfil, menos el administrador, que las responde.
  static const _reportarProblema = PreguntaFrecuente(
    '¿Cómo reporto un problema?',
    'En Perfil → Quejas y reclamos envías tu caso. El administrador lo revisa y te responde con un aviso.',
  );

  static const _cliente = [
    PreguntaFrecuente(
      '¿De dónde salen los precios?',
      'De los comercios registrados y de la comunidad de colaboradores. Cada precio muestra su fuente, su fecha y su nivel de confianza.',
    ),
    PreguntaFrecuente(
      '¿Cómo comparo mi carrito?',
      'Agrega productos al carrito y toca Comparar carrito. Elige si prefieres ahorro, calidad/precio o comodidad.',
    ),
    PreguntaFrecuente(
      '¿Cómo se paga una compra?',
      'La app no procesa pagos: pagas en el establecimiento al recoger o, si pides entrega, al recibir (con el domicilio incluido).',
    ),
    PreguntaFrecuente(
      '¿Para qué sirve el código de mi orden?',
      'Con entrega, el repartidor te pide un código de 4 dígitos para confirmar que recibiste. Con recogida, el código SC es el de tu orden.',
    ),
  ];

  static const _colaborador = [
    PreguntaFrecuente(
      '¿Cómo gano puntos?',
      'Reportando precios con foto desde el local. Ganas puntos cuando el reporte se valida: 10 de base, 10 más si el producto no tenía precio y 5 más si el precio era viejo.',
    ),
    PreguntaFrecuente(
      '¿Por qué rechazaron mi reporte?',
      'Puede ser por ubicación (debes estar a menos de 150 m del local), por la foto o porque el comercio corrigió el precio. El motivo aparece en el reporte.',
    ),
    PreguntaFrecuente(
      '¿Para qué sirve la reputación?',
      'Sube cuando tus reportes se validan y baja cuando son falsos o los rechaza el administrador.',
    ),
    PreguntaFrecuente(
      '¿Cómo canjeo mis puntos?',
      'En el Home toca Canjear y elige un incentivo. El nivel no baja al canjear.',
    ),
  ];

  static const _comercio = [
    PreguntaFrecuente(
      '¿Cómo cambio mi horario o mi dirección?',
      'En Perfil → Ajustes del negocio. El estado de aprobación no cambia.',
    ),
    PreguntaFrecuente(
      '¿Cómo cargo mi catálogo?',
      'En Catálogo puedes crear productos uno por uno o cargar un archivo CSV. Después pones el precio de cada uno.',
    ),
    PreguntaFrecuente(
      '¿Qué hago con los reportes de la comunidad?',
      'En Comunidad confirmas el precio reportado o lo corriges con el precio correcto.',
    ),
    PreguntaFrecuente(
      '¿Cómo avanzo una orden?',
      'Acepta la orden, márcala en preparación y luego lista para recoger. No se pueden saltar estados.',
    ),
  ];

  static const _repartidor = [
    PreguntaFrecuente(
      '¿Cómo recibo pedidos?',
      'Activa tu disponibilidad en el panel. Solo ves solicitudes cuando estás disponible y mientras no tengas una entrega en curso.',
    ),
    PreguntaFrecuente(
      '¿Cuánto gano por entrega?',
      'El domicilio: \$3.000 más \$800 por kilómetro. Lo paga el cliente al recibir.',
    ),
    PreguntaFrecuente(
      '¿Cómo confirmo la entrega?',
      'Pídele al cliente el código de 4 dígitos que ve en su orden y escríbelo en Confirmar entrega.',
    ),
  ];

  static const _admin = [
    PreguntaFrecuente(
      '¿Cómo apruebo un comercio o un repartidor?',
      'En Aprobar abres la solicitud y la apruebas, o la rechazas con un motivo que el solicitante recibe.',
    ),
    PreguntaFrecuente(
      '¿Qué hace cada acción de la moderación?',
      'Validar publica el precio; rechazar resta 5 de reputación; sancionar resta 10. Los reportes de clientes solo se marcan como revisados.',
    ),
    PreguntaFrecuente(
      '¿Cómo respondo una queja?',
      'En Quejas puedes ponerla en revisión o responderla. Al responder, el usuario recibe un aviso con tu respuesta.',
    ),
    PreguntaFrecuente(
      '¿Cómo cambio los incentivos?',
      'En Incentivos creas, editas o desactivas los incentivos que los colaboradores canjean por puntos.',
    ),
  ];

  static List<PreguntaFrecuente> de(RolTema tema) => [
        ...switch (tema) {
          RolTema.cliente => _cliente,
          RolTema.colaborador => _colaborador,
          RolTema.comercio => _comercio,
          RolTema.repartidor => _repartidor,
          RolTema.admin => _admin,
        },
        if (tema == RolTema.cliente || tema == RolTema.colaborador)
          _cambiarDatos,
        if (tema != RolTema.admin) _reportarProblema,
      ];
}
