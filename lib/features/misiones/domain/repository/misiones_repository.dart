import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/misiones/domain/entities/mision.dart';

abstract class MisionesRepository {
  Future<PagedResult<Mision>> misiones(PageRequest request);
}
