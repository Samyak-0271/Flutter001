import 'package:flutter/material.dart';
import 'log.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    MaterialApp(
      title: 'ChatBox',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const Log(),
    ),
  );
}
