// Widgets compartidos: credencial, botones, iconos, barra inferior
part of 'main.dart';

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
