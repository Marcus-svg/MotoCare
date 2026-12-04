/// Catálogo de motocicletas comercializadas e populares no Brasil (21 marcas, 185 modelos).
///
/// São opções de referência para facilitar o cadastro; qualquer outro modelo
/// também pode ser informado manualmente pelo motociclista.
class PopularMotorcycle {
  const PopularMotorcycle({
    required this.brand,
    required this.model,
    required this.category,
    required this.cc,
    this.popularRank,
  });

  final String brand;
  final String model;
  final String category;
  final int cc;
  final int? popularRank;

  int get position => popularRank ?? 999;
  bool get isPopular => popularRank != null;
  String get fullName => '$brand $model';
  String get ccLabel => cc <= 0 ? 'Elétrica' : '$cc cc';
}

abstract final class PopularMotorcycles {
  static const period = 'Brasil 2024–2026';

  static const items = <PopularMotorcycle>[
    // Top 10 mais emplacadas no Brasil (destaque inicial)
    PopularMotorcycle(brand: 'Honda', model: 'CG 160', category: 'Street', cc: 160, popularRank: 1),
    PopularMotorcycle(brand: 'Honda', model: 'Biz 125', category: 'CUB / Scooter', cc: 125, popularRank: 2),
    PopularMotorcycle(brand: 'Honda', model: 'Pop 110i', category: 'CUB / Scooter', cc: 110, popularRank: 3),
    PopularMotorcycle(brand: 'Honda', model: 'NXR 160 Bros', category: 'Trail / Adventure', cc: 160, popularRank: 4),
    PopularMotorcycle(brand: 'Mottu', model: 'Sport 110i', category: 'Street', cc: 110, popularRank: 5),
    PopularMotorcycle(brand: 'Yamaha', model: 'YBR 150 Factor', category: 'Street', cc: 150, popularRank: 6),
    PopularMotorcycle(brand: 'Honda', model: 'CB 300F Twister', category: 'Street', cc: 300, popularRank: 7),
    PopularMotorcycle(brand: 'Honda', model: 'PCX 160', category: 'CUB / Scooter', cc: 160, popularRank: 8),
    PopularMotorcycle(brand: 'Yamaha', model: 'FZ25 Fazer', category: 'Street', cc: 250, popularRank: 9),
    PopularMotorcycle(brand: 'Honda', model: 'XRE 190', category: 'Trail / Adventure', cc: 190, popularRank: 10),

    // Honda
    PopularMotorcycle(brand: 'Honda', model: 'CG 150', category: 'Street', cc: 150),
    PopularMotorcycle(brand: 'Honda', model: 'CG 125', category: 'Street', cc: 125),
    PopularMotorcycle(brand: 'Honda', model: 'Biz 110i', category: 'CUB / Scooter', cc: 110),
    PopularMotorcycle(brand: 'Honda', model: 'Elite 125', category: 'CUB / Scooter', cc: 125),
    PopularMotorcycle(brand: 'Honda', model: 'ADV 150', category: 'CUB / Scooter', cc: 150),
    PopularMotorcycle(brand: 'Honda', model: 'ADV 160', category: 'CUB / Scooter', cc: 160),
    PopularMotorcycle(brand: 'Honda', model: 'Forza 350', category: 'CUB / Scooter', cc: 350),
    PopularMotorcycle(brand: 'Honda', model: 'X-ADV', category: 'CUB / Scooter', cc: 750),
    PopularMotorcycle(brand: 'Honda', model: 'CB 250F Twister', category: 'Street', cc: 250),
    PopularMotorcycle(brand: 'Honda', model: 'Sahara 300', category: 'Trail / Adventure', cc: 300),
    PopularMotorcycle(brand: 'Honda', model: 'XRE 300', category: 'Trail / Adventure', cc: 300),
    PopularMotorcycle(brand: 'Honda', model: 'XR 300L Tornado', category: 'Trail / Adventure', cc: 300),
    PopularMotorcycle(brand: 'Honda', model: 'CRF 250F', category: 'Trail / Adventure', cc: 250),
    PopularMotorcycle(brand: 'Honda', model: 'CRF 300F', category: 'Trail / Adventure', cc: 300),
    PopularMotorcycle(brand: 'Honda', model: 'CB 500F', category: 'Naked / Sport', cc: 500),
    PopularMotorcycle(brand: 'Honda', model: 'CB 500 Hornet', category: 'Naked / Sport', cc: 500),
    PopularMotorcycle(brand: 'Honda', model: 'CB 500X', category: 'Trail / Adventure', cc: 500),
    PopularMotorcycle(brand: 'Honda', model: 'NX 500', category: 'Trail / Adventure', cc: 500),
    PopularMotorcycle(brand: 'Honda', model: 'CB 650R', category: 'Naked / Sport', cc: 650),
    PopularMotorcycle(brand: 'Honda', model: 'CBR 650R', category: 'Naked / Sport', cc: 650),
    PopularMotorcycle(brand: 'Honda', model: 'CB 750 Hornet', category: 'Naked / Sport', cc: 750),
    PopularMotorcycle(brand: 'Honda', model: 'NC 750X', category: 'Trail / Adventure', cc: 750),
    PopularMotorcycle(brand: 'Honda', model: 'XL 750 Transalp', category: 'Trail / Adventure', cc: 750),
    PopularMotorcycle(brand: 'Honda', model: 'CB 1000R', category: 'Naked / Sport', cc: 1000),
    PopularMotorcycle(brand: 'Honda', model: 'CB 1000 Hornet', category: 'Naked / Sport', cc: 1000),
    PopularMotorcycle(brand: 'Honda', model: 'CBR 1000RR-R Fireblade', category: 'Naked / Sport', cc: 1000),
    PopularMotorcycle(brand: 'Honda', model: 'CRF 1100L Africa Twin', category: 'Trail / Adventure', cc: 1100),
    PopularMotorcycle(brand: 'Honda', model: 'GL 1800 Gold Wing', category: 'Touring', cc: 1800),

    // Yamaha
    PopularMotorcycle(brand: 'Yamaha', model: 'Factor 125i', category: 'Street', cc: 125),
    PopularMotorcycle(brand: 'Yamaha', model: 'Factor DX', category: 'Street', cc: 150),
    PopularMotorcycle(brand: 'Yamaha', model: 'Fazer 150', category: 'Street', cc: 150),
    PopularMotorcycle(brand: 'Yamaha', model: 'FZ15 Fazer', category: 'Street', cc: 150),
    PopularMotorcycle(brand: 'Yamaha', model: "NEO'S Connected", category: 'Elétrica', cc: 0),
    PopularMotorcycle(brand: 'Yamaha', model: 'Neo 125', category: 'CUB / Scooter', cc: 125),
    PopularMotorcycle(brand: 'Yamaha', model: 'Fluo 125 ABS', category: 'CUB / Scooter', cc: 125),
    PopularMotorcycle(brand: 'Yamaha', model: 'Fluo ABS Hybrid Connected', category: 'CUB / Scooter', cc: 125),
    PopularMotorcycle(brand: 'Yamaha', model: 'NMAX 160 Connected', category: 'CUB / Scooter', cc: 160),
    PopularMotorcycle(brand: 'Yamaha', model: 'Aerox 160 Connected', category: 'CUB / Scooter', cc: 160),
    PopularMotorcycle(brand: 'Yamaha', model: 'XMAX 250 Connected', category: 'CUB / Scooter', cc: 250),
    PopularMotorcycle(brand: 'Yamaha', model: 'XMAX 300 Connected', category: 'CUB / Scooter', cc: 300),
    PopularMotorcycle(brand: 'Yamaha', model: 'Crosser 150', category: 'Trail / Adventure', cc: 150),
    PopularMotorcycle(brand: 'Yamaha', model: 'XTZ 250 Lander', category: 'Trail / Adventure', cc: 250),
    PopularMotorcycle(brand: 'Yamaha', model: 'Ténéré 700', category: 'Trail / Adventure', cc: 700),
    PopularMotorcycle(brand: 'Yamaha', model: 'YZF-R15', category: 'Naked / Sport', cc: 155),
    PopularMotorcycle(brand: 'Yamaha', model: 'YZF-R3', category: 'Naked / Sport', cc: 321),
    PopularMotorcycle(brand: 'Yamaha', model: 'YZF-R7', category: 'Naked / Sport', cc: 689),
    PopularMotorcycle(brand: 'Yamaha', model: 'MT-03', category: 'Naked / Sport', cc: 321),
    PopularMotorcycle(brand: 'Yamaha', model: 'MT-07', category: 'Naked / Sport', cc: 689),
    PopularMotorcycle(brand: 'Yamaha', model: 'MT-09', category: 'Naked / Sport', cc: 890),
    PopularMotorcycle(brand: 'Yamaha', model: 'Tracer 900 GT', category: 'Touring', cc: 890),

    // Mottu / TVS
    PopularMotorcycle(brand: 'Mottu', model: 'Mottu-e', category: 'Elétrica', cc: 0),
    PopularMotorcycle(brand: 'Mottu', model: 'TVS Raider 125', category: 'Street', cc: 125),
    PopularMotorcycle(brand: 'Mottu', model: 'TVS NTorq 125', category: 'CUB / Scooter', cc: 125),
    PopularMotorcycle(brand: 'Mottu', model: 'TVS Apache RTR 160 4V', category: 'Street', cc: 160),
    PopularMotorcycle(brand: 'Mottu', model: 'TVS Apache RTR 200 4V', category: 'Street', cc: 200),

    // Shineray
    PopularMotorcycle(brand: 'Shineray', model: 'Jet 50s', category: 'CUB / Scooter', cc: 50),
    PopularMotorcycle(brand: 'Shineray', model: 'Phoenix 50 EFI', category: 'CUB / Scooter', cc: 50),
    PopularMotorcycle(brand: 'Shineray', model: 'Jet 125SS', category: 'CUB / Scooter', cc: 125),
    PopularMotorcycle(brand: 'Shineray', model: 'Rio 125 EFI', category: 'CUB / Scooter', cc: 125),
    PopularMotorcycle(brand: 'Shineray', model: 'Worker 125', category: 'Street', cc: 125),
    PopularMotorcycle(brand: 'Shineray', model: 'Free 150 EFI', category: 'Street', cc: 150),
    PopularMotorcycle(brand: 'Shineray', model: 'JEF 150s EFI', category: 'Street', cc: 150),
    PopularMotorcycle(brand: 'Shineray', model: 'JEF 170', category: 'Street', cc: 170),
    PopularMotorcycle(brand: 'Shineray', model: 'Urban 150 EFI', category: 'CUB / Scooter', cc: 150),
    PopularMotorcycle(brand: 'Shineray', model: 'SHI 175 EFI', category: 'Trail / Adventure', cc: 175),
    PopularMotorcycle(brand: 'Shineray', model: 'SHI 250F', category: 'Trail / Adventure', cc: 250),
    PopularMotorcycle(brand: 'Shineray', model: 'Iron 250', category: 'Custom / Clássica', cc: 250),
    PopularMotorcycle(brand: 'Shineray', model: 'Denver 250', category: 'Custom / Clássica', cc: 250),
    PopularMotorcycle(brand: 'Shineray', model: 'Titanium 250', category: 'Custom / Clássica', cc: 250),
    PopularMotorcycle(brand: 'Shineray', model: 'SHE-S', category: 'Elétrica', cc: 0),
    PopularMotorcycle(brand: 'Shineray', model: 'SE1', category: 'Elétrica', cc: 0),
    PopularMotorcycle(brand: 'Shineray', model: 'SE2 Retro', category: 'Elétrica', cc: 0),
    PopularMotorcycle(brand: 'Shineray', model: 'PT2 / PT3 / PT4', category: 'Elétrica', cc: 0),

    // Bajaj
    PopularMotorcycle(brand: 'Bajaj', model: 'Pulsar N150', category: 'Street', cc: 150),
    PopularMotorcycle(brand: 'Bajaj', model: 'Dominar NS160', category: 'Street', cc: 160),
    PopularMotorcycle(brand: 'Bajaj', model: 'Dominar NS200', category: 'Street', cc: 200),
    PopularMotorcycle(brand: 'Bajaj', model: 'Dominar 250', category: 'Street', cc: 250),
    PopularMotorcycle(brand: 'Bajaj', model: 'Dominar 400', category: 'Naked / Sport', cc: 373),
    PopularMotorcycle(brand: 'Bajaj', model: 'Dominar NS400Z', category: 'Naked / Sport', cc: 373),

    // Royal Enfield
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Hunter 350', category: 'Custom / Clássica', cc: 350),
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Meteor 350', category: 'Custom / Clássica', cc: 350),
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Classic 350', category: 'Custom / Clássica', cc: 350),
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Goan Classic 350', category: 'Custom / Clássica', cc: 350),
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Himalayan 411', category: 'Trail / Adventure', cc: 411),
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Scram 411', category: 'Trail / Adventure', cc: 411),
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Himalayan 450', category: 'Trail / Adventure', cc: 452),
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Guerrilla 450', category: 'Street', cc: 452),
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Interceptor 650', category: 'Custom / Clássica', cc: 648),
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Continental GT 650', category: 'Custom / Clássica', cc: 648),
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Super Meteor 650', category: 'Custom / Clássica', cc: 648),
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Shotgun 650', category: 'Custom / Clássica', cc: 648),
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Bear 650', category: 'Custom / Clássica', cc: 648),
    PopularMotorcycle(brand: 'Royal Enfield', model: 'Classic 650', category: 'Custom / Clássica', cc: 648),

    // Haojue
    PopularMotorcycle(brand: 'Haojue', model: 'Lindy 125', category: 'CUB / Scooter', cc: 125),
    PopularMotorcycle(brand: 'Haojue', model: 'VR 150', category: 'CUB / Scooter', cc: 150),
    PopularMotorcycle(brand: 'Haojue', model: 'DK 150', category: 'Street', cc: 150),
    PopularMotorcycle(brand: 'Haojue', model: 'DK 160', category: 'Street', cc: 160),
    PopularMotorcycle(brand: 'Haojue', model: 'DR 160', category: 'Street', cc: 160),
    PopularMotorcycle(brand: 'Haojue', model: 'DL 160', category: 'Trail / Adventure', cc: 160),
    PopularMotorcycle(brand: 'Haojue', model: 'NK 150', category: 'Trail / Adventure', cc: 150),
    PopularMotorcycle(brand: 'Haojue', model: 'Chopper Road 150', category: 'Custom / Clássica', cc: 150),
    PopularMotorcycle(brand: 'Haojue', model: 'Master Ride 150', category: 'Custom / Clássica', cc: 150),
    PopularMotorcycle(brand: 'Haojue', model: 'Burgman 125', category: 'CUB / Scooter', cc: 125),

    // Suzuki
    PopularMotorcycle(brand: 'Suzuki', model: 'V-Strom 650XT', category: 'Trail / Adventure', cc: 645),
    PopularMotorcycle(brand: 'Suzuki', model: 'GSX-8S', category: 'Naked / Sport', cc: 776),
    PopularMotorcycle(brand: 'Suzuki', model: 'GSX-8R', category: 'Naked / Sport', cc: 776),
    PopularMotorcycle(brand: 'Suzuki', model: 'V-Strom 800DE', category: 'Trail / Adventure', cc: 776),
    PopularMotorcycle(brand: 'Suzuki', model: 'GSX-S750', category: 'Naked / Sport', cc: 750),
    PopularMotorcycle(brand: 'Suzuki', model: 'GSX-S1000', category: 'Naked / Sport', cc: 999),
    PopularMotorcycle(brand: 'Suzuki', model: 'GSX-S1000GT', category: 'Touring', cc: 999),
    PopularMotorcycle(brand: 'Suzuki', model: 'GSX-S1000GX', category: 'Trail / Adventure', cc: 999),
    PopularMotorcycle(brand: 'Suzuki', model: 'V-Strom 1050', category: 'Trail / Adventure', cc: 1037),
    PopularMotorcycle(brand: 'Suzuki', model: 'Hayabusa GSX-1300R', category: 'Naked / Sport', cc: 1340),

    // Dafra
    PopularMotorcycle(brand: 'Dafra', model: 'Cruisym 150', category: 'CUB / Scooter', cc: 150),
    PopularMotorcycle(brand: 'Dafra', model: 'NH 190', category: 'Trail / Adventure', cc: 183),
    PopularMotorcycle(brand: 'Dafra', model: 'Apache RTR 200', category: 'Street', cc: 198),
    PopularMotorcycle(brand: 'Dafra', model: 'Citycom HD 300', category: 'CUB / Scooter', cc: 278),
    PopularMotorcycle(brand: 'Dafra', model: 'Cruisym 300', category: 'CUB / Scooter', cc: 278),
    PopularMotorcycle(brand: 'Dafra', model: 'NH 300', category: 'Trail / Adventure', cc: 278),
    PopularMotorcycle(brand: 'Dafra', model: 'Maxsym 400i', category: 'CUB / Scooter', cc: 399),

    // BMW Motorrad
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'G 310 R', category: 'Naked / Sport', cc: 313),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'G 310 GS', category: 'Trail / Adventure', cc: 313),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'C 400 X', category: 'CUB / Scooter', cc: 350),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'F 750 GS', category: 'Trail / Adventure', cc: 853),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'F 800 GS', category: 'Trail / Adventure', cc: 895),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'F 850 GS', category: 'Trail / Adventure', cc: 853),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'F 900 R', category: 'Naked / Sport', cc: 895),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'F 900 GS', category: 'Trail / Adventure', cc: 895),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'F 900 GS Adventure', category: 'Trail / Adventure', cc: 895),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'S 1000 RR', category: 'Naked / Sport', cc: 999),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'S 1000 R', category: 'Naked / Sport', cc: 999),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'S 1000 XR', category: 'Touring', cc: 999),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'R 1250 GS', category: 'Trail / Adventure', cc: 1254),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'R 1300 GS', category: 'Trail / Adventure', cc: 1300),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'R 1300 GS Adventure', category: 'Trail / Adventure', cc: 1300),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'R 18', category: 'Custom / Clássica', cc: 1802),
    PopularMotorcycle(brand: 'BMW Motorrad', model: 'K 1600 GTL', category: 'Touring', cc: 1649),

    // Triumph
    PopularMotorcycle(brand: 'Triumph', model: 'Speed 400', category: 'Custom / Clássica', cc: 398),
    PopularMotorcycle(brand: 'Triumph', model: 'Scrambler 400 X', category: 'Trail / Adventure', cc: 398),
    PopularMotorcycle(brand: 'Triumph', model: 'Scrambler 400 XC', category: 'Trail / Adventure', cc: 398),
    PopularMotorcycle(brand: 'Triumph', model: 'Thruxton 400', category: 'Custom / Clássica', cc: 398),
    PopularMotorcycle(brand: 'Triumph', model: 'Trident 660', category: 'Naked / Sport', cc: 660),
    PopularMotorcycle(brand: 'Triumph', model: 'Daytona 660', category: 'Naked / Sport', cc: 660),
    PopularMotorcycle(brand: 'Triumph', model: 'Tiger Sport 660', category: 'Touring', cc: 660),
    PopularMotorcycle(brand: 'Triumph', model: 'Street Triple 765 RS', category: 'Naked / Sport', cc: 765),
    PopularMotorcycle(brand: 'Triumph', model: 'Trident 800', category: 'Naked / Sport', cc: 798),
    PopularMotorcycle(brand: 'Triumph', model: 'Tiger Sport 800', category: 'Touring', cc: 798),
    PopularMotorcycle(brand: 'Triumph', model: 'Tiger 900', category: 'Trail / Adventure', cc: 888),
    PopularMotorcycle(brand: 'Triumph', model: 'Bonneville T100', category: 'Custom / Clássica', cc: 900),
    PopularMotorcycle(brand: 'Triumph', model: 'Speed Twin 900', category: 'Custom / Clássica', cc: 900),
    PopularMotorcycle(brand: 'Triumph', model: 'Scrambler 900', category: 'Custom / Clássica', cc: 900),
    PopularMotorcycle(brand: 'Triumph', model: 'Bonneville T120', category: 'Custom / Clássica', cc: 1200),
    PopularMotorcycle(brand: 'Triumph', model: 'Bonneville Bobber', category: 'Custom / Clássica', cc: 1200),
    PopularMotorcycle(brand: 'Triumph', model: 'Speed Twin 1200', category: 'Custom / Clássica', cc: 1200),
    PopularMotorcycle(brand: 'Triumph', model: 'Scrambler 1200', category: 'Trail / Adventure', cc: 1200),
    PopularMotorcycle(brand: 'Triumph', model: 'Tiger 1200', category: 'Trail / Adventure', cc: 1160),
    PopularMotorcycle(brand: 'Triumph', model: 'Rocket 3', category: 'Custom / Clássica', cc: 2458),

    // Kawasaki
    PopularMotorcycle(brand: 'Kawasaki', model: 'KLX 230', category: 'Trail / Adventure', cc: 233),
    PopularMotorcycle(brand: 'Kawasaki', model: 'KLX 300R', category: 'Trail / Adventure', cc: 292),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Versys-X 300', category: 'Trail / Adventure', cc: 296),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Ninja 400', category: 'Naked / Sport', cc: 399),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Z400', category: 'Naked / Sport', cc: 399),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Ninja ZX-4RR', category: 'Naked / Sport', cc: 399),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Ninja 500', category: 'Naked / Sport', cc: 451),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Z500', category: 'Naked / Sport', cc: 451),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Eliminator 500', category: 'Custom / Clássica', cc: 451),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Ninja ZX-6R', category: 'Naked / Sport', cc: 636),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Ninja 650', category: 'Naked / Sport', cc: 649),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Z650', category: 'Naked / Sport', cc: 649),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Z650RS', category: 'Custom / Clássica', cc: 649),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Versys 650', category: 'Trail / Adventure', cc: 649),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Vulcan S', category: 'Custom / Clássica', cc: 649),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Z900', category: 'Naked / Sport', cc: 948),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Z900RS', category: 'Custom / Clássica', cc: 948),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Ninja ZX-10R', category: 'Naked / Sport', cc: 998),
    PopularMotorcycle(brand: 'Kawasaki', model: 'Versys 1100', category: 'Touring', cc: 1099),

    // Zontes
    PopularMotorcycle(brand: 'Zontes', model: 'ZT 155-U', category: 'Street', cc: 155),
    PopularMotorcycle(brand: 'Zontes', model: 'R350', category: 'Naked / Sport', cc: 348),
    PopularMotorcycle(brand: 'Zontes', model: 'V350', category: 'Custom / Clássica', cc: 348),
    PopularMotorcycle(brand: 'Zontes', model: 'S350', category: 'Custom / Clássica', cc: 348),
    PopularMotorcycle(brand: 'Zontes', model: 'T350', category: 'Trail / Adventure', cc: 348),
    PopularMotorcycle(brand: 'Zontes', model: 'T350X', category: 'Trail / Adventure', cc: 348),
    PopularMotorcycle(brand: 'Zontes', model: 'GK350', category: 'Custom / Clássica', cc: 348),
    PopularMotorcycle(brand: 'Zontes', model: '350E', category: 'CUB / Scooter', cc: 348),
    PopularMotorcycle(brand: 'Zontes', model: '368G', category: 'CUB / Scooter', cc: 368),
    PopularMotorcycle(brand: 'Zontes', model: 'T501', category: 'Trail / Adventure', cc: 500),

    // Avelloz
    PopularMotorcycle(brand: 'Avelloz', model: 'AZ1', category: 'CUB / Scooter', cc: 50),
    PopularMotorcycle(brand: 'Avelloz', model: 'AZ125 Alfa', category: 'CUB / Scooter', cc: 125),
    PopularMotorcycle(brand: 'Avelloz', model: 'AZ160 Xtreme', category: 'Trail / Adventure', cc: 160),
    PopularMotorcycle(brand: 'Avelloz', model: 'AZ170 Bravo', category: 'Street', cc: 170),

    // Ducati
    PopularMotorcycle(brand: 'Ducati', model: 'Scrambler Icon', category: 'Custom / Clássica', cc: 803),
    PopularMotorcycle(brand: 'Ducati', model: 'Monster', category: 'Naked / Sport', cc: 937),
    PopularMotorcycle(brand: 'Ducati', model: 'DesertX', category: 'Trail / Adventure', cc: 937),
    PopularMotorcycle(brand: 'Ducati', model: 'Hypermotard 950', category: 'Naked / Sport', cc: 937),
    PopularMotorcycle(brand: 'Ducati', model: 'Streetfighter V2', category: 'Naked / Sport', cc: 890),
    PopularMotorcycle(brand: 'Ducati', model: 'Panigale V2', category: 'Naked / Sport', cc: 955),
    PopularMotorcycle(brand: 'Ducati', model: 'Panigale V4', category: 'Naked / Sport', cc: 1103),
    PopularMotorcycle(brand: 'Ducati', model: 'Streetfighter V4', category: 'Naked / Sport', cc: 1103),
    PopularMotorcycle(brand: 'Ducati', model: 'Diavel V4', category: 'Custom / Clássica', cc: 1158),
    PopularMotorcycle(brand: 'Ducati', model: 'Multistrada V4', category: 'Trail / Adventure', cc: 1158),

    // Harley-Davidson
    PopularMotorcycle(brand: 'Harley-Davidson', model: 'Nightster', category: 'Custom / Clássica', cc: 975),
    PopularMotorcycle(brand: 'Harley-Davidson', model: 'Sportster S', category: 'Custom / Clássica', cc: 1252),
    PopularMotorcycle(brand: 'Harley-Davidson', model: 'Pan America 1250', category: 'Trail / Adventure', cc: 1252),
    PopularMotorcycle(brand: 'Harley-Davidson', model: 'Fat Boy 117', category: 'Custom / Clássica', cc: 1923),
    PopularMotorcycle(brand: 'Harley-Davidson', model: 'Breakout 117', category: 'Custom / Clássica', cc: 1923),
    PopularMotorcycle(brand: 'Harley-Davidson', model: 'Heritage Classic', category: 'Custom / Clássica', cc: 1923),
    PopularMotorcycle(brand: 'Harley-Davidson', model: 'Low Rider S / ST', category: 'Custom / Clássica', cc: 1923),
    PopularMotorcycle(brand: 'Harley-Davidson', model: 'Street Glide', category: 'Touring', cc: 1923),
    PopularMotorcycle(brand: 'Harley-Davidson', model: 'Road Glide', category: 'Touring', cc: 1923),

    // KTM
    PopularMotorcycle(brand: 'KTM', model: '200 Duke', category: 'Naked / Sport', cc: 200),
    PopularMotorcycle(brand: 'KTM', model: '390 Duke', category: 'Naked / Sport', cc: 399),
    PopularMotorcycle(brand: 'KTM', model: '390 Adventure', category: 'Trail / Adventure', cc: 399),
    PopularMotorcycle(brand: 'KTM', model: '250 SX-F', category: 'Trail / Adventure', cc: 250),
    PopularMotorcycle(brand: 'KTM', model: '300 EXC', category: 'Trail / Adventure', cc: 293),
    PopularMotorcycle(brand: 'KTM', model: '350 EXC-F', category: 'Trail / Adventure', cc: 350),
    PopularMotorcycle(brand: 'KTM', model: '450 SX-F', category: 'Trail / Adventure', cc: 450),
    PopularMotorcycle(brand: 'KTM', model: '890 Adventure', category: 'Trail / Adventure', cc: 889),
    PopularMotorcycle(brand: 'KTM', model: '990 Duke', category: 'Naked / Sport', cc: 947),

    // CFMoto
    PopularMotorcycle(brand: 'CFMoto', model: '450 CL-C', category: 'Custom / Clássica', cc: 449),
    PopularMotorcycle(brand: 'CFMoto', model: '450 CL-C Bobber', category: 'Custom / Clássica', cc: 449),
    PopularMotorcycle(brand: 'CFMoto', model: 'Ibex 450', category: 'Trail / Adventure', cc: 449),
    PopularMotorcycle(brand: 'CFMoto', model: 'Ibex 700', category: 'Trail / Adventure', cc: 693),

    // MXF
    PopularMotorcycle(brand: 'MXF', model: '125 TS', category: 'Trail / Adventure', cc: 125),
    PopularMotorcycle(brand: 'MXF', model: '250 RX', category: 'Trail / Adventure', cc: 250),
    PopularMotorcycle(brand: 'MXF', model: '250 TSX', category: 'Trail / Adventure', cc: 250),
    PopularMotorcycle(brand: 'MXF', model: '300 TSX', category: 'Trail / Adventure', cc: 300),

    // Voltz
    PopularMotorcycle(brand: 'Voltz', model: 'EV1 Sport', category: 'Elétrica', cc: 0),
    PopularMotorcycle(brand: 'Voltz', model: 'EVS', category: 'Elétrica', cc: 0),
    PopularMotorcycle(brand: 'Voltz', model: 'EVS Work', category: 'Elétrica', cc: 0),

    // Watts
    PopularMotorcycle(brand: 'Watts', model: 'W125', category: 'Elétrica', cc: 0),
    PopularMotorcycle(brand: 'Watts', model: 'W125 Dual', category: 'Elétrica', cc: 0),
    PopularMotorcycle(brand: 'Watts', model: 'W160S', category: 'Elétrica', cc: 0),
  ];

  static final List<String> brands = (() {
    final seen = <String>{};
    final ordered = <String>[];
    for (final item in items) {
      if (seen.add(item.brand)) ordered.add(item.brand);
    }
    return ordered;
  })();

  static const categories = <String>[
    'Street',
    'CUB / Scooter',
    'Trail / Adventure',
    'Naked / Sport',
    'Custom / Clássica',
    'Touring',
    'Elétrica',
  ];

  static PopularMotorcycle? find(String brand, String model) {
    final b = brand.trim().toLowerCase();
    final m = model.trim().toLowerCase();
    for (final bike in items) {
      if (bike.brand.toLowerCase() == b && bike.model.toLowerCase() == m) {
        return bike;
      }
    }
    return null;
  }

  static List<PopularMotorcycle> search({
    String query = '',
    String brand = 'Todas',
  }) {
    final q = query.trim().toLowerCase();
    return items.where((bike) {
      if (brand == 'Mais populares') {
        if (!bike.isPopular) return false;
      } else if (brand != 'Todas') {
        if (bike.brand != brand) return false;
      }
      if (q.isEmpty) return true;
      return bike.fullName.toLowerCase().contains(q) ||
          bike.category.toLowerCase().contains(q) ||
          bike.ccLabel.toLowerCase().contains(q);
    }).toList();
  }
}
