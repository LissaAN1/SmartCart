import 'package:smartcart/features/ajustes/domain/entities/datos_negocio.dart';
import 'package:smartcart/features/ajustes/domain/repository/ajustes_repository.dart';
import 'package:smartcart/features/ajustes/domain/usecases/actualizar_negocio_usecase.dart';
import 'package:smartcart/features/ajustes/domain/usecases/actualizar_perfil_usecase.dart';
import 'package:smartcart/features/ajustes/domain/usecases/avisos_usecases.dart';
import 'package:smartcart/features/ajustes/domain/usecases/cambiar_contrasena_usecase.dart';
import 'package:smartcart/features/ajustes/presentation/bloc/ajustes_cuenta_bloc.dart';
import 'package:smartcart/features/ajustes/presentation/bloc/ajustes_negocio_bloc.dart';
import 'package:smartcart/features/ajustes/presentation/bloc/avisos_bloc.dart';
import 'package:smartcart/features/quejas/domain/usecases/get_sesion_activa_usecase.dart';

import 'fakes.dart';

class FakeAjustesRepository implements AjustesRepository {
  String? nombre;
  String? telefono;
  String? contrasena;
  DatosNegocio? negocio;
  bool avisos = true;
  Object? error;

  @override
  Future<void> actualizarPerfil({
    required String nombre,
    required String? telefono,
  }) async {
    if (error != null) throw error!;
    this.nombre = nombre;
    this.telefono = telefono;
  }

  @override
  Future<void> cambiarContrasena(String nueva) async {
    if (error != null) throw error!;
    contrasena = nueva;
  }

  @override
  Future<void> actualizarNegocio(DatosNegocio datos) async {
    if (error != null) throw error!;
    negocio = datos;
  }

  @override
  Future<bool> avisosActivos() async {
    if (error != null) throw error!;
    return avisos;
  }

  @override
  Future<void> guardarAvisos(bool activos) async {
    if (error != null) throw error!;
    avisos = activos;
  }
}

class AjustesEnv extends TestEnv {
  final ajustes = FakeAjustesRepository();

  GetSesionActivaUseCase get sesion => GetSesionActivaUseCase(auth: auth);

  ActualizarPerfilUseCase get actualizarPerfil =>
      ActualizarPerfilUseCase(sesion: sesion, ajustes: ajustes);
  CambiarContrasenaUseCase get cambiarContrasena =>
      CambiarContrasenaUseCase(sesion: sesion, ajustes: ajustes);
  ActualizarNegocioUseCase get actualizarNegocio =>
      ActualizarNegocioUseCase(sesion: sesion, ajustes: ajustes);
  GetAvisosActivosUseCase get getAvisos =>
      GetAvisosActivosUseCase(sesion: sesion, ajustes: ajustes);
  GuardarAvisosUseCase get guardarAvisos =>
      GuardarAvisosUseCase(sesion: sesion, ajustes: ajustes);

  AjustesCuentaBloc cuentaBloc() => AjustesCuentaBloc(
        actualizarPerfil: actualizarPerfil,
        cambiarContrasena: cambiarContrasena,
      );
  AjustesNegocioBloc negocioBloc() =>
      AjustesNegocioBloc(actualizar: actualizarNegocio);
  AvisosBloc avisosBloc() =>
      AvisosBloc(consultar: getAvisos, guardar: guardarAvisos);
}
