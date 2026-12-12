// PANTALLA: DNI (credencial frente/dorso)
part of 'main.dart';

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
