import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class BarraFinalizacao extends StatelessWidget {
  const BarraFinalizacao({
    super.key,
    required this.progressoTexto,
    required this.rodadaEncerrada,
    required this.todosContados,
    required this.finalizando,
    required this.aoFinalizar,
  });

  final String progressoTexto;
  final bool rodadaEncerrada;
  final bool todosContados;
  final bool finalizando;
  final VoidCallback aoFinalizar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                progressoTexto,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              if (rodadaEncerrada)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.successSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Contagem finalizada',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.success,
                    ),
                  ),
                )
              else
                FilledButton.icon(
                  onPressed:
                      (finalizando || !todosContados) ? null : aoFinalizar,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.success,
                    minimumSize: const Size(170, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  icon: finalizando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline, size: 20),
                  label: const Text('Finalizar Contagem'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
