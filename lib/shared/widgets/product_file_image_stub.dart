import 'package:flutter/material.dart';

Widget productFileImage(
  String path, {
  required BoxFit fit,
  required ImageErrorWidgetBuilder errorBuilder,
}) {
  return Image.network(
    path,
    fit: fit,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: errorBuilder,
  );
}
