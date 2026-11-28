import 'package:flutter/material.dart';

class AddNewActivityButton extends StatefulWidget {
  final VoidCallback onPressed;

  const AddNewActivityButton({super.key, required this.onPressed});

  @override
  _AddNewActivityButtonState createState() => _AddNewActivityButtonState();
}

class _AddNewActivityButtonState extends State<AddNewActivityButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5), // Durasi animasi outline
    )..repeat(); // Animasi berjalan terus menerus
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final gradient = SweepGradient(
            colors: const [
              Colors.black,
              Color.fromARGB(255, 179, 255, 0), // Hijau
              Colors.black,
            ],
            stops: const [0.0, 0.5, 1.0],
            transform: GradientRotation(_controller.value * 2 * 3.1416),
          );

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.black, // Background hitam
            ),
            child: CustomPaint(
              painter: GradientBorderPainter(
                gradient: gradient,
                strokeWidth: 5,
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.black, // Tetap hitam untuk bagian dalam
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Icon dan teks di sisi kiri
                    Row(
                      children: [
                        Icon(
                          Icons.directions_run,
                          color: Color.fromARGB(255, 179, 255, 0), // Hijau
                          size: 24,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Start New Activity',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    // Plus icon di sisi kanan
                    Icon(
                      Icons.add,
                      color: Color.fromARGB(255, 179, 255, 0), // Hijau
                      size: 30,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class GradientBorderPainter extends CustomPainter {
  final Gradient gradient;
  final double strokeWidth;

  GradientBorderPainter({required this.gradient, this.strokeWidth = 3});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final borderPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final borderRadius = BorderRadius.circular(20);
    final rrect = borderRadius.toRRect(rect);

    canvas.drawRRect(rrect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
