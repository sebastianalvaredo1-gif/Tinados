import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kPrimary = Color(0xFF3930C4);
const kFont = 'Barlow';
const kFixedTitle = 'SIN VALIDEZ LEGAL';
const kDefaultName = 'Ejemplo maqueta';
const kDefaultValue = 'Ejemplo';
const kDefaultDocLabel = 'Maqueta';
const kDefaultLicLabel = 'Licencia Nacional de Conducir';

/// Campos de la pantalla de detalle: [clave, título].
const kFields = <List<String>>[
  ['dni', 'DNI'],
  ['tramite', 'Número de trámite'],
  ['emision', 'Fecha de emisión'],
  ['vencimiento', 'Fecha de vencimiento'],
  ['nombre', 'Nombre'],
  ['apellido', 'Apellido'],
  ['sexo', 'Sexo'],
  ['nacimiento', 'Fecha de nacimiento'],
  ['nacionalidad', 'Nacionalidad'],
  ['lugar', 'Lugar de nacimiento'],
  ['direccion', 'Dirección'],
];

/// Los textos son libres; solo se usa el valor por defecto si quedan vacíos.
String ensureMaqueta(String text, String fallback) {
  final s = text.trim();
  return s.isEmpty ? fallback : s;
}

String two(int n) => n.toString().padLeft(2, '0');

String formatNow(DateTime d) =>
    '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)} hs';

/// Navegación instantánea: abre y cierra sin animación ni demora.
Route<T> instantRoute<T>(WidgetBuilder builder) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
  );
}

class AppStore extends ChangeNotifier {
  String name = kDefaultName;
  String docLabel = kDefaultDocLabel;
  String licLabel = kDefaultLicLabel;
  String? frontPath;
  String? backPath;
  String? detailPhoto;
  String? licenseFront;
  String? licenseBack;
  final Map<String, String> fields = {
    for (final f in kFields) f[0]: kDefaultValue,
  };

  String field(String key) {
    final v = (fields[key] ?? '').trim();
    return v.isEmpty ? kDefaultValue : v;
  }

  String get displayName => ensureMaqueta(name, kDefaultName);
  String get displayDocLabel => ensureMaqueta(docLabel, kDefaultDocLabel);
  String get displayLicLabel => ensureMaqueta(licLabel, kDefaultLicLabel);

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    name = p.getString('name') ?? kDefaultName;
    docLabel = p.getString('doclabel') ?? kDefaultDocLabel;
    licLabel = p.getString('liclabel') ?? kDefaultLicLabel;
    frontPath = _existing(p.getString('front'));
    backPath = _existing(p.getString('back'));
    detailPhoto = _existing(p.getString('detail'));
    licenseFront = _existing(p.getString('lic_front'));
    licenseBack = _existing(p.getString('lic_back'));
    for (final f in kFields) {
      fields[f[0]] = p.getString('f_${f[0]}') ?? kDefaultValue;
    }
  }

  String? _existing(String? path) =>
      (path != null && File(path).existsSync()) ? path : null;

  Future<void> _putPath(SharedPreferences p, String key, String? value) async {
    if (value == null) {
      await p.remove(key);
    } else {
      await p.setString(key, value);
    }
  }

  Future<void> save({
    required String newName,
    required String newDocLabel,
    required String newLicLabel,
    String? front,
    String? back,
    required Map<String, String> newFields,
    String? detail,
    String? licFront,
    String? licBack,
  }) async {
    name = newName;
    docLabel = newDocLabel;
    licLabel = newLicLabel;
    frontPath = front;
    backPath = back;
    detailPhoto = detail;
    licenseFront = licFront;
    licenseBack = licBack;
    fields
      ..clear()
      ..addAll(newFields);
    final p = await SharedPreferences.getInstance();
    await p.setString('name', name);
    await p.setString('doclabel', docLabel);
    await p.setString('liclabel', licLabel);
    await _putPath(p, 'front', front);
    await _putPath(p, 'back', back);
    await _putPath(p, 'detail', detail);
    await _putPath(p, 'lic_front', licFront);
    await _putPath(p, 'lic_back', licBack);
    for (final f in kFields) {
      await p.setString('f_${f[0]}', fields[f[0]] ?? kDefaultValue);
    }
    notifyListeners();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore();
  await store.load();
  runApp(MaquetaApp(store: store));
}

