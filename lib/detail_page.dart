// PANTALLA: Ver detalle del DNI
part of 'main.dart';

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
