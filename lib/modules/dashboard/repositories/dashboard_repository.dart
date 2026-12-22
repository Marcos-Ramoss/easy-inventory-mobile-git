import '../../../core/network/dio_client.dart';
import '../models/dashboard_models.dart';

class DashboardRepository {
  DashboardRepository(this._dioClient);

  final DioClient _dioClient;

  Future<DashboardResumo> obterResumo(String clienteId) async {
    try {
      final response = await _dioClient.instance.get<Map<String, dynamic>>(
        '/dashboard',
        queryParameters: {'clienteId': clienteId},
      );
      return DashboardResumo.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }
}
