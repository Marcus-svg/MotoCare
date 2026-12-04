import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:motocare/core/api_client.dart';
import 'package:motocare/core/auth_storage.dart';
import 'package:motocare/core/garage_controller.dart';
import 'package:motocare/core/garage_repository.dart';
import 'package:motocare/core/pro_repository.dart';
import 'package:motocare/core/result.dart';
import 'package:motocare/core/session_controller.dart';
import 'package:motocare/scenes/catalog/catalog_view_model.dart';
import 'package:motocare/scenes/home/home_view_model.dart';
import 'package:motocare/scenes/login/login_view_model.dart';
import 'package:motocare/scenes/motorcycles/motorcycle_form_view_model.dart';

class _MemStorage extends AuthStorage {
  _MemStorage([this._token]);
  String? _token;

  @override
  Future<String?> readToken() async => _token;
  @override
  Future<void> saveToken(String token) async => _token = token;
  @override
  Future<void> clear() async => _token = null;
}

void main() {
  test('LoginViewModel valida campos localmente com Result Failure', () async {
    final api = ApiClient(
      client: MockClient((_) async => http.Response('{}', 200)),
    );
    final session = SessionController(api, storage: _MemStorage());
    final vm = LoginViewModel(session: session);

    final badEmail = await vm.submit(email: 'invalido', password: '123456');
    expect(badEmail, isA<Failure<void>>());
    expect(vm.errorMessage, 'Informe um e-mail válido.');

    vm.toggleMode();
    expect(vm.isRegister, isTrue);
    final shortName = await vm.submit(
      email: 'a@b.com',
      password: '123456',
      name: 'A',
    );
    expect(shortName, isA<Failure<void>>());
    expect(vm.errorMessage, 'Informe seu nome.');

    vm.dispose();
    session.dispose();
    api.dispose();
  });

  test('CatalogViewModel filtra por marca e busca textual', () {
    final vm = CatalogViewModel();
    expect(vm.totalModels, greaterThanOrEqualTo(180));

    vm.selectBrand('Royal Enfield');
    expect(vm.matching, isNotEmpty);
    expect(vm.matching.every((b) => b.brand == 'Royal Enfield'), isTrue);

    vm.setQuery('Himalayan');
    expect(vm.matching.any((b) => b.model.contains('Himalayan')), isTrue);

    vm.dispose();
  });

  test('HomeViewModel consolida custos, consumo e ordena planos por urgência', () async {
    final headers = {'content-type': 'application/json; charset=utf-8'};
    final api = ApiClient(
      client: MockClient((req) async {
        if (req.url.path == '/motorcycles') {
          return http.Response(
            jsonEncode({
              'items': [
                {
                  'id': 'm1',
                  'brand': 'Bajaj',
                  'model': 'Dominar 400',
                  'year': 2025,
                  'plate': '',
                  'mileage': 5000,
                  'notes': '',
                  'alertKm': 500,
                  'alertDays': 15,
                },
              ],
            }),
            200,
            headers: headers,
          );
        }
        if (req.url.path == '/maintenances') {
          return http.Response(
            jsonEncode({
              'items': [
                {
                  'id': 'mnt1',
                  'motorcycleId': 'm1',
                  'category': 'Óleo e filtros',
                  'title': 'Troca de óleo',
                  'description': '',
                  'cost': 150,
                  'mileage': 4500,
                  'date': '2026-11-20',
                  'nextDueKm': null,
                  'nextDueDate': null,
                },
              ],
            }),
            200,
            headers: headers,
          );
        }
        if (req.url.path == '/plans') {
          return http.Response(
            jsonEncode({
              'items': [
                {
                  'id': 'p_unk',
                  'motorcycleId': 'm1',
                  'title': 'Velas',
                  'action': 'Inspecionar',
                  'due': {'state': 'unknown', 'nextKm': null, 'nextDate': null},
                },
                {
                  'id': 'p_over',
                  'motorcycleId': 'm1',
                  'title': 'Óleo do motor',
                  'action': 'Trocar',
                  'intervalKm': 3000,
                  'due': {'state': 'overdue', 'nextKm': 4800, 'nextDate': null},
                },
              ],
            }),
            200,
            headers: headers,
          );
        }
        if (req.url.path == '/fuels') {
          return http.Response(
            jsonEncode({
              'items': [
                {
                  'id': 'f1',
                  'motorcycleId': 'm1',
                  'mileage': 4000,
                  'liters': 10,
                  'total': 60,
                  'fullTank': true,
                },
                {
                  'id': 'f2',
                  'motorcycleId': 'm1',
                  'mileage': 4300,
                  'liters': 10,
                  'total': 60,
                  'fullTank': true,
                },
              ],
            }),
            200,
            headers: headers,
          );
        }
        return http.Response('{}', 200, headers: headers);
      }),
    );

    final session = SessionController(api, storage: _MemStorage('tok'));
    final garage = GarageController(GarageRepository(api));
    final vm = HomeViewModel(
      session: session,
      garage: garage,
      proRepo: ProRepository(api),
    );

    await vm.initialize();
    await vm.reloadSideData();

    expect(vm.maintTotal, 150);
    expect(vm.fuelTotal, 120);
    expect(vm.combinedTotal, 270);
    expect(vm.avgConsumption, closeTo(30.0, 0.01));
    expect(vm.sortedFilteredPlans.first['id'], 'p_over');
    expect(vm.clusterStatusFor(vm.selectedBike!).state, 'overdue');

    vm.dispose();
    session.dispose();
    api.dispose();
  });

  test('MotorcycleFormViewModel valida marca/modelo/ano antes de chamar API', () async {
    final api = ApiClient(
      client: MockClient((_) async => http.Response('{}', 200)),
    );
    final garage = GarageController(GarageRepository(api));
    final vm = MotorcycleFormViewModel(garage: garage);

    final result = await vm.save(
      brand: 'A',
      model: 'Teste',
      yearText: '2025',
      plate: '',
      mileageText: '0',
      notes: '',
      variant: '',
      avgKmText: '0',
      alertKmText: '500',
      alertDaysText: '15',
    );
    expect(result, isA<Failure<void>>());

    vm.dispose();
    garage.dispose();
    api.dispose();
  });
}
