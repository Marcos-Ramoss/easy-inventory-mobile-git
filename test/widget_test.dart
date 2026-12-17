import 'package:easy_inventory_mobile/core/network/dio_client.dart';
import 'package:easy_inventory_mobile/core/storage/secure_storage_service.dart';
import 'package:easy_inventory_mobile/core/theme/app_theme.dart';
import 'package:easy_inventory_mobile/modules/auth/controllers/auth_controller.dart';
import 'package:easy_inventory_mobile/modules/auth/repositories/auth_repository.dart';
import 'package:easy_inventory_mobile/modules/auth/screens/login_screen.dart';
import 'package:easy_inventory_mobile/modules/auth/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('LoginScreen renderiza campos de email, senha e botao Entrar', (
    tester,
  ) async {
    final storage = SecureStorageService();
    final dio = DioClient(storageService: storage);
    final authController = AuthController(
      AuthService(
        repository: AuthRepository(dio),
        storage: storage,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: LoginScreen(authController: authController),
      ),
    );

    expect(find.text('Easy Inventory'), findsOneWidget);
    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });
}