class MaquetaApp extends StatelessWidget {
  final AppStore store;
  const MaquetaApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'miMaqueta',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: kFont,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: StartPage(store: store),
    );
  }
}

/// Credencial: la foto se muestra limpia, sin nada encima.
class Credential extends StatelessWidget {
  final String? path;
  final Color base;
  final double radius;
  const Credential({
    super.key,
    required this.path,
    required this.base,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(color: base),
          if (path != null) Image.file(File(path!), fit: BoxFit.cover),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: kPrimary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? kPrimary : const Color(0xFF666666);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Código de barras decorativo de la maqueta: no codifica ningún dato
/// y no se puede escanear.
class _BarPainter extends CustomPainter {
  const _BarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final h = size.height;
    // Patrón de inicio.
    canvas.drawRect(Rect.fromLTWH(0, 0, 8, h), paint);
    canvas.drawRect(Rect.fromLTWH(11, 0, 2, h), paint);
    // Cuerpo: módulos decorativos con semilla fija.
    final rnd = math.Random(7);
    const rows = 12;
    const cell = 2.0;
    final cols = ((size.width - 40) / cell).floor();
    final rh = h / rows;
    for (var c = 0; c < cols; c++) {
      for (var r = 0; r < rows; r++) {
        if (rnd.nextBool()) {
          canvas.drawRect(
            Rect.fromLTWH(16 + c * cell, r * rh, cell, rh + 0.3),
            paint,
          );
        }
      }
    }
    // Patrón de cierre.
    final x = size.width;
    canvas.drawRect(Rect.fromLTWH(x - 14, 0, 2, h), paint);
    canvas.drawRect(Rect.fromLTWH(x - 10, 0, 2, h), paint);
    canvas.drawRect(Rect.fromLTWH(x - 5, 0, 1.5, h), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Ícono de credencial (dibujado, sin imágenes). Con wheel: true muestra
/// un volante en lugar de la persona (licencia de conducir).
class _IdCardIconPainter extends CustomPainter {
  final bool wheel;
  const _IdCardIconPainter({this.wheel = false});

  @override
  void paint(Canvas canvas, Size size) {
    const w = 645.0;
    const h = 460.0;
    canvas.scale(size.width / w, size.height / h);
    final stroke = Paint()
      ..color = kPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(11, 11, w - 11, h - 11),
        const Radius.circular(45),
      ),
      stroke,
    );
    if (wheel) {
      canvas.drawCircle(const Offset(182, 235), 82, stroke);
      canvas.drawCircle(const Offset(182, 235), 20, stroke);
      canvas.drawLine(const Offset(100, 235), const Offset(162, 235), stroke);
      canvas.drawLine(const Offset(202, 235), const Offset(264, 235), stroke);
      canvas.drawLine(const Offset(182, 255), const Offset(182, 317), stroke);
    } else {
      canvas.drawCircle(const Offset(182, 175), 57, stroke);
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(181.5, 341), radius: 90),
        math.pi,
        math.pi,
        false,
        stroke,
      );
    }
    final line = Paint()
      ..color = kPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(345, 143), const Offset(468, 143), line);
    canvas.drawLine(const Offset(345, 230), const Offset(545, 230), line);
    canvas.drawLine(const Offset(345, 320), const Offset(545, 320), line);
  }

  @override
  bool shouldRepaint(covariant _IdCardIconPainter oldDelegate) =>
      oldDelegate.wheel != wheel;
}

/// Ícono de turno (ticket con número), dibujado a mano.
class _TicketIconPainter extends CustomPainter {
  final String label;
  const _TicketIconPainter({this.label = '001'});

