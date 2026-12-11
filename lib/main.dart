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
  final Map<String, String> fields = {
    for (final f in kFields) f[0]: kDefaultValue,
  };

  String field(String key) {
    final v = (fields[key] ?? '').trim();
    return v.isEmpty ? kDefaultValue : v;
  }

  String get displayName => ensureMaqueta(name, kDefaultName);

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    name = p.getString('name') ?? kDefaultName;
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
    String? front,
    String? back,
    required Map<String, String> newFields,
    String? detail,
  }) async {
    name = newName;
    frontPath = front;
    backPath = back;
    detailPhoto = detail;
    fields
      ..clear()
      ..addAll(newFields);
    final p = await SharedPreferences.getInstance();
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
    if (detail == null) {
      await p.remove('detail');
    } els
