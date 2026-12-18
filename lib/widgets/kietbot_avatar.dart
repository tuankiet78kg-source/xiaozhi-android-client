import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class KietBotAvatar extends StatefulWidget {
  final bool isSpeaking;
  const KietBotAvatar({super.key, this.isSpeaking = false});

  @override
  State<KietBotAvatar> createState() => _KietBotAvatarState();
}

class _KietBotAvatarState extends State<KietBotAvatar>
    with SingleTickerProviderStateMixin {
  bool _isDriving = false;
  StreamSubscription<Position>? _posSub;
  late AnimationController _animController;
  late Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(begin: -6.0, end: 6.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
    _startSpeedMonitor();
  }

  Future<void> _startSpeedMonitor() async {
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) return;

      _posSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5,
        ),
      ).listen((Position pos) {
        double speedKmh = pos.speed * 3.6;
        bool drivingNow = speedKmh > 10.0;
        if (drivingNow != _isDriving && mounted) {
          setState(() => _isDriving = drivingNow);
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _animController.dispose();
    _posSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String imgPath = _isDriving
        ? 'assets/images/kietbot_drive.png'
        : 'assets/images/kietbot_desk.png';

    final bool isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final double avatarSize = isLandscape ? 130.0 : 220.0;

    return AnimatedBuilder(
      animation: _floatAnim,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnim.value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: avatarSize,
            width: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.isSpeaking
                      ? Colors.orangeAccent.withOpacity(0.45)
                      : Colors.cyanAccent.withOpacity(0.15),
                  blurRadius: widget.isSpeaking ? 35 : 15,
                  spreadRadius: widget.isSpeaking ? 8 : 2,
                ),
              ],
            ),
            child: AnimatedScale(
              scale: widget.isSpeaking ? 1.07 : 1.0,
              duration: const Duration(milliseconds: 220),
              child: Image.asset(imgPath, fit: BoxFit.contain),
            ),
          ),
        );
      },
    );
  }
}
