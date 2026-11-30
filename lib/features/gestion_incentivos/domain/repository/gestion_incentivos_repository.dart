import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/gestion_incentivos/domain/entities/incentivo_admin.dart';

abstract class GestionIncentivosRepository {
  Future<PagedResult<IncentivoAdmin>> incentivos(PageRequest request);

  Future<void> guardar(BorradorIncentivo borrador);
}
