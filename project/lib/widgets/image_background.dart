import 'package:flutter/material.dart';

class ImageBackground extends StatelessWidget {
  final Widget child;
  final bool isDark;

  const ImageBackground({
    Key? key,
    required this.child,
    required this.isDark,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
            isDark 
                ? 'assets/images/80534.jpg'
                : 'assets/images/landscape_background_with_an_abstract_topography_map_design_0305.jpg',
          ),
          fit: BoxFit.cover,
          opacity: isDark ? 0.8 : 0.6, // Adjust opacity so content remains readable
        ),
      ),
      child: child,
    );
  }
}

// Alternative version with better performance for static backgrounds
class OptimizedImageBackground extends StatelessWidget {
  final Widget child;
  final bool isDark;

  const OptimizedImageBackground({
    Key? key,
    required this.child,
    required this.isDark,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background image
        Positioned.fill(
          child: Image.asset(
            isDark 
                ? 'assets/images/80534.jpg'
                : 'assets/images/landscape_background_with_an_abstract_topography_map_design_0305.jpg',
            fit: BoxFit.cover,
            opacity: const AlwaysStoppedAnimation(0.7),
          ),
        ),
        // Content overlay
        child,
      ],
    );
  }
}

// Animated version that smoothly transitions between themes
class AnimatedImageBackground extends StatefulWidget {
  final Widget child;
  final bool isDark;

  const AnimatedImageBackground({
    Key? key,
    required this.child,
    required this.isDark,
  }) : super(key: key);

  @override
  State<AnimatedImageBackground> createState() => _AnimatedImageBackgroundState();
}

class _AnimatedImageBackgroundState extends State<AnimatedImageBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedImageBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isDark != widget.isDark) {
      _controller.reset();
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
      children: [
        // Background image with fade animation
        Positioned.fill(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Image.asset(
              widget.isDark 
                  ? 'assets/images/80534.jpg'
                  : 'assets/images/landscape_background_with_an_abstract_topography_map_design_0305.jpg',
              fit: BoxFit.cover,
              opacity: const AlwaysStoppedAnimation(0.7),
            ),
          ),
        ),
        // Content
        widget.child,
      ],
    );
  }
}