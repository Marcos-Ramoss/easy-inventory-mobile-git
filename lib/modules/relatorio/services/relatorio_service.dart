import '../models/relatorio_models.dart';
import '../repositories/relatorio_repository.dart';

class RelatorioService {
  RelatorioService(this._repository);

  final RelatorioRepository _repository;

  Future<ConfiguracaoPdf> obterConfiguracaoPdf(String clienteId) {
    return _repository.obterConfiguracaoPdf(clienteId);
  }

  Future<ConfiguracaoPdf> salvarConfiguracaoPdf(
    String clienteId,
    ConfiguracaoPdf config,
  ) {
    return _repository.salvarConfiguracaoPdf(clienteId, config);
  }
}
