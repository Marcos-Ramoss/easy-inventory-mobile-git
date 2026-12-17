import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/contagem_models.dart';

class ListaItensCard extends StatelessWidget {
  const ListaItensCard({
    super.key,
    required this.itens,
    required this.itemSelecionadoId,
    required this.aoSelecionarItem,
  });

  final List<ItemContagemCega> itens;
  final String? itemSelecionadoId;
  final ValueChanged<ItemContagemCega> aoSelecionarItem;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Itens da minha lista',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (itens.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Nenhum item atribuído nesta rodada.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: itens.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = itens[index];
                  final selecionado = item.contagemId == itemSelecionadoId;
                  return _ItemListaTile(
                    item: item,
                    selecionado: selecionado,
                    onTap: () => aoSelecionarItem(item),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ItemListaTile extends StatelessWidget {
  const _ItemListaTile({
    required this.item,
    required this.selecionado,
    required this.onTap,
  });

  final ItemContagemCega item;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final contado = item.foiContado;
    final badgeBg = contado ? AppTheme.successSoft : AppTheme.warningSoft;
    final badgeFg = contado ? AppTheme.success : AppTheme.warning;
    final codigo = item.codigo.trim().isEmpty ? '—' : item.codigo;
    final endereco = item.endereco?.trim();
    final subtitulo = (endereco == null || endereco.isEmpty)
        ? codigo
        : '$codigo · $endereco';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selecionado ? AppTheme.primarySoft : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selecionado ? AppTheme.primary : AppTheme.border,
            width: selecionado ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                contado ? '${item.quantidade}' : '—',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: badgeFg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
