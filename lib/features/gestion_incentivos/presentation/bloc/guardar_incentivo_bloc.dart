import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/gestion_incentivos/domain/entities/incentivo_admin.dart';
import 'package:smartcart/features/gestion_incentivos/domain/usecases/guardar_incentivo_usecase.dart';

abstract class GuardarIncentivoEvent {}

class IncentivoGuardado extends GuardarIncentivoEvent {
  final BorradorIncentivo borrador;

  IncentivoGuardado(this.borrador);
}

enum GuardarIncentivoStatus { initial, loading, success, failure }

class GuardarIncentivoState {
  final GuardarIncentivoStatus status;
  final int exitos;
  final String? mensaje;

  const GuardarIncentivoState({
    this.status = GuardarIncentivoStatus.initial,
    this.exitos = 0,
    this.mensaje,
  });
}

class GuardarIncentivoBloc
    extends Bloc<GuardarIncentivoEvent, GuardarIncentivoState> {
  final GuardarIncentivoUseCase _guardar;

  GuardarIncentivoBloc({required GuardarIncentivoUseCase guardar})
      : _guardar = guardar,
        super(const GuardarIncentivoState()) {
    on<IncentivoGuardado>(_onGuardado);
  }

  Future<void> _onGuardado(
    IncentivoGuardado event,
    Emitter<GuardarIncentivoState> emit,
  ) async {
    if (state.status == GuardarIncentivoStatus.loading) return;
    emit(GuardarIncentivoState(
      status: GuardarIncentivoStatus.loading,
      exitos: state.exitos,
    ));
    try {
      await _guardar(event.borrador);
      emit(GuardarIncentivoState(
        status: GuardarIncentivoStatus.success,
        exitos: state.exitos + 1,
        mensaje: event.borrador.id == null
            ? 'Creaste el incentivo ${event.borrador.nombre}.'
            : 'Guardaste los cambios de ${event.borrador.nombre}.',
      ));
    } on AuthFailure catch (e) {
      emit(GuardarIncentivoState(
        status: GuardarIncentivoStatus.failure,
        exitos: state.exitos,
        mensaje: e.message,
      ));
    } catch (_) {
      emit(GuardarIncentivoState(
        status: GuardarIncentivoStatus.failure,
        exitos: state.exitos,
        mensaje: 'Ocurrió un error inesperado. Inténtalo de nuevo.',
      ));
    }
  }
}
