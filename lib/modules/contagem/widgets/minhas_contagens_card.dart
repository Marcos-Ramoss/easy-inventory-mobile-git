import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../models/contagem_models.dart';

class MinhasContagensCard extends StatelessWidget {
  const MinhasContagensCard({
    super.key,
    required this.carregando,
    required this.minhasContagens,
    required this.rodadaSelecionadaId,
    required this.progressoTexto,
    required this.aoTrocarRodada,
  });

  final bool carregando;
  final List<MinhaContagem> minhasContagens;
  final String? rodadaSelecionadaId;
  final String progressoTexto;
  final ValueChanged<String> aoTrocarRodada;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: carregando
            ? const SkeletonBox(height: 56)
            : minhasContagens.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 36,
                          color: AppTheme.textMuted,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Nenhuma contagem atribuída ao seu usuário no momento.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Minhas Contagens',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          _InfoBadge(texto: progressoTexto),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: rodadaSelecionadaId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          hintText: 'Selecione uma contagem',
                        ),
                        items: minhasContagens.map((c) {
                          return DropdownMenuItem<String>(
                            value: c.rodadaId,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${c.inventarioDescricao} · ${c.numeroContagem}ª Rodada',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _InfoBadge(
                                  texto: '${c.itensContados}/${c.totalItens}',
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (valor) {
                          if (valor != null) {
                            aoTrocarRodada(valor);
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      const Row(
                        children: [
                          Icon(
                            Icons.visibility_off_outlined,
                            size: 15,
                            color: AppTheme.textSecondary,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Modo cego ativo: saldos do sistema ocultos.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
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

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primarySoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppTheme.primary,
        ),
      ),
    );
  }
}
