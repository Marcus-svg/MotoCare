import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/popular_motorcycles.dart';

/// Catálogo para cadastro. Não inclui motos pré-cadastradas nem dados fictícios.
class PopularMotorcyclesView extends StatefulWidget {
  const PopularMotorcyclesView({super.key});

  @override
  State<PopularMotorcyclesView> createState() => _PopularMotorcyclesViewState();
}

class _PopularMotorcyclesViewState extends State<PopularMotorcyclesView> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final matching = PopularMotorcycles.items.where((bike) =>
        bike.fullName.toLowerCase().contains(query.trim().toLowerCase()));

    return AppScaffold(
      title: 'Motos mais vendidas',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            children: [
              const Gap.lg(),
              Text('Qual é a sua moto?', style: theme.textTheme.headlineMedium),
              const Gap.xs(),
              const Text('Selecione um dos dez modelos mais emplacados no Brasil em outubro de 2026.'),
              const Gap.lg(),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Buscar modelo',
                  hintText: 'Honda, Yamaha, CG 160...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => query = value),
              ),
              const Gap.lg(),
              if (matching.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Nenhum dos dez modelos corresponde à busca.'),
                  ),
                ),
              ...matching.map((bike) => Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      key: Key('catalog_${bike.position}'),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        child: Text('${bike.position}º'),
                      ),
                      title: Text(bike.fullName, style: theme.textTheme.titleMedium),
                      subtitle: const Text('Selecionar para minha garagem'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => Navigator.of(context).pop(bike),
                    ),
                  )),
              const Gap.md(),
              Text(
                'Lista fixa baseada nos emplacamentos de outubro de 2026. '
                'A posição no ranking não indica periodicidade nem custo de manutenção.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}
