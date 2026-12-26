import 'package:material_ui/material_ui.dart';

/// The FindIt brand mark: a compass-search glyph on a rounded teal tile.
/// Kept as a widget so every screen renders the identical logo.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF14B8A6), Color(0xFF0F766E)],
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(Icons.find_replace, color: Colors.white, size: size * 0.55),
    );
  }
}
