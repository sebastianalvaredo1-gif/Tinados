// PANTALLA: Licencia Nacional de Conducir (horizontal)
part of 'main.dart';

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
