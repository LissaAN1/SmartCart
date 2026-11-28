import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/orders/domain/entities/orden_comercio.dart';
import 'package:smartcart/features/orders/domain/usecases/ordenes_comercio_usecases.dart';

abstract class ResumenOrdenesEvent {}

/// Consultar las cifras: al abrir el Home, al volver a él y al reintentar.
class ResumenOrdenesSolicitado extends ResumenOrdenesEvent {}

enum ResumenOrdenesStatus { initial, cargando, listo, fallido }

class ResumenOrdenesState {
  final ResumenOrdenesStatus status;

  /// Mientras se vuelve a consultar se conserva lo anterior.
  final ResumenOrdenesComercio? resumen;
  final String? errorMessage;

  const ResumenOrdenesState({
    this.status = ResumenOrdenesStatus.initial,
    this.resumen,
    this.errorMessage,
  });
}

/// HU-21: las ventas de hoy, los pedidos activos y las órdenes recientes del
/// Home del comercio.
class ResumenOrdenesBloc
    extends Bloc<ResumenOrdenesEvent, ResumenOrdenesState> {
  final GetResumenOrdenesUseCase _obtener;

  /// Número de la última consulta: solo vale la respuesta más reciente.
  int _consulta = 0;

  ResumenOrdenesBloc({required GetResumenOrdenesUseCase obtener})
      : _obtener = obtener,
        super(const ResumenOrdenesState()) {
    on<ResumenOrdenesSolicitado>(_onSolicitado);
  }

  Future<void> _onSolicitado(
    ResumenOrdenesSolicitado event,
    Emitter<ResumenOrdenesState> emit,
  ) async {
    final consulta = ++_consulta;
    emit(ResumenOrdenesState(
      status: ResumenOrdenesStatus.cargando,
      resumen: state.resumen,
    ));
    try {
      final resumen = await _obtener();
      if (consulta != _consulta) return;
      emit(ResumenOrdenesState(
          status: ResumenOrdenesStatus.listo, resumen: resumen));
    } catch (e) {
      if (consulta != _consulta) return;
      emit(ResumenOrdenesState(
        status: ResumenOrdenesStatus.fallido,
        errorMessage: e is AuthFailure
            ? e.message
            : 'No pudimos cargar tus órdenes. Inténtalo de nuevo.',
      ));
    }
  }
}
