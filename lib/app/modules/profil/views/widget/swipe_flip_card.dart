import 'dart:math' as math;

import 'package:absensi/app/modules/shared/container_main_color.dart';
import 'package:flutter/material.dart';
import '../../../../data/helper/app_colors.dart';

class SwipeFlipCard extends StatefulWidget {
  final Widget front;
  final Widget back;

  const SwipeFlipCard({super.key, required this.front, required this.back});

  @override
  State<SwipeFlipCard> createState() => _SwipeFlipCardState();
}

class _SwipeFlipCardState extends State<SwipeFlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool get _showSummary => _controller.value >= 0.5;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
  }

  void _flipCard() {
    if (_controller.isAnimating) return;

    if (_showSummary) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // CARD FLIP
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final angle = _controller.value * math.pi;
            final showBack = angle >= math.pi / 2;

            return ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Transform(
                alignment: Alignment.center,
                transform:
                    Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(angle),
                child:
                    showBack
                        ? Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.rotationY(math.pi),
                          child: widget.back,
                        )
                        : widget.front,
              ),
            );
          },
        ),

        // FLOATING BUTTON
        Positioned(
          right: 10,
          top: 10,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final showSummary = _controller.value < 0.5;

              return ContainerMainColor(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                radius: 30,
                child: FloatingActionButton(
                  heroTag: 'profile_flip_button',
                  onPressed: _flipCard,
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  elevation: 5,
                  child: Icon(
                    showSummary
                        ? Icons.keyboard_double_arrow_right_outlined
                        : Icons.keyboard_double_arrow_left_outlined,
                  ),
                  // label: Text(
                  //   showSummary ? 'Summary' : 'Profile',
                  //   style: const TextStyle(fontWeight: FontWeight.bold),
                  // ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
