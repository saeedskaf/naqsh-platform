import 'package:flutter/material.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/screens/posts/posts_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Service Card
// ─────────────────────────────────────────────────────────────────────────────

class ServiceCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String type;
  final double width;
  final int unreadCount;
  final String? backgroundImage;
  final int animationDelay;

  const ServiceCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.type,
    required this.width,
    this.unreadCount = 0,
    this.backgroundImage,
    this.animationDelay = 0,
  });

  @override
  State<ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<ServiceCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnim = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _fadeAnim = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    Future.delayed(Duration(milliseconds: widget.animationDelay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) => setState(() => _isPressed = true);
  void _onTapUp(TapUpDetails _) => setState(() => _isPressed = false);
  void _onTapCancel() => setState(() => _isPressed = false);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnim.value,
          child: Transform.scale(scale: _scaleAnim.value, child: child),
        );
      },
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: () => _navigateToPostsScreen(context),
        child: AnimatedScale(
          scale: _isPressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeInOut,
          child: _buildCard(),
        ),
      ),
    );
  }

  Widget _buildCard() {
    return Container(
      width: widget.width,
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: widget.color.withOpacity(.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _CardBackground(
              color: widget.color,
              imagePath: widget.backgroundImage,
            ),
            _CardGradient(color: widget.color),
            _CardContent(
              title: widget.title,
              subtitle: widget.subtitle,
              icon: widget.icon,
            ),
            if (widget.unreadCount > 0)
              _UnreadBadge(count: widget.unreadCount, color: widget.color),
          ],
        ),
      ),
    );
  }

  void _navigateToPostsScreen(BuildContext context) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => PostsScreen(type: widget.type),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0.05, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card Background
// ─────────────────────────────────────────────────────────────────────────────

class _CardBackground extends StatelessWidget {
  final Color color;
  final String? imagePath;

  const _CardBackground({required this.color, this.imagePath});

  @override
  Widget build(BuildContext context) {
    if (imagePath == null) return _GradientBackground(color: color);

    return Image.asset(
      imagePath!,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _GradientBackground(color: color),
    );
  }
}

class _GradientBackground extends StatelessWidget {
  final Color color;

  const _GradientBackground({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.9), color],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card Gradient Overlay
// ─────────────────────────────────────────────────────────────────────────────

class _CardGradient extends StatelessWidget {
  final Color color;

  const _CardGradient({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.5, 1.0],
          colors: [
            color.withOpacity(0.1),
            color.withOpacity(0.4),
            color.withOpacity(0.9),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card Content
// ─────────────────────────────────────────────────────────────────────────────

class _CardContent extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _CardContent({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIconBadge(),
          const Spacer(),
          // Title with overflow protection
          TextCustom(
            text: title,
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            maxLines: 2,
          ),
          const SizedBox(height: 2),
          // Subtitle with overflow protection
          TextCustom(
            text: subtitle,
            fontSize: 11,
            color: Colors.white.withOpacity(.75),
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildIconBadge() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(.25)),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Unread Badge
// ─────────────────────────────────────────────────────────────────────────────

class _UnreadBadge extends StatelessWidget {
  final int count;
  final Color color;

  const _UnreadBadge({required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 12,
      left: 12,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.15),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              count > 99 ? '99+' : '$count',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
