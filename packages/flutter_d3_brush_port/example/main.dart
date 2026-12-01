// Original code, not ported from d3-brush: minimal native Flutter example.
import 'package:flutter/widgets.dart';
import 'package:flutter_d3_brush_port/flutter_d3_brush_port.dart';

void main() => runApp(const BrushExample());

/// A minimal brush with an explicitly sized extent.
class const BrushExample({super.key}) extends StatefulWidget {
  /// Creates the example.
  this;
  @override
  State<BrushExample> createState() => _BrushExampleState();
}

class _BrushExampleState() extends State<BrushExample> {
  final D3BrushController controller = D3BrushController(
    behavior: brush()..extent = const BrushExtent(0, 0, 300, 200),
  );
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox(
        width: 300,
        height: 200,
        child: D3BrushView(
          controller: controller,
          child: const ColoredBox(color: Color(0xFFE0E7FF)),
        ),
      ),
    ),
  );
}
