import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:motocare/core/api_client.dart';
import 'package:motocare/core/auth_storage.dart';
import 'package:motocare/core/session_controller.dart';
import 'package:motocare/models/motorcycle.dart';
import 'package:motocare/scenes/catalog/catalog_factory.dart';
import 'package:motocare/scenes/catalog/popular_motorcycles_view.dart';
import 'package:motocare/scenes/home/home_factory.dart';
import 'package:motocare/scenes/motorcycles/motorcycle_factory.dart';
import 'package:motocare/core/garage_controller.dart';
import 'package:motocare/core/garage_repository.dart';
import 'package:motocare/ui/tft_ui.dart';

class _MemStorage extends AuthStorage {
  _MemStorage(this._token);
  String? _token;

  @override
  Future<String?> readToken() async => _token;
  @override
  Future<void> saveToken(String token) async => _token = token;
  @override
  Future<void> clear() async => _token = null;
}

void main() {
  testWidgets('MotoCareTheme aplica paleta TFT Dark corretamente', (
    tester,
  ) async {
    late MotoCarePalette palette;
    late ThemeData theme;

    await tester.pumpWidget(
      MaterialApp(
        theme: MotoCareTheme.dark(),
        home: Builder(
          builder: (context) {
            palette = context.tft;
            theme = Theme.of(context);
            return const Scaffold(body: SizedBox.shrink());
          },
        ),
      ),
    );

    expect(theme.scaffoldBackgroundColor, const Color(0xFF0F1115));
    expect(palette.surface, const Color(0xFF1A1D24));
    expect(palette.border, const Color(0xFF2A2E39));
    expect(palette.accent, const Color(0xFFFF5722));
    expect(palette.textPrimary, const Color(0xFFF8FAFC));
    expect(palette.textSecondary, const Color(0xFF94A3B8));
  });

  testWidgets('TftOdometerCluster exibe odômetro e dispara atualização', (
    tester,
  ) async {
    var tapped = 0;
    const bike = Motorcycle(
      id: 'm1',
      brand: 'Honda',
      model: 'CG 160',
      variant: 'Titan',
      year: 2025,
      plate: 'ABC1D23',
      mileage: 23450,
      notes: '',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: MotoCareTheme.dark(),
        home: Scaffold(
          body: TftOdometerCluster(
            bike: bike,
            statusState: 'upcoming',
            statusLabel: '1 revisão próxima',
            nextServiceLabel: 'Troca de óleo',
            nextServiceDetail: 'Faltam 350 km',
            progress: 0.85,
            onUpdateMileage: () => tapped++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('23.450'), findsOneWidget);
    expect(find.text('1 revisão próxima'), findsOneWidget);
    expect(find.text('Faltam 350 km'), findsOneWidget);

    await tester.tap(find.text('Atualizar odômetro'));
    expect(tapped, 1);
  });

  testWidgets('HomeView renderiza 4 abas TFT, painel da moto e ação rápida', (
    tester,
  ) async {
    final headers = {'content-type': 'application/json; charset=utf-8'};
    final mock = MockClient((req) async {
      if (req.url.path == '/me') {
        return http.Response(
          jsonEncode({'id': 'u1', 'name': 'Piloto', 'email': 'p@teste.com'}),
          200,
          headers: headers,
        );
      }
      if (req.url.path == '/motorcycles') {
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'm1',
                'brand': 'Honda',
                'model': 'CG 160',
                'variant': 'Titan',
                'year': 2025,
                'plate': 'ABC1D23',
                'mileage': 12500,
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
                'category': 'Freios',
                'title': 'Pastilha dianteira',
                'description': 'Oficina Central',
                'cost': 120.0,
                'mileage': 12000,
                'date': '2026-11-10',
                'nextDueKm': null,
                'nextDueDate': null,
                'planId': null,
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
                'date': '2026-11-01',
                'mileage': 12000,
                'liters': 10,
                'total': 60,
                'fullTank': true,
              },
              {
                'id': 'f2',
                'motorcycleId': 'm1',
                'date': '2026-11-15',
                'mileage': 12350,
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
      if (req.url.path == '/plans') {
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'p1',
                'motorcycleId': 'm1',
                'title': 'Óleo do motor',
                'action': 'Trocar conforme manual',
                'sourceStatus': 'general',
                'sourceLabel': 'Checklist informativo',
                'due': {'state': 'unknown', 'nextKm': null, 'nextDate': null},
              },
            ],
          }),
          200,
          headers: headers,
        );
      }
      return http.Response('{}', 200, headers: headers);
    });

    final api = ApiClient(client: mock);
    final session = SessionController(api, storage: _MemStorage('tok'));
    await session.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: MotoCareTheme.dark(),
        home: HomeFactory.make(session: session),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Início'), findsOneWidget);
    expect(find.text('Manutenções'), findsOneWidget);
    expect(find.text('Histórico'), findsOneWidget);
    expect(find.text('Gastos'), findsOneWidget);
    expect(find.text('12.500'), findsOneWidget);

    await tester.tap(find.byKey(const Key('quick_action_fab')));
    await tester.pumpAndSettle();
    expect(find.text('Registrar novo serviço'), findsOneWidget);
    expect(find.byKey(const Key('quick_action_odometer')), findsOneWidget);

    Navigator.of(tester.element(find.text('Registrar novo serviço'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Manutenções'));
    await tester.pumpAndSettle();
    expect(find.text('Óleo do motor'), findsOneWidget);

    await tester.tap(find.text('Histórico'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_search')), findsOneWidget);
    expect(find.text('Pastilha dianteira'), findsOneWidget);

    await tester.tap(find.text('Gastos'));
    await tester.pumpAndSettle();
    expect(find.text('CUSTO TOTAL REGISTRADO'), findsOneWidget);
    expect(find.text('35.0 km/L'), findsOneWidget);

    session.dispose();
    api.dispose();
  });

  testWidgets('MotorcycleDetailView exibe evolução de odômetro e links oficiais', (
    tester,
  ) async {
    final headers = {'content-type': 'application/json; charset=utf-8'};
    final mock = MockClient((req) async {
      if (req.url.path == '/motorcycles') {
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'm1',
                'brand': 'Royal Enfield',
                'model': 'Meteor 350',
                'variant': 'Fireball',
                'year': 2025,
                'plate': 'MET3E50',
                'mileage': 2500,
                'notes': 'Revisada',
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
        return http.Response(jsonEncode({'items': []}), 200, headers: headers);
      }
      if (req.url.path == '/mileage-history') {
        return http.Response(
          jsonEncode({
            'items': [
              {'id': 'k1', 'motorcycleId': 'm1', 'mileage': 1000, 'date': '2026-10-01'},
              {'id': 'k2', 'motorcycleId': 'm1', 'mileage': 2500, 'date': '2026-12-01'},
            ],
          }),
          200,
          headers: headers,
        );
      }
      if (req.url.path == '/maintenance-guide') {
        return http.Response(
          jsonEncode({
            'officialManualUrl': 'https://www.royalenfield.com/br/pt/support/owners-manual/',
            'recallUrl': 'https://www.gov.br/pt-br/servicos/realizar-consulta-sobre-recall-de-veiculos',
            'plans': [],
          }),
          200,
          headers: headers,
        );
      }
      return http.Response('{}', 200, headers: headers);
    });

    final api = ApiClient(client: mock);
    final garage = GarageController(GarageRepository(api));
    await garage.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: MotoCareTheme.dark(),
        home: MotorcycleFactory.makeDetail(garage: garage, bikeId: 'm1'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('EVOLUÇÃO DO ODÔMETRO'),
      300,
    );
    expect(find.text('EVOLUÇÃO DO ODÔMETRO'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Manual oficial Royal Enfield'),
      300,
    );
    expect(find.text('+1.500 km'), findsWidgets);
    expect(find.text('Manual oficial Royal Enfield'), findsOneWidget);

    garage.dispose();
    api.dispose();
  });

  testWidgets('Catálogo exibe marcas do Brasil, busca modelos e permite cadastro manual', (
    tester,
  ) async {
    CatalogSelection? picked;
    await tester.pumpWidget(
      MaterialApp(
        theme: MotoCareTheme.dark(),
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () async {
                picked = await Navigator.of(context).push<CatalogSelection>(
                  MaterialPageRoute(
                    builder: (_) => CatalogFactory.make(),
                  ),
                );
              },
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('catalog_custom_model')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('catalog_search')), 'Dominar 400');
    await tester.pumpAndSettle();

    expect(find.text('Bajaj Dominar 400'), findsOneWidget);
    await tester.tap(find.text('Bajaj Dominar 400'));
    await tester.pumpAndSettle();

    expect(picked?.model?.brand, 'Bajaj');
    expect(picked?.model?.model, 'Dominar 400');
    expect(picked?.isCustom, isFalse);
  });
}
