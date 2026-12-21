import 'package:flutter/material.dart';

/// Draws a QR-code-looking pattern for demo purposes.
/// The same text always gives the same pattern.
/// (A real app would use a QR package such as qr_flutter.)
class FakeQr extends StatelessWidget {
  const FakeQr({super.key, required this.data, this.size = 220});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _QrPainter(data)),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data);

  final String data;
  static const int cells = 29;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / cells;
    final black = Paint()..color = Colors.black;
    final white = Paint()..color = Colors.white;

    // Simple random generator seeded from the text.
    var seed = data.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff);
    bool nextBit() {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      return (seed >> 16) & 1 == 1;
    }

    bool inFinder(int r, int c) =>
        (r < 8 && c < 8) || (r < 8 && c >= cells - 8) || (r >= cells - 8 && c < 8);
    bool inCenter(int r, int c) => r >= 11 && r <= 17 && c >= 11 && c <= 17;

    for (var r = 0; r < cells; r++) {
      for (var c = 0; c < cells; c++) {
        if (inFinder(r, c) || inCenter(r, c)) continue;
        if (nextBit()) {
          canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell, cell), black);
        }
      }
    }

    // The three big corner squares.
    void finder(int row, int col) {
      Rect square(int offset, int width) => Rect.fromLTWH(
          (col + offset) * cell, (row + offset) * cell, width * cell, width * cell);
      canvas.drawRect(square(0, 7), black);
      canvas.drawRect(square(1, 5), white);
      canvas.drawRect(square(2, 3), black);
    }

    finder(0, 0);
    finder(0, cells - 7);
    finder(cells - 7, 0);
  }

  @override
  bool shouldRepaint(covariant _QrPainter old) => old.data != data;
}
