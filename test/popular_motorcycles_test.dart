import 'package:flutter_test/flutter_test.dart';
import 'package:motocare/catalog/popular_motorcycles.dart';

void main() {
  test('catálogo contém exatamente as 10 mais emplacadas em outubro de 2026', () {
    expect(PopularMotorcycles.items.length, 10);
    expect(PopularMotorcycles.items.first.fullName, 'Honda CG 160');
    expect(PopularMotorcycles.items.last.fullName, 'Yamaha Fazer 150');
    expect(
      PopularMotorcycles.items.map((bike) => bike.position).toList(),
      List.generate(10, (index) => index + 1),
    );
  });

  test('seleção identifica um modelo sem distinguir maiúsculas', () {
    expect(PopularMotorcycles.find('HONDA', 'cg 160')?.position, 1);
    expect(PopularMotorcycles.find('Yamaha', 'MT-03'), isNull);
  });
}
