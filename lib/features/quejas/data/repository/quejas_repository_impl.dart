import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/quejas/data/source/supabase_quejas_data_source.dart';
import 'package:smartcart/features/quejas/domain/entities/queja.dart';
import 'package:smartcart/features/quejas/domain/repository/quejas_repository.dart';

class QuejasRepositoryImpl implements QuejasRepository {
  final SupabaseQuejasDataSource _dataSource;

  QuejasRepositoryImpl({required SupabaseQuejasDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<void> crear({required String asunto, required String descripcion}) =>
      _dataSource.crear(asunto: asunto, descripcion: descripcion);

  @override
  Future<PagedResult<Queja>> misQuejas(PageRequest request) =>
      _dataSource.misQuejas(request);

  @override
  Future<PagedResult<Queja>> bandeja(PageRequest request) =>
      _dataSource.bandeja(request);

  @override
  Future<void> ponerEnRevision(String idQueja) =>
      _dataSource.ponerEnRevision(idQueja);

  @override
  Future<void> resolver(String idQueja, {required String respuesta}) =>
      _dataSource.resolver(idQueja, respuesta: respuesta);
}
