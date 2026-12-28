import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../models/contagem_models.dart';

class ItemAtivoCard extends StatelessWidget {
  const ItemAtivoCard({
    super.key,
    required this.item,
    required this.quantidadeController,
    required this.quantidadeFocusNode,
    required this.salvando,
    required this.pegando,
    required this.aoDefinir,
    required this.aoPegar,
  });

  final ItemContagemCega item;
  final TextEditingController quantidadeController;
  final FocusNode quantidadeFocusNode;
  final bool salvando;
  final bool pegando;
  final VoidCallback aoDefinir;
  final VoidCallback aoPegar;

  @override
  Widget build(BuildContext context) {
    final contado = item.foiContado;
    final disponivel = item.disponivel;
    final badgeBg = disponivel
        ? AppTheme.primarySoft
        : (contado ? AppTheme.successSoft : AppTheme.warningSoft);
    final badgeFg = disponivel
        ? AppTheme.primary
        : (contado ? AppTheme.success : AppTheme.warning);
    final badgeText = disponivel
        ? 'Disponível'
        : (contado ? '${item.quantidade} ${item.unidadeExibicao}' : 'Não contado');

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.primary, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.nome,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _montarSubtitulo(item),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: badgeFg,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (disponivel)
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: pegando ? null : aoPegar,
                  icon: pegando
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.add_circle_outline, size: 20),
                  label: const Text('Pegar item'),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: quantidadeController,
                      focusNode: quantidadeFocusNode,
                      enabled: !salvando,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onSubmitted: (_) => aoDefinir(),
                      decoration: const InputDecoration(
                        hintText: 'Informar qtd. exata',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: salvando ? null : aoDefinir,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(108, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      icon: salvando
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check, size: 18),
                      label: const Text('Definir'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _montarSubtitulo(ItemContagemCega item) {
    final codigo = item.codigo.trim().isEmpty ? 'Sem código' : item.codigo;
    final endereco = item.endereco?.trim();
    if (endereco == null || endereco.isEmpty) {
      return codigo;
    }
    return '$codigo · $endereco';
  }
}
