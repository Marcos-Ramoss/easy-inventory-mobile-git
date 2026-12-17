import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class LeituraCodigoCard extends StatelessWidget {
  const LeituraCodigoCard({
    super.key,
    required this.codigoController,
    required this.aoAbrirCamera,
    required this.aoBuscarCodigo,
  });

  final TextEditingController codigoController;
  final VoidCallback aoAbrirCamera;
  final VoidCallback aoBuscarCodigo;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: aoAbrirCamera,
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Escanear pela câmera'),
            ),
            const SizedBox(height: 14),
            const Text(
              'Código de barras ou leitor BT/USB',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: codigoController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => aoBuscarCodigo(),
                    decoration: const InputDecoration(
                      hintText: 'Bipe ou digite o código',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: aoBuscarCodigo,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(104, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    icon: const Icon(Icons.search, size: 18),
                    label: const Text('Buscar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
