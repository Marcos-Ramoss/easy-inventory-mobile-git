import '../../../core/network/dio_client.dart';
import '../models/relatorio_models.dart';

class RelatorioRepository {
  RelatorioRepository(this._dioClient);

  final DioClient _dioClient;

  Future<ConfiguracaoPdf> obterConfiguracaoPdf(String clienteId) async {
    try {
      final response = await _dioClient.instance.get<Map<String, dynamic>>(
        '/clientes/$clienteId/configuracao-pdf',
      );
      return ConfiguracaoPdf.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }

  Future<ConfiguracaoPdf> salvarConfiguracaoPdf(
    String clienteId,
    ConfiguracaoPdf config,
  ) async {
    try {
      final response = await _dioClient.instance.put<Map<String, dynamic>>(
        '/clientes/$clienteId/configuracao-pdf',
        data: config.toSalvarJson(),
      );
      return ConfiguracaoPdf.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }
}
