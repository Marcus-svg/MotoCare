/// Catálogo estático para facilitar o cadastro de motos no MotoCare.
/// 10 modelos mais emplacados no Brasil em outubro de 2026 (ordem do ranking).
/// Fonte: https://www.motoo.com.br/as-10-motos-mais-vendidas-no-brasil-em-outubro-de-2026-veja-ranking/
/// Conferência: https://www.noticiasautomotivas.com.br/emplacamentos/motos/2026/10/
///
/// São sugestões de modelos; não são motos de um usuário nem dados de manutenção.
/// Esta lista não é atualizada automaticamente.
class PopularMotorcycle {
  const PopularMotorcycle({
    required this.position,
    required this.brand,
    required this.model,
  });

  final int position;
  final String brand;
  final String model;

  String get fullName => '$brand $model';
}

abstract final class PopularMotorcycles {
  static const period = 'Outubro de 2026';

  static const items = <PopularMotorcycle>[
    PopularMotorcycle(position: 1, brand: 'Honda', model: 'CG 160'),
    PopularMotorcycle(position: 2, brand: 'Honda', model: 'Pop 110i'),
    PopularMotorcycle(position: 3, brand: 'Honda', model: 'Biz'),
    PopularMotorcycle(position: 4, brand: 'Honda', model: 'NXR 160 Bros'),
    PopularMotorcycle(position: 5, brand: 'Mottu', model: 'Sport 110i'),
    PopularMotorcycle(position: 6, brand: 'Yamaha', model: 'Factor 150'),
    PopularMotorcycle(position: 7, brand: 'Honda', model: 'CB 300F Twister'),
    PopularMotorcycle(position: 8, brand: 'Honda', model: 'XRE 300 Sahara'),
    PopularMotorcycle(position: 9, brand: 'Honda', model: 'XRE 190'),
    PopularMotorcycle(position: 10, brand: 'Yamaha', model: 'Fazer 150'),
  ];

  static PopularMotorcycle? find(String brand, String model) {
    for (final bike in items) {
      if (bike.brand.toLowerCase() == brand.trim().toLowerCase() &&
          bike.model.toLowerCase() == model.trim().toLowerCase()) {
        return bike;
      }
    }
    return null;
  }
}
