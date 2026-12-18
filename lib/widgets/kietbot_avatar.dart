import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class KietBotAvatar extends StatefulWidget {
  final bool isSpeaking;
  const KietBotAvatar({super.key, this.isSpeaking = false});

  @override
  State<KietBotAvatar> createState() => _KietBotAvatarState();
}

class _KietBotAvatarState extends State<KietBotAvatar> {
  bool _isDriving = false;
  StreamSubscription<Position>? _posSub;

  @override
  void initState() {
    super.initState();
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
    _posSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String imgPath = _isDriving
        ? 'assets/images/kietbot_drive.png'
        : 'assets/images/kietbot_desk.png';

    return AnimatedScale(
      scale: widget.isSpeaking ? 1.06 : 1.0,
      duration: const Duration(milliseconds: 250),
      child: Image.asset(imgPath, fit: BoxFit.contain),
    );
  }
}
