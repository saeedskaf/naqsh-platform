import 'dart:async';
import 'package:flutter/material.dart';
import 'package:naqsh/presentation/components/animation_route.dart';
import 'package:naqsh/presentation/screens/home/main_screen.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

class CheckingLoginScreen extends StatefulWidget {
  const CheckingLoginScreen({super.key, this.onFinished});

  final VoidCallback? onFinished;

  @override
  State<CheckingLoginScreen> createState() => _CheckingLoginScreenState();
}

class _CheckingLoginScreenState extends State<CheckingLoginScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;
  late final Animation<Offset> _slide;

  static const _animDuration = Duration(milliseconds: 1800);
  static const _splashTime = Duration(seconds: 2);
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: _animDuration);

    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );

    _scale = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutQuad));

    _controller.forward();

    _timer = Timer(_splashTime, () {
      if (!mounted) return;
      widget.onFinished?.call();
      Navigator.pushReplacement(context, routeFrave(page: MainScreen()));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsFrave.primaryColor,
      body: Center(
        child: FadeTransition(
          opacity: _opacity,
          child: SlideTransition(
            position: _slide,
            child: ScaleTransition(
              scale: _scale,
              child: Image.asset('assets/logo_gold.png', fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }
}
