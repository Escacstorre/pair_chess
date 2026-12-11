import 'package:flutter/material.dart';

const pri = Color(0xFF051EF5);
const priFosc = Color(0xFF03128F);

const gradientPri = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [pri, priFosc],
);
const titol = Color(0xFF060201);
const textCol = Color(0xFF666666);
const suau = Color(0xFFF3F3F3);
const verd = Color(0xFF2E7D32);
const taronja = Color(0xFFF9A825);
const vermell = Color(0xFFC62828);

BoxDecoration decoTargeta({double radi = 12}) => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(radi),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withValues(alpha: .06),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ],
);

InputDecoration decoCamp(String etiqueta, {String? ajuda}) => InputDecoration(
  labelText: etiqueta,
  helperText: ajuda,
  border: const OutlineInputBorder(),
  isDense: true,
);
