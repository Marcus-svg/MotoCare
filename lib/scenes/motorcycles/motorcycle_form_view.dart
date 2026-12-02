import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/popular_motorcycles.dart';
import '../../core/garage_controller.dart';
import '../../models/motorcycle.dart';

class MotorcycleFormView extends StatefulWidget {
  const MotorcycleFormView({
    required this.garage,
    this.bike,
    this.preset,
    super.key,
  });

  final GarageController garage;
  final Motorcycle? bike;
  final PopularMotorcycle? preset;

  @override
  State<MotorcycleFormView> createState() => _MotorcycleFormViewState();
}

class _MotorcycleFormViewState extends State<MotorcycleFormView> {
  late final TextEditingController year;
  late final TextEditingController plate;
  late final TextEditingController mileage;
  late final TextEditingController notes;
  late final TextEditingController variant;
  late final TextEditingController averageKm;
  late final TextEditingController alertKm,alertDays;
  late String usage, historyStatus;
  PopularMotorcycle? selected;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final bike = widget.bike;
    selected = widget.preset ?? PopularMotorcycles.find(
      bike?.brand ?? '',
      bike?.model ?? '',
    );
    year = TextEditingController(text: (bike?.year ?? DateTime.now().year).toString());
    plate = TextEditingController(text: bike?.plate ?? '');
    mileage = TextEditingController(text: (bike?.mileage ?? 0).toString());
    notes = TextEditingController(text: bike?.notes ?? '');
    variant=TextEditingController(text:bike?.variant??'');
    averageKm=TextEditingController(text:(bike?.avgKmMonth??0).toString());
    alertKm=TextEditingController(text:(bike?.alertKm??500).toString());
    alertDays=TextEditingController(text:(bike?.alertDays??15).toString());
    usage=bike?.usage??'urban';historyStatus=bike?.historyStatus??'unknown';
  }

  @override
  void dispose() {
    for (final controller in [year, plate, mileage, notes, variant, averageKm, alertKm, alertDays]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    final bike = widget.bike;
    final model = selected;
    // Uma moto antiga já cadastrada pode continuar sendo editada sem
    // ter seu modelo substituído involuntariamente.
    if (model == null && bike == null) {
      _message('Escolha uma das dez motos mais vendidas.');
      return;
    }
    final yearValue = int.tryParse(year.text.trim());
    final mileageValue = int.tryParse(mileage.text.trim());
    if (yearValue == null || yearValue < 1900 || yearValue > DateTime.now().year + 1) {
      _message('Informe um ano válido.');
      return;
    }
    if (mileageValue == null || mileageValue < 0) {
      _message('Informe a quilometragem atual.');
      return;
    }
    final avg=int.tryParse(averageKm.text.trim());
    if(avg==null||avg<0||avg>20000){_message('Informe rodagem mensal válida (0 se desconhecida).');return;}
    final kmAlert=int.tryParse(alertKm.text.trim()),dayAlert=int.tryParse(alertDays.text.trim());
    if(kmAlert==null||kmAlert<0||kmAlert>10000||dayAlert==null||dayAlert<0||dayAlert>365){_message('Antecedência de alertas inválida.');return;}
    final saved = Motorcycle(
      id: bike?.id ?? '',
      brand: model?.brand ?? bike?.brand ?? '',
      model: model?.model ?? bike?.model ?? '',
      year: yearValue,
      plate: plate.text.trim().toUpperCase(),
      mileage: mileageValue,
      notes: notes.text.trim(), variant:variant.text.trim(),usage:usage,historyStatus:historyStatus,
      avgKmMonth:avg,alertKm:kmAlert,alertDays:dayAlert,acquiredAt:bike?.acquiredAt,
    );
    setState(() => saving = true);
    try {
      await widget.garage.saveBike(saved);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) _message('Não foi possível salvar: $e');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final oldModel = widget.bike != null && selected == null;
    return AppScaffold(
      title: widget.bike == null ? 'Adicionar à garagem' : 'Editar motocicleta',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
            children: [
              const Gap.lg(),
              Text('Modelo da motocicleta', style: Theme.of(context).textTheme.titleLarge),
              const Gap.sm(),
              DropdownButtonFormField<int>(
                key: const Key('popular_motorcycle_picker'),
                initialValue: selected?.position ?? 0,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Escolher entre as 10 mais vendidas',
                  prefixIcon: Icon(Icons.two_wheeler),
                ),
                items: [
                  DropdownMenuItem<int>(
                    value: 0,
                    enabled: oldModel,
                    child: Text(oldModel
                        ? '${widget.bike!.label} (cadastro anterior)'
                        : 'Selecione um modelo'),
                  ),
                  ...PopularMotorcycles.items.map((bike) => DropdownMenuItem<int>(
                        value: bike.position,
                        child: Text(bike.fullName, overflow: TextOverflow.ellipsis),
                      )),
                ],
                onChanged: saving ? null : (position) {
                  setState(() {
                    selected = position == null || position == 0
                        ? null
                        : PopularMotorcycles.items.firstWhere((b) => b.position == position);
                  });
                },
              ),
              const Gap.sm(),
              Text(
                oldModel
                    ? 'Este modelo já existia antes da atualização. Ele será preservado; '
                        'para alterar o modelo, selecione um dos dez acima.'
                    : 'Somente modelos do catálogo. Os dados abaixo são da sua moto, '
                        'não do ranking de vendas.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Gap.xl(),
              AppTextField(
                label: 'Ano *', controller: year,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.calendar_month_outlined,
              ),
              const Gap.md(),
              AppTextField(
                label: 'Quilometragem atual *', controller: mileage,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.speed,
              ),
              const Gap.md(),
              AppTextField(
                label: 'Placa (opcional)', controller: plate,
                hint: 'ABC1D23', prefixIcon: Icons.badge_outlined,
              ),
              const Gap.md(),
              AppTextField(
                label: 'Observações (opcional)', controller: notes,
                hint: 'Cor, apelido ou detalhes', prefixIcon: Icons.notes,
              ),
              const Gap.xl(),
              Text('Seu perfil de manutenção',style:Theme.of(context).textTheme.titleMedium),
              const Gap.md(),
              AppTextField(label:'Versão (ex.: Titan, Fan, EX)',controller:variant,
                hint:'Use a versão exata para identificar o manual',prefixIcon:Icons.tune),
              const Gap.md(),
              DropdownButtonFormField<String>(initialValue:usage,decoration:const InputDecoration(labelText:'Tipo de uso'),
                items:const [DropdownMenuItem(value:'urban',child:Text('Urbano')),
                  DropdownMenuItem(value:'intense',child:Text('Uso intenso / trabalho')),
                  DropdownMenuItem(value:'mixed',child:Text('Cidade e estrada')),
                  DropdownMenuItem(value:'occasional',child:Text('Ocasional'))],
                onChanged:(v){if(v!=null)setState(()=>usage=v);}),
              const Gap.md(),
              DropdownButtonFormField<String>(initialValue:historyStatus,decoration:const InputDecoration(labelText:'Histórico de manutenção'),
                items:const [DropdownMenuItem(value:'complete',child:Text('Tenho histórico completo')),
                  DropdownMenuItem(value:'partial',child:Text('Conheço parte do histórico')),
                  DropdownMenuItem(value:'unknown',child:Text('Desconheço o histórico'))],
                onChanged:(v){if(v!=null)setState(()=>historyStatus=v);}),
              const Gap.md(),
              AppTextField(label:'Rodagem mensal estimada (km)',controller:averageKm,keyboardType:TextInputType.number,
                hint:'0 para desconhecido',prefixIcon:Icons.route),
              const Gap.md(),
              AppTextField(label:'Avisar com quantos km de antecedência?',controller:alertKm,keyboardType:TextInputType.number,prefixIcon:Icons.notifications_active_outlined),
              const Gap.md(),
              AppTextField(label:'Avisar com quantos dias de antecedência?',controller:alertDays,keyboardType:TextInputType.number,prefixIcon:Icons.event),
              const Gap.sm(),
              Text('Manutenções programadas somente são consideradas em dia após confirmar histórico e intervalos do manual.',
                style:Theme.of(context).textTheme.bodySmall),
              const Gap.xl(),
              AppButton(
                label: widget.bike == null ? 'Adicionar à garagem' : 'Salvar alterações',
                onPressed: saving ? null : _save,
                isLoading: saving,
                icon: Icons.check_circle_outline,
              ),
              const Gap.sm(),
              AppButton.text(
                label: 'Cancelar', onPressed: saving ? null : () => Navigator.pop(context),
              ),
              const Gap.xxl(),
            ],
          ),
        ),
      ),
    );
  }
}
