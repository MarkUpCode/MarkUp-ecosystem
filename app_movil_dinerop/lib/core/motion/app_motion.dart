import 'package:flutter/widgets.dart';

/// Tokens de movimiento compartidos por toda la app.
///
/// Mantener duraciones y curvas aquí evita que cada pantalla invente las
/// suyas y hace que la app se sienta consistente.
abstract final class AppMotion {
  /// Micro-interacciones: botones, chips, íconos.
  static const Duration fast = Duration(milliseconds: 160);

  /// Cambios de contenido (carga → datos), entradas de elementos.
  static const Duration medium = Duration(milliseconds: 260);

  /// Transiciones de pantalla al avanzar.
  static const Duration page = Duration(milliseconds: 320);

  /// Transiciones de pantalla al volver (un poco más rápidas).
  static const Duration pageReverse = Duration(milliseconds: 260);

  /// Curva de entrada: rápida al inicio, se asienta suavemente.
  static const Curve enter = Curves.easeOutCubic;

  /// Curva de salida.
  static const Curve exit = Curves.easeInCubic;

  /// Curva para movimientos que entran y salen (switchers, fade-through).
  static const Curve standard = Curves.easeInOutCubic;

  /// `true` cuando el sistema pide reducir o desactivar animaciones.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Devuelve [duration] o [Duration.zero] si se pidió reducir el movimiento.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
