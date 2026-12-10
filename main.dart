import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kPrimary = Color(0xFF3930C4);
const kDefaultTitle = 'DNI oficial maqueta educativa';
const kDefaultName = 'Ejemplo maqueta';

/// Los textos son libres; solo se usa el valor por defecto si quedan vacíos.
String ensureMaqueta(String text, String fallback) {
  final s = text.trim();
  return s.isEmpty ? fallback : s;
}

String two(int n) => n.toString().padLeft(2, '0');

String formatNow(DateTime d) =>
    '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)} hs';

class AppStore extends ChangeNotifier {
  String title = kDefaultTitle;
  String name = kDefaultName;
  String? frontPath;
  String? backPath;

  String get displayTitle => ensureMaqueta(title, kDefaultTitle);
  String get displayName => ensureMaqueta(name, kDefaultName);

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    title = p.getString('title') ?? kDefaultTitle;
    name = p.getString('name') ?? kDefaultName;
    frontPath = _existing(p.getString('front'));
    backPath = _existing(p.getString('back'));
  }

  String? _existing(String? path) =>
      (path != null && File(path).existsSync()) ? path : null;

  Future<void> save({
    required String newTitle,
    required String newName,
    String? front,
    String? back,
  }) async {
    title = newTitle;
    name = newName;
    frontPath = front;
    backPath = back;
    final p = await SharedPreferences.getInstance();
    await p.setString('title', title);
    await p.setString('name', name);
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
      title: 'DNI Maqueta',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: HomePage(store: store),
    );
  }
}

/// Credencial con marca de maqueta que siempre queda por encima de la foto.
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
          IgnorePointer(
            child: Center(
              child: Transform.rotate(
                angle: -0.31,
                child: Text(
                  'MAQUETA EDUCATIVA\nSIN VALIDEZ LEGAL',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: Colors.red.withAlpha(170),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: Colors.red.withAlpha(210),
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: const Text(
                'MAQUETA EDUCATIVA · SIN VALIDEZ LEGAL',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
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
  int _taps = 0;
  Timer? _tapTimer;

  @override
  void initState() {
    super.initState();
    _lastUpdate = formatNow(DateTime.now());
  }

  @override
  void dispose() {
    _tapTimer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  void _refresh() => setState(() => _lastUpdate = formatNow(DateTime.now()));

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
              onPressed: () {},
            ),
            titleSpacing: 0,
            title: Text(
              store.displayTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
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
                          onTap: () {},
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
                      children: [
                        Text(
                          'Función simulada de la maqueta. No verifica identidades reales.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Container(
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
          ),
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

/// Menú oculto: se abre tocando 4 veces "Tina".
class AdminPage extends StatefulWidget {
  final AppStore store;
  const AdminPage({super.key, required this.store});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  late final TextEditingController _title;
  late final TextEditingController _name;
  String? _front;
  String? _back;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.store.title);
    _name = TextEditingController(text: widget.store.name);
    _front = widget.store.frontPath;
    _back = widget.store.backPath;
  }

  @override
  void dispose() {
    _title.dispose();
    _name.dispose();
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
      newTitle: _title.text,
      newName: _name.text,
      front: _front,
      back: _back,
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
            controller: _title,
            decoration: const InputDecoration(
              labelText: 'Título superior',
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
          const SizedBox(height: 8),
          const Text(
            'La marca "Maqueta educativa, sin validez legal" se muestra siempre sobre las fotos.',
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
