import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/ordenes/lista_ordenes_screen.dart';
import '../screens/ordenes/detalle_orden_screen.dart';
import '../screens/medidor/captura_medidor_screen.dart';
import '../screens/evidencias/evidencias_screen.dart';

class AppRouter {
  static GoRouter router(BuildContext context) {
    return GoRouter(
      initialLocation: '/login',
      redirect: (context, state) {
        final auth = Provider.of<AuthProvider>(context, listen: false);
        final loggedIn = auth.autenticado;
        final loggingIn = state.matchedLocation == '/login';
        if (!loggedIn && !loggingIn) return '/login';
        if (loggedIn && loggingIn) return '/ordenes';
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, __) => const LoginScreen(),
        ),
        GoRoute(
          path: '/ordenes',
          builder: (_, __) => const ListaOrdenesScreen(),
          routes: [
            GoRoute(
              path: ':id',
              builder: (ctx, state) => DetalleOrdenScreen(
                ordenId: state.pathParameters['id']!,
              ),
              routes: [
                GoRoute(
                  path: 'medidor',
                  builder: (_, __) => const CapturaMedidorScreen(),
                ),
                GoRoute(
                  path: 'evidencias',
                  builder: (_, __) => const EvidenciasScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
