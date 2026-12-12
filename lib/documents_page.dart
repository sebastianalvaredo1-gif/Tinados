// PANTALLA: Documentos
part of 'main.dart';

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
