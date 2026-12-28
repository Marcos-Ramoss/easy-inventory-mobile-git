import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/contagem_models.dart';

class ListaItensCard extends StatelessWidget {
  const ListaItensCard({
    super.key,
    required this.meusItens,
    required this.itensDisponiveis,
    required this.itemSelecionadoId,
    required this.pegandoItemId,
    required this.rodadaEncerrada,
    required this.aoSelecionarItem,
    required this.aoPegarItem,
  });

  final List<ItemContagemCega> meusItens;
  final List<ItemContagemCega> itensDisponiveis;
  final String? itemSelecionadoId;
  final String? pegandoItemId;
  final bool rodadaEncerrada;
  final ValueChanged<ItemContagemCega> aoSelecionarItem;
  final ValueChanged<ItemContagemCega> aoPegarItem;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Itens da minha lista (${meusItens.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (meusItens.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Nenhum item assumido ainda. Toque em "Pegar item" abaixo para começar.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: meusItens.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = meusItens[index];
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
        ),
        if (!rodadaEncerrada && itensDisponiveis.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Itens disponíveis para pegar (${itensDisponiveis.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: itensDisponiveis.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = itensDisponiveis[index];
                      return _ItemDisponivelTile(
                        item: item,
                        pegando: pegandoItemId == item.contagemId,
                        bloqueado: pegandoItemId != null,
                        onPegar: () => aoPegarItem(item),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ItemDisponivelTile extends StatelessWidget {
  const _ItemDisponivelTile({
    required this.item,
    required this.pegando,
    required this.bloqueado,
    required this.onPegar,
  });

  final ItemContagemCega item;
  final bool pegando;
  final bool bloqueado;
  final VoidCallback onPegar;

  @override
  Widget build(BuildContext context) {
    final codigo = item.codigo.trim().isEmpty ? '—' : item.codigo;
    final endereco = item.endereco?.trim();
    final subtitulo = (endereco == null || endereco.isEmpty)
        ? codigo
        : '$codigo · $endereco';

    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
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
          SizedBox(
            height: 44,
            child: FilledButton.icon(
              onPressed: bloqueado ? null : onPegar,
              icon: pegando
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.add, size: 18),
              label: const Text('Pegar item'),
            ),
          ),
        ],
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
