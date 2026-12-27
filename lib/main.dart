import 'package:flutter/material.dart';

import 'core/models.dart';
import 'core/store.dart';
import 'core/theme.dart';
import 'features/auth/auth_pages.dart';
import 'features/shell/app_shell.dart';

void main() {
  runApp(const IuranSampahApp());
}

class IuranSampahApp extends StatefulWidget {
  const IuranSampahApp({super.key});

  @override
  State<IuranSampahApp> createState() => _IuranSampahAppState();
}

class _IuranSampahAppState extends State<IuranSampahApp> {
  final AppStore _store = AppStore();

  @override
  void initState() {
    super.initState();
    _store.load();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Iuran Sampah Desa',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      home: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          if (!_store.loaded) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (_store.currentUser == null) {
            return LoginPage(store: _store, role: Role.warga);
          }
          return AppShell(store: _store);
        },
      ),
    );
  }
}
