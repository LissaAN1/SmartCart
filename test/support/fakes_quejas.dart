import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/moderacion/domain/usecases/get_administrador_activo_usecase.dart';
import 'package:smartcart/features/quejas/domain/entities/queja.dart';
import 'package:smartcart/features/quejas/domain/repository/quejas_repository.dart';
import 'package:smartcart/features/quejas/domain/usecases/enviar_queja_usecase.dart';
import 'package:smartcart/features/quejas/domain/usecases/gestionar_queja_usecase.dart';
import 'package:smartcart/features/quejas/domain/usecases/get_mis_quejas_usecase.dart';
import 'package:smartcart/features/quejas/domain/usecases/get_quejas_admin_usecase.dart';
import 'package:smartcart/features/quejas/domain/usecases/get_sesion_activa_usecase.dart';
import 'package:smartcart/features/quejas/presentation/bloc/enviar_queja_bloc.dart';
import 'package:smartcart/features/quejas/presentation/bloc/gestionar_queja_bloc.dart';

import 'fakes.dart';

Queja quejaDePrueba(
  int n, {
  EstadoQueja estado = EstadoQueja.abierta,
  String? respuesta,
}) =>
    Queja(
      id: 'q$n',
      asunto: 'Asunto $n',
      descripcion: 'Descripción de la queja $n',
      estado: estado,
      respuesta: respuesta,
      autor: 'Autor $n',
      creadoEn: DateTime(2026, 11, 20, 10, n),
    );

class FakeQuejasRepository implements QuejasRepository {
  final lista = <Queja>[];
  final acciones = <String>[];
  Object? listaError;
  Object? accionError;

  @override
  Future<void> crear({
    required String asunto,
    required String descripcion,
  }) async {
    if (accionError != null) throw accionError!;
    acciones.add('crear $asunto: $descripcion');
    lista.insert(
      0,
      Queja(
        id: 'q${lista.length + 100}',
        asunto: asunto,
        descripcion: descripcion,
        estado: EstadoQueja.abierta,
        creadoEn: DateTime(2026, 11, 21),
      ),
    );
  }

  @override
  Future<PagedResult<Queja>> misQuejas(PageRequest request) => _pagina(request);

  @override
  Future<PagedResult<Queja>> bandeja(PageRequest request) => _pagina(request);

  @override
  Future<void> ponerEnRevision(String idQueja) async {
    if (accionError != null) throw accionError!;
    acciones.add('revision $idQueja');
    _cambiar(idQueja, EstadoQueja.enRevision, null);
  }

  @override
  Future<void> resolver(String idQueja, {required String respuesta}) async {
    if (accionError != null) throw accionError!;
    acciones.add('resolver $idQueja: $respuesta');
    _cambiar(idQueja, EstadoQueja.resuelta, respuesta);
  }

  Future<PagedResult<Queja>> _pagina(PageRequest request) async {
    if (listaError != null) throw listaError!;
    final filas = lista.skip(request.from).take(request.pageSize + 1).toList();
    return PagedResult.fromRows(filas, request);
  }

  void _cambiar(String id, EstadoQueja estado, String? respuesta) {
    final i = lista.indexWhere((q) => q.id == id);
    if (i == -1) return;
    final q = lista[i];
    lista[i] = Queja(
      id: q.id,
      asunto: q.asunto,
      descripcion: q.descripcion,
      estado: estado,
      respuesta: respuesta ?? q.respuesta,
      autor: q.autor,
      creadoEn: q.creadoEn,
    );
  }
}

class QuejasEnv extends TestEnv {
  final quejas = FakeQuejasRepository();

  GetSesionActivaUseCase get sesion => GetSesionActivaUseCase(auth: auth);
  GetAdministradorActivoUseCase get administradorActivo =>
      GetAdministradorActivoUseCase(auth: auth, profiles: profiles);
  EnviarQuejaUseCase get enviarQueja =>
      EnviarQuejaUseCase(sesion: sesion, quejas: quejas);
  GetMisQuejasUseCase get getMisQuejas =>
      GetMisQuejasUseCase(sesion: sesion, quejas: quejas);
  GetQuejasAdminUseCase get getQuejasAdmin => GetQuejasAdminUseCase(
      administrador: administradorActivo, quejas: quejas);
  GestionarQuejaUseCase get gestionarQueja => GestionarQuejaUseCase(
      administrador: administradorActivo, quejas: quejas);
  EnviarQuejaBloc enviarQuejaBloc() => EnviarQuejaBloc(enviar: enviarQueja);
  GestionarQuejaBloc gestionarQuejaBloc() =>
      GestionarQuejaBloc(gestionar: gestionarQueja);
}
