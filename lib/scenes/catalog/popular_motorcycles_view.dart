import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../catalog/popular_motorcycles.dart';
import '../../ui/tft_ui.dart';

/// Resultado da tela de catálogo: um modelo selecionado ou cadastro manual.
class CatalogSelection {
  const CatalogSelection.model(this.model) : isCustom = false;
  const CatalogSelection.custom()
    : model = null,
      isCustom = true;

  final PopularMotorcycle? model;
  final bool isCustom;
}

/// Catálogo completo de motocicletas no Brasil (21 marcas, 185 modelos) + cadastro manual.
class PopularMotorcyclesView extends StatefulWidget {
  const PopularMotorcyclesView({super.key});

  @override
  State<PopularMotorcyclesView> createState() => _PopularMotorcyclesViewState();
}

class _PopularMotorcyclesViewState extends State<PopularMotorcyclesView> {
  String query = '';
  String selectedBrand = 'Todas';

  @override
  Widget build(BuildContext context) {
    final tft = context.tft;
    final matching = PopularMotorcycles.search(
      query: query,
      brand: selectedBrand,
    );

    final brandOptions = <FilterPillOption<String>>[
      FilterPillOption(
        value: 'Todas',
        label: 'Todas',
        count: PopularMotorcycles.items.length,
      ),
      const FilterPillOption(
        value: 'Mais populares',
        label: 'Mais populares',
        count: 10,
      ),
      for (final brand in PopularMotorcycles.brands)
        FilterPillOption(
          value: brand,
          label: brand,
          count: PopularMotorcycles.items
              .where((item) => item.brand == brand)
              .length,
        ),
    ];

    return AppScaffold(
      title: 'Catálogo de motos',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Text(
                'BRASIL • ${PopularMotorcycles.items.length} MODELOS • ${PopularMotorcycles.brands.length} MARCAS',
                style: MotoCareText.overline,
              ),
              const SizedBox(height: 4),
              Text(
                'Qual é a sua motocicleta?',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 14),
              AppTextField(
                key: const Key('catalog_search'),
                label: 'Buscar marca, modelo ou categoria',
                hint: 'Ex.: Honda, MT-03, Bajaj, Trail, 350...',
                prefixIcon: Icons.search,
                onChanged: (value) => setState(() => query = value),
              ),
              const SizedBox(height: 12),
              FilterPillBar<String>(
                options: brandOptions,
                selected: selectedBrand,
                onSelected: (brand) => setState(() => selectedBrand = brand),
              ),
              const SizedBox(height: 12),
              TftCard(
                key: const Key('catalog_custom_model'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pop(const CatalogSelection.custom());
                },
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                borderColor: tft.accent.withValues(alpha: 0.4),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: tft.accentSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.edit_note, color: tft.accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Outro modelo (digitar manualmente)',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Cadastre qualquer marca, modelo antigo ou importado',
                            style: MotoCareText.tabularCaption,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: tft.accent),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: matching.isEmpty
                    ? StateView.empty(
                        message:
                            'Nenhum modelo encontrado no catálogo para "$query".',
                        icon: Icons.search_off,
                        actionLabel: 'Cadastrar manualmente',
                        onAction: () => Navigator.of(
                          context,
                        ).pop(const CatalogSelection.custom()),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 32),
                        itemCount: matching.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final bike = matching[index];
                          return TftCard(
                            key: Key(
                              'catalog_${bike.brand}_${bike.model}',
                            ),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              Navigator.of(
                                context,
                              ).pop(CatalogSelection.model(bike));
                            },
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: bike.isPopular
                                        ? tft.accentSoft
                                        : tft.surfaceElevated,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: bike.isPopular
                                          ? tft.accent.withValues(alpha: 0.4)
                                          : tft.border,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    bike.cc <= 0
                                        ? Icons.electric_moped_outlined
                                        : Icons.two_wheeler,
                                    size: 20,
                                    color: bike.isPopular
                                        ? tft.accent
                                        : tft.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              bike.fullName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.titleMedium,
                                            ),
                                          ),
                                          if (bike.isPopular) ...[
                                            const SizedBox(width: 8),
                                            StatusBadge(
                                              label: 'Popular',
                                              color: tft.accent,
                                              showDot: false,
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${bike.category} • ${bike.ccLabel}',
                                        style: MotoCareText.tabularCaption,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.chevron_right,
                                  color: tft.textSecondary,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
