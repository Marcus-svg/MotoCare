import 'package:flutter_test/flutter_test.dart';
import 'package:motocare/catalog/popular_motorcycles.dart';

void main() {
  test('catálogo Brasil contém amplo conjunto de marcas e modelos', () {
    expect(PopularMotorcycles.items.length, greaterThanOrEqualTo(180));
    expect(PopularMotorcycles.brands.length, greaterThanOrEqualTo(20));
    expect(
      PopularMotorcycles.items.where((b) => b.isPopular).length,
      10,
    );
  });

  test('busca identifica modelos de múltiplas marcas sem distinguir maiúsculas', () {
    expect(PopularMotorcycles.find('HONDA', 'cg 160')?.popularRank, 1);
    expect(PopularMotorcycles.find('yamaha', 'mt-03')?.cc, 321);
    expect(PopularMotorcycles.find('Bajaj', 'Dominar 400')?.category, 'Naked / Sport');
    expect(PopularMotorcycles.find('Royal Enfield', 'Meteor 350')?.cc, 350);
    expect(PopularMotorcycles.find('BMW Motorrad', 'R 1300 GS')?.cc, 1300);
    expect(PopularMotorcycles.find('MarcaInexistente', 'X1'), isNull);
  });

  test('filtro por marca e busca textual funcionam em conjunto', () {
    final bajaj = PopularMotorcycles.search(brand: 'Bajaj');
    expect(bajaj, isNotEmpty);
    expect(bajaj.every((b) => b.brand == 'Bajaj'), isTrue);

    final mt = PopularMotorcycles.search(query: 'MT-0');
    expect(mt.any((b) => b.model == 'MT-03'), isTrue);
    expect(mt.any((b) => b.model == 'MT-07'), isTrue);
    expect(mt.any((b) => b.model == 'MT-09'), isTrue);

    final populares = PopularMotorcycles.search(brand: 'Mais populares');
    expect(populares.length, 10);
  });
}
