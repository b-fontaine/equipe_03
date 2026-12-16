import 'package:material_ui/material_ui.dart';

const or = Color(0xffefca83);
const encre = Color(0xff101c22);
const ardoise = Color(0xff192c32);
const filet = Color(0xff405459);

ThemeData themeRegistre() {
  final couleurs =
      ColorScheme.fromSeed(seedColor: or, brightness: Brightness.dark).copyWith(
        primary: or,
        onPrimary: encre,
        surface: ardoise,
        onSurface: const Color(0xfffaf3df),
        onSurfaceVariant: const Color(0xffd0dbd9),
        secondaryContainer: const Color(0xff315756),
        onSecondaryContainer: Colors.white,
        outline: const Color(0xff839799),
      );
  return ThemeData(
    colorScheme: couleurs,
    scaffoldBackgroundColor: encre,
    appBarTheme: const AppBarThemeData(
      backgroundColor: encre,
      foregroundColor: or,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: const InputDecorationThemeData(
      filled: true,
      fillColor: encre,
      border: OutlineInputBorder(),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: or, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: or,
      contentPadding: EdgeInsets.symmetric(horizontal: 8),
    ),
  );
}

const panneau = BoxDecoration(
  color: ardoise,
  borderRadius: BorderRadius.all(Radius.circular(16)),
  border: Border.fromBorderSide(BorderSide(color: filet)),
);

class Feuillet extends StatelessWidget {
  const Feuillet({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 760),
      margin: const EdgeInsets.all(12),
      decoration: panneau.copyWith(
        color: Theme.of(context).colorScheme.surface,
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );
}

/// Paysage du comptoir, tracé dans la bannière sans ressource réseau.
class Remparts extends CustomPainter {
  const Remparts();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.translate(size.width, size.height);
    final p = Paint()..color = or;
    canvas.drawCircle(const Offset(-92, -79), 36, p);
    for (final x in [28, 53, 147, 178, 231, 254, 312]) {
      final y = -65.0 - x % 49;
      canvas.drawCircle(Offset(-x.toDouble(), y), 1.2, p);
    }
    for (final i in [0, 1, 2]) {
      p.color = const [Color(0xff49736e), Color(0xff285153), encre][i];
      final ridge = Path()..moveTo(-410, 0);
      for (var j = 0; j <= 42; j++) {
        ridge.lineTo(
          -410 + j * 10.0,
          -32.0 + i * 13 - (j * 17 + i * 31) % 53 * (i == 0 ? 0.55 : 0.27),
        );
      }
      canvas.drawPath(
        ridge
          ..lineTo(10, 0)
          ..close(),
        p,
      );
    }
    for (final (x, h) in [
      (-160.0, 54.0),
      (-131.0, 82.0),
      (-108.0, 59.0),
      (-77.0, 45.0),
    ]) {
      p.color = encre;
      canvas.drawRect(Rect.fromLTWH(x - 10, -h, 20, h), p);
      canvas.drawPath(
        Path()
          ..moveTo(x - 14, -h)
          ..lineTo(x, -h - 24)
          ..lineTo(x + 14, -h)
          ..close(),
        p,
      );
      p.color = or;
      canvas.drawRect(Rect.fromLTWH(x - 2, -h + 6, 3, 7), p);
    }
    p.color = encre;
    canvas.drawRect(const Rect.fromLTWH(-166, -35, 96, 35), p);
    for (var x = -165.0; x < -70; x += 10) {
      canvas.drawRect(Rect.fromLTWH(x, -40, 6, 6), p);
    }
    for (final x in [
      -298.0,
      -256.0,
      -224.0,
      -205.0,
      -187.0,
      -51.0,
      -32.0,
      -9.0,
    ]) {
      for (var i = 0; i < 3; i++) {
        final y = -44.0 - x.abs() % 33 + i * 14;
        canvas.drawPath(
          Path()
            ..moveTo(x, y)
            ..lineTo(x - 13, y + 32)
            ..lineTo(x + 13, y + 32)
            ..close(),
          p,
        );
      }
    }
  }

  @override
  bool shouldRepaint(Remparts oldDelegate) => false;
}
