import '../models/dashboard_models.dart';
import '../repositories/dashboard_repository.dart';

class DashboardService {
  DashboardService(this._repository);

  final DashboardRepository _repository;

  Future<DashboardResumo> obterResumo(String clienteId) {
    return _repository.obterResumo(clienteId);
  }
}
