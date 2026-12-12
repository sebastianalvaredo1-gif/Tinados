// PANTALLA: Menu oculto (4 toques en Tina)
part of 'main.dart';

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
