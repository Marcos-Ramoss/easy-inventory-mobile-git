import '../../../core/network/dio_client.dart';
import '../models/auth_models.dart';

class AuthRepository {
  AuthRepository(this._dioClient);

  final DioClient _dioClient;

  Future<LoginResponse> login(LoginRequest request) async {
    try {
      final response = await _dioClient.instance.post<Map<String, dynamic>>(
        '/auth/login',
        data: request.toJson(),
      );
      return LoginResponse.fromJson(response.data ?? const {});
    } catch (error) {
      throw DioClient.mapError(error);
    }
  }
}
