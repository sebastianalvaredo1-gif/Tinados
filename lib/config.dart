// Constantes y funciones auxiliares
part of 'main.dart';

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
