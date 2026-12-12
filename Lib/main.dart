import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kPrimary = Color(0xFF3930C4);
const kFixedTitle = 'DNI Digital';
const kDefaultName = 'Ejemplo maqueta';
const kDefaultValue = 'Ejemplo';
const kDefaultDocLabel = 'Maqueta';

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

class AppStore extends ChangeNotifier {
  String name = kDefaultName;
  String? frontPath;
  String? backPath;
  String? detailPhoto;
  String docLabel = kDefaultDocLabel;
  final Map<String, String> fields = {
    for (final f in kFields) f[0]: kDefaultValue,
  };

  String field(String key) {
    final v = (fields[key] ?? '').trim();
    return v.isEmpty ? kDefaultValue : v;
  }

  String get displayName => ensureMaqueta(name, kDefaultName);
  String get displayDocLabel => ensureMaqueta(docLabel, kDefaultDocLabel);

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    name = p.getString('name') ?? kDefaultName;
    docLabel = p.getString('doclabel') ?? kDefaultDocLabel;
    frontPath = _existing(p.getString('front'));
    backPath = _existing(p.getString('back'));
    detailPhoto = _existing(p.getString('detail'));
    for (final f in kFields) {
      fields[f[0]] = p.getString('f_${f[0]}') ?? kDefaultValue;
    }
  }

  String? _existing(String? path) =>
      (path != null && File(path).existsSync()) ? path : null;

  Future<void> save({
    required String newName,
    required String newDocLabel,
    String? front,
    String? back,
    required Map<String, String> newFields,
    String? detail,
  }) async {
    name = newName;
    docLabel = newDocLabel;
    frontPath = front;
    backPath = back;
    detailPhoto = detail;
    fields
      ..clear()
      ..addAll(newFields);
    final p = await SharedPreferences.getInstance();
    await p.setString('name', name);
    await p.setString('doclabel', docLabel);
    if (front == null) {
      await p.remove('front');
    } else {
      await p.setString('front', front);
    }
    if (back == null) {
      await p.remove('back');
    } else {
      await p.setString('back', back);
    }
    if (detail == null) {
      await p.remove('detail');
    } else {
      await p.setString('detail', detail);
    }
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
      title: 'Documento Nacional de Identidad (DNI)',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: DocumentsPage(store: store),
    );
  }
}

/// Credencial: la foto se muestra limpia, sin nada encima.
class Credential extends StatelessWidget {
  final String? path;
  final Color base;
  const Credential({super.key, required this.path, required this.base});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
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
                            MaterialPageRoute(
                              builder: (_) => DetailPage(store: store),
                            ),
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
        MaterialPageRoute(builder: (_) => AdminPage(store: widget.store)),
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

/// Pantalla inicial "Documentos". Al tocar la tarjeta se abre la credencial.
class DocumentsPage extends StatelessWidget {
  final AppStore store;
  const DocumentsPage({super.key, required this.store});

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
              onPressed: () {},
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
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.topCenter,
              child: Card(
                color: Colors.white,
                elevation: 3,
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => HomePage(store: store),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.badge_outlined,
                            color: kPrimary, size: 44),
                        const SizedBox(width: 16),
                        Container(
                          width: 1,
                          height: 52,
                          color: const Color(0xFFCCCCCC),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            store.displayDocLabel,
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
              ),
            ),
          ),
          bottomNavigationBar: MaquetaBottomBar(store: store),
        );
      },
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
                  fontSize: 13,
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
  String? _front;
  String? _back;
  String? _detail;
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
    _front = widget.store.frontPath;
    _back = widget.store.backPath;
  }

  @override
  void dispose() {
    _name.dispose();
    _docLabel.dispose();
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
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Texto en negrita de la tarjeta',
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