  @override
  void paint(Canvas canvas, Size size) {
    const w = 112.0;
    const h = 187.0;
    canvas.scale(size.width / w, size.height / h);
    final stroke = Paint()
      ..color = kPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(6, 6)
      ..lineTo(6, 128)
      ..cubicTo(6, 160, 30, 178, 56, 181)
      ..cubicTo(82, 178, 106, 160, 106, 128)
      ..lineTo(106, 6)
      ..lineTo(84, 6)
      ..cubicTo(84, 40, 72, 58, 56, 58)
      ..cubicTo(40, 58, 28, 40, 28, 6)
      ..close();
    canvas.drawPath(path, stroke);
    canvas.drawLine(const Offset(22, 78), const Offset(90, 78), stroke);
    canvas.drawLine(const Offset(22, 124), const Offset(90, 124), stroke);
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: kFont,
          fontSize: label.length > 2 ? 36 : 40,
          fontWeight: FontWeight.w700,
          color: kPrimary,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((w - tp.width) / 2, 101 - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _TicketIconPainter oldDelegate) =>
      oldDelegate.label != label;
}

/// Ícono de la tarjeta verde: credencial con tilde, dibujado a mano.
class _CredCheckIconPainter extends CustomPainter {
  const _CredCheckIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const w = 150.0;
    const h = 140.0;
    canvas.scale(size.width / w, size.height / h);
    const ink = Color(0xFF1B2A5E);
    final fill = Paint()..color = Colors.white;
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final card = RRect.fromRectAndRadius(
      const Rect.fromLTRB(3, 40, 147, 137),
      const Radius.circular(9),
    );
    canvas.drawRRect(card, fill);
    canvas.drawRRect(card, line);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(14, 56, 50, 92),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFCDE9DB),
    );
    canvas.drawCircle(const Offset(32, 69), 7, line);
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(32, 92), radius: 11),
      math.pi,
      math.pi,
      false,
      line,
    );
    canvas.drawLine(const Offset(64, 70), const Offset(132, 70), line);
    canvas.drawLine(const Offset(64, 86), const Offset(132, 86), line);
    // Insignia verde con tilde.
    final green = Paint()..color = const Color(0xFF1E9E45);
    canvas.drawCircle(const Offset(102, 20), 19, green);
    final tail = Path()
      ..moveTo(95, 36)
      ..lineTo(102, 46)
      ..lineTo(109, 36)
      ..close();
    canvas.drawPath(tail, green);
    final check = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final tick = Path()
      ..moveTo(92, 20)
      ..lineTo(99, 27)
      ..lineTo(113, 12);
    canvas.drawPath(tick, check);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Ícono de "Cobros": recuadro con el signo $.
class _DollarBoxIcon extends StatelessWidget {
  const _DollarBoxIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: kPrimary, width: 2.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        '\$',
        style: TextStyle(
          color: kPrimary,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          height: 1.0,
        ),
      ),
    );
  }
}

/// Foto de perfil redonda con insignia de verificación.
class _ProfileAvatar extends StatelessWidget {
  final String? photo;
  const _ProfileAvatar({required this.photo});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 38,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipOval(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: Colors.black),
                  if (photo != null) Image.file(File(photo!), fit: BoxFit.cover),
                ],
              ),
            ),
          ),
          Positioned(
            left: -5,
            bottom: -3,
            child: Container(
              width: 15,
              height: 15,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, size: 11, color: Color(0xFF5B8FD6)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra inferior compartida. Tocar "Tina" 4 veces abre el menú oculto.
class MaquetaBottomBar extends StatefulWidget {
  final AppStore store;
  const MaquetaBottomBar({super.key, required this.store});

  @override
  State<MaquetaBottomBar> createState() => _MaquetaBottomBarState();
}

class _MaquetaBottomBarState extends State<MaquetaBottomBar> {
  int _taps = 0;
  Timer? _tapTimer;

  @override
  void dispose() {
    _tapTimer?.cancel();
    super.dispose();
  }

  void _onTina() {
    _taps++;
    _tapTimer?.cancel();
    _tapTimer = Timer(const Duration(seconds: 2), () => _taps = 0);
    if (_taps >= 4) {
      _taps = 0;
      _tapTimer?.cancel();
      Navigator.of(context).push(
        instantRoute((_) => AdminPage(store: widget.store)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE0E0E0))),
      ),
      child: SafeArea(
        child: Row(
          children: [
            _NavItem(
              icon: Icons.home,
              label: 'Inicio',
              selected: true,
              onTap: () {},
            ),
            _NavItem(
              icon: Icons.article,
              label: 'Novedades',
              onTap: () {},
            ),
            _NavItem(
              icon: Icons.phone_in_talk,
              label: 'Teléfonos',
              onTap: () {},
            ),
            _NavItem(
              icon: Icons.face,
              label: 'Tina',
              onTap: _onTina,
            ),
          ],
        ),
      ),
    );
  }
}

