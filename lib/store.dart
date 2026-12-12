// Datos guardados (AppStore)
part of 'main.dart';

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