/// Pantalla de inicio de la maqueta (miMaqueta).
class StartPage extends StatelessWidget {
  final AppStore store;
  const StartPage({super.key, required this.store});

  Widget _tile(Widget icon, String label, {VoidCallback? onTap}) {
    return Expanded(
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Column(
              children: [
                const SizedBox(height: 17),
                SizedBox(height: 38, child: Center(child: icon)),
                const SizedBox(height: 11),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tilesRow(List<Widget> tiles) {
    final children = <Widget>[];
    for (var i = 0; i < tiles.length; i++) {
      if (i > 0) children.add(const SizedBox(width: 10));
      children.add(tiles[i]);
    }
    return Padding(
      padding: const EdgeInsets.only(left: 17, right: 27),
      child: Row(children: children),
    );
  }

  Widget _turnCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Container(
        height: 105,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2E000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 27),
            const SizedBox(
              width: 43,
              height: 71,
              child: CustomPaint(painter: _TicketIconPainter()),
            ),
            const SizedBox(width: 29),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'No tenés turnos programados',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 20, height: 1.2),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: 126,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: kPrimary,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Text(
                      'Sacá turno',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        height: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
          ],
        ),
      ),
    );
  }

  Widget _greenCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17),
      child: Container(
        height: 116,
        decoration: BoxDecoration(
          color: const Color(0xFFCBE9DB),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            const SizedBox(width: 32),
            const Expanded(
              child: Text(
                '¡Todas tus credenciales están al día!',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ),
            const SizedBox(width: 12),
            const SizedBox(
              width: 56,
              height: 52,
              child: CustomPaint(painter: _CredCheckIconPainter()),
            ),
            const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }

  Widget _holidayCard(double width) {
    return Container(
      width: width,
      height: 140,
      margin: const EdgeInsets.only(right: 17),
      decoration: BoxDecoration(
        color: const Color(0xFFAECCE8),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const SizedBox(width: 18),
          const Icon(Icons.edit_calendar_outlined, size: 70, color: kPrimary),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Próximo feriado',
                  style: TextStyle(fontSize: 18, height: 1.35),
                ),
                Text(
                  '25 de diciembre',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                Text(
                  '25 de diciembre. Navidad.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 19, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _noticeCard(double width) {
    return Container(
      width: width,
      height: 140,
      margin: const EdgeInsets.only(right: 17),
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: const Color(0xFFF0C8D0),
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Maqueta educativa',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
          Text(
            'Sin validez legal',
            style: TextStyle(fontSize: 19, height: 1.35),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final mq = MediaQuery.of(context);
        final top = mq.padding.top;
        final cardW = mq.size.width - 63;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: Colors.white,
            body: SingleChildScrollView(
              child: Stack(
                children: [
                  Container(height: top + 124, color: kPrimary),
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: top + 9),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 17),
                          child: SizedBox(
                            height: 38,
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 25,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      for (var i = 0; i < 3; i++) ...[
                                        if (i > 0) const SizedBox(height: 8),
                                        Container(
                                          height: 1.6,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Center(
                                    child: RichText(
                                      text: const TextSpan(
                                        style: TextStyle(
                                          fontFamily: kFont,
                                          fontSize: 31,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                          height: 1.1,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: 'mi',
                                            style: TextStyle(
                                              color: Color(0xFF7FAFE6),
                                            ),
                                          ),
                                          TextSpan(text: 'Maqueta'),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                _ProfileAvatar(photo: store.detailPhoto),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 26,
                          child: Center(
                            child: Text(
                              '¡Hola, ${store.displayName}!',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        _turnCard(),
                        const SizedBox(height: 22),
                        _greenCard(),
                        const SizedBox(height: 26),
                        const Padding(
                          padding: EdgeInsets.only(left: 17),
                          child: Text(
                            '¿Qué necesitás hoy?',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        _tilesRow([
                          _tile(
                            const SizedBox(
                              width: 38,
                              height: 27,
                              child: CustomPaint(painter: _IdCardIconPainter()),
                            ),
                            'Documentos',
                            onTap: () => Navigator.of(context).push(
                              instantRoute((_) => DocumentsPage(store: store)),
                            ),
                          ),
                          _tile(
                            const Icon(Icons.directions_car_outlined,
                                color: kPrimary, size: 38),
                            'Vehículos',
                          ),
                          _tile(
                            const Icon(Icons.work_outline,
                                color: kPrimary, size: 38),
                            'Trabajo',
                          ),
                          _tile(
                            const Icon(Icons.favorite_border,
                                color: kPrimary, size: 38),
                            'Salud',
                          ),
                        ]),
                        const SizedBox(height: 17),
                        _tilesRow([
                          _tile(const _DollarBoxIcon(), 'Cobros'),
                          _tile(
                            const Icon(Icons.description_outlined,
                                color: kPrimary, size: 38),
                            'Trámites',
                          ),
                          _tile(
                            const SizedBox(
                              width: 26,
                              height: 43,
                              child: CustomPaint(
                                painter: _TicketIconPainter(label: '01'),
                              ),
                            ),
                            'Turnos',
                          ),
                          _tile(
                            const Icon(Icons.people_outline,
                                color: kPrimary, size: 38),
                            'Hijos',
                          ),
                        ]),
                        const SizedBox(height: 42),
                        SizedBox(
                          height: 140,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.only(left: 17),
                            children: [
                              _holidayCard(cardW),
                              _noticeCard(cardW),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: MaquetaBottomBar(store: store),
          ),
        );
      },
    );
  }
}

/// Pantalla "Documentos": lista de credenciales.
class DocumentsPage extends StatelessWidget {
  final AppStore store;
  const DocumentsPage({super.key, required this.store});

  Widget _docCard({
    required Widget icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: 3,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              icon,
              const SizedBox(width: 18),
              Container(
                width: 1,
                height: 51,
                color: const Color(0xFFCCCCCC),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down,
                color: Color(0xFF555555),
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: kPrimary,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            titleSpacing: 0,
            title: const Text(
              'Documentos',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {},
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _docCard(
                icon: const SizedBox(
                  width: 41,
                  height: 29,
                  child: CustomPaint(painter: _IdCardIconPainter()),
                ),
                label: store.displayDocLabel,
                onTap: () => Navigator.of(context).push(
                  instantRoute((_) => HomePage(store: store)),
                ),
              ),
              const SizedBox(height: 16),
              _docCard(
                icon: const SizedBox(
                  width: 41,
                  height: 29,
                  child: CustomPaint(painter: _IdCardIconPainter(wheel: true)),
                ),
                label: store.displayLicLabel,
                onTap: () => Navigator.of(context).push(
                  instantRoute((_) => DriverLicensePage(store: store)),
                ),
              ),
            ],
          ),
          bottomNavigationBar: MaquetaBottomBar(store: store),
        );
      },
    );
  }
}

class HomePage extends StatefulWidget {
  final AppStore store;
  const HomePage({super.key, required this.store});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageController _pages = PageController();
  int _page = 0;
  late String _lastUpdate;
  @override
  void initState() {
    super.initState();
    _lastUpdate = formatNow(DateTime.now());
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _refresh() => setState(() => _lastUpdate = formatNow(DateTime.now()));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: kPrimary,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            titleSpacing: 0,
            title: Text(
              kFixedTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _refresh,
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Card(
              color: Colors.white,
              elevation: 3,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 14),
                    child: Text(
                      store.displayName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: AspectRatio(
                      aspectRatio: 1.6,
                      child: PageView(
                        controller: _pages,
                        onPageChanged: (i) => setState(() => _page = i),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(2),
                            child: Credential(
                              path: store.frontPath,
                              base: Colors.black,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(2),
                            child: Credential(
                              path: store.backPath,
                              base: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < 2; i++)
                        Container(
                          width: 11,
                          height: 11,
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == _page ? kPrimary : Colors.grey,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'Última actualización $_lastUpdate',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 17),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Divider(height: 1),
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        _ActionButton(
                          icon: Icons.visibility_outlined,
                          label: 'Ver detalle',
                          onTap: () => Navigator.of(context).push(
                            instantRoute((_) => DetailPage(store: store)),
                          ),
                        ),
                        const VerticalDivider(width: 1),
                        _ActionButton(
                          icon: Icons.close,
                          label: 'Desactivar DNI',
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Theme(
                    data: Theme.of(context)
                        .copyWith(dividerColor: Colors.transparent),
                    child: const ExpansionTile(
                      leading: Icon(Icons.qr_code_2, color: kPrimary, size: 30),
                      title: Text(
                        'Verifica código QR',
                        style: TextStyle(fontSize: 18),
                      ),
                      childrenPadding: EdgeInsets.fromLTRB(18, 0, 18, 16),
                      expandedAlignment: Alignment.centerLeft,
                      children: [
                        Text(
                          'Código QR no disponible en este momento, los servidores están en mantenimiento',
                          style: TextStyle(fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: MaquetaBottomBar(store: store),
        );
      },
    );
  }
}

/// Pantalla de detalle: títulos fijos, valores editables desde el menú oculto.
class DetailPage extends StatelessWidget {
  final AppStore store;
  const DetailPage({super.key, required this.store});

  Widget _item(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 18, color: Color(0xFF6B6B6B)),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _pair(String k1, String l1, String k2, String l2) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _item(l1, store.field(k1))),
        const SizedBox(width: 12),
        Expanded(child: _item(l2, store.field(k2))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = {for (final f in kFields) f[0]: f[1]};
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: const Text(
          kFixedTitle,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            color: Colors.white,
            elevation: 3,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                const SizedBox(height: 35),
                SizedBox(
                  width: 72,
                  height: 72,
                  child: ClipOval(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(color: Colors.black),
                        if (store.detailPhoto != null)
                          Image.file(File(store.detailPhoto!),
                              fit: BoxFit.cover),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 35),
                const SizedBox(
                  width: 158,
                  height: 33,
                  child: CustomPaint(painter: _BarPainter()),
                ),
                const SizedBox(height: 36),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      _pair('dni', labels['dni']!, 'tramite',
                          labels['tramite']!),
                      _pair('emision', labels['emision']!, 'vencimiento',
                          labels['vencimiento']!),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 36, 28, 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final k in [
                          'nombre',
                          'apellido',
                          'sexo',
                          'nacimiento',
                          'nacionalidad',
                          'lugar',
                          'direccion',
                        ])
                          _item(labels[k]!, store.field(k)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Licencia de conducir en horizontal: frente y dorso con foto intercambiable.
class DriverLicensePage extends StatefulWidget {
  final AppStore store;
  const DriverLicensePage({super.key, required this.store});

  @override
  State<DriverLicensePage> createState() => _DriverLicensePageState();
}

class _DriverLicensePageState extends State<DriverLicensePage> {
  int _side = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  Widget _arrow(bool toBack) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shape: const CircleBorder(side: BorderSide(color: Color(0xFFD0D0D0))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => setState(() => _side = toBack ? 1 : 0),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            toBack ? Icons.chevron_right : Icons.chevron_left,
            color: const Color(0xFF555555),
            size: 28,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final front = _side == 0;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        titleSpacing: 0,
        title: Text(
          '$kFixedTitle - ${front ? 'Frente' : 'Dorso'}',
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, c) {
          var cardH = c.maxHeight - 32;
          var cardW = cardH * 1.55;
          final maxW = c.maxWidth - 160;
          if (cardW > maxW) {
            cardW = maxW;
            cardH = cardW / 1.55;
          }
          return Stack(
            children: [
              Center(
                child: Container(
                  width: cardW,
                  height: cardH,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x40000000),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Credential(
                    path: front ? store.licenseFront : store.licenseBack,
                    base: Colors.black,
                    radius: 8,
                  ),
                ),
              ),
              Positioned(
                top: 0,
                bottom: 0,
                left: front ? null : 22,
                right: front ? 22 : null,
                child: Center(child: _arrow(front)),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Menú oculto: se abre tocando 4 veces "Tina".
class AdminPage extends StatefulWidget {
  final AppStore store;
  const AdminPage({super.key, required this.store});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  late final TextEditingController _name;
  late final TextEditingController _docLabel;
  late final TextEditingController _licLabel;
  String? _front;
  String? _back;
  String? _detail;
  String? _licFront;
  String? _licBack;
  final Map<String, TextEditingController> _fields = {};

  @override
  void initState() {
    super.initState();
    for (final f in kFields) {
      _fields[f[0]] = TextEditingController(text: widget.store.fields[f[0]]);
    }
    _detail = widget.store.detailPhoto;
    _name = TextEditingController(text: widget.store.name);
    _docLabel = TextEditingController(text: widget.store.docLabel);
    _licLabel = TextEditingController(text: widget.store.licLabel);
    _licFront = widget.store.licenseFront;
    _licBack = widget.store.licenseBack;
    _front = widget.store.frontPath;
    _back = widget.store.backPath;
  }

  @override
  void dispose() {
    _name.dispose();
    _docLabel.dispose();
    _licLabel.dispose();
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<String?> _pick() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (x == null) return null;
    final dir = await getApplicationDocumentsDirectory();
    final dest = '${dir.path}/img_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(x.path).copy(dest);
    return dest;
  }

  Future<void> _save() async {
    await widget.store.save(
      newName: _name.text,
      newDocLabel: _docLabel.text,
      newLicLabel: _licLabel.text,
      licFront: _licFront,
      licBack: _licBack,
      front: _front,
      back: _back,
      detail: _detail,
      newFields: {for (final e in _fields.entries) e.key: e.value.text},
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cambios guardados')),
    );
    Navigator.of(context).pop();
  }

  Widget _photoBlock(String label, String? path, Color base,
      VoidCallback onPick, VoidCallback onReset) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        SizedBox(
          width: 240,
          child: AspectRatio(
            aspectRatio: 1.6,
            child: Credential(path: path, base: base),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Elegir foto'),
            ),
            const SizedBox(width: 8),
            TextButton(onPressed: onReset, child: const Text('Restablecer')),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        title: const Text('Ajustes de la maqueta'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _docLabel,
            decoration: const InputDecoration(
              labelText: 'Texto de la pantalla Documentos',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _licLabel,
            decoration: const InputDecoration(
              labelText: 'Texto del botón de la licencia',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Nombre (tarjeta y saludo de inicio)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          _photoBlock('Foto frontal', _front, Colors.black, () async {
            final p = await _pick();
            if (p != null) setState(() => _front = p);
          }, () => setState(() => _front = null)),
          const SizedBox(height: 20),
          _photoBlock('Foto posterior', _back, Colors.white, () async {
            final p = await _pick();
            if (p != null) setState(() => _back = p);
          }, () => setState(() => _back = null)),
          const SizedBox(height: 20),
          _photoBlock('Licencia de conducir - frente', _licFront, Colors.black,
              () async {
            final p = await _pick();
            if (p != null) setState(() => _licFront = p);
          }, () => setState(() => _licFront = null)),
          const SizedBox(height: 20),
          _photoBlock('Licencia de conducir - dorso', _licBack, Colors.black,
              () async {
            final p = await _pick();
            if (p != null) setState(() => _licBack = p);
          }, () => setState(() => _licBack = null)),
          const SizedBox(height: 28),
          const Divider(),
          const SizedBox(height: 12),
          const Text(
            'Pantalla "Ver detalle"',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              SizedBox(
                width: 90,
                height: 90,
                child: ClipOval(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(color: Colors.black),
                      if (_detail != null)
                        Image.file(File(_detail!), fit: BoxFit.cover),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        final p = await _pick();
                        if (p != null) setState(() => _detail = p);
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Foto de perfil'),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _detail = null),
                      child: const Text('Restablecer'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final f in kFields) ...[
            TextField(
              controller: _fields[f[0]],
              decoration: InputDecoration(
                labelText: f[1],
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          const Text(
            'El título "SIN VALIDEZ LEGAL" es fijo y no se puede cambiar.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: kPrimary,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
