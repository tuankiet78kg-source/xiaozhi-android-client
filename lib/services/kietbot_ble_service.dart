import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class KietBotBleService {
  static final KietBotBleService _instance = KietBotBleService._internal();
  factory KietBotBleService() => _instance;
  KietBotBleService._internal();

  static const String targetDeviceName = "KietBot-Base";
  static const String serviceUuid = "6e400001-b5a3-f393-e0a9-e50e24dcca9e";
  static const String txCharUuid = "6e400002-b5a3-f393-e0a9-e50e24dcca9e";

  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _txChar;
  bool isConnected = false;

  // Tự động quét và kết nối tới đế ESP32-C3 KietBot-Base
  Future<void> autoConnect() async {
    if (isConnected) return;

    await FlutterBluePlus.startScan(
      withNames: [targetDeviceName],
      timeout: const Duration(seconds: 6),
    );

    FlutterBluePlus.scanResults.listen((results) async {
      for (ScanResult r in results) {
        if (r.device.platformName == targetDeviceName) {
          await FlutterBluePlus.stopScan();
          await _connectToDevice(r.device);
          break;
        }
      }
    });
  }

  Future<void> _connectToDevice(BluetoothDevice device) async {
    try {
      await device.connect(autoConnect: true);
      _connectedDevice = device;

      List<BluetoothService> services = await device.discoverServices();
      for (var s in services) {
        if (s.uuid.toString().toLowerCase() == serviceUuid) {
          for (var c in s.characteristics) {
            if (c.uuid.toString().toLowerCase() == txCharUuid) {
              _txChar = c;
              isConnected = true;
              sendCommand('C'); // Đưa đế về chính diện khi vừa kết nối
            }
          }
        }
      }

      device.connectionState.listen((state) {
        isConnected = (state == BluetoothConnectionState.connected);
      });
    } catch (e) {
      isConnected = false;
    }
  }

  // Gửi lệnh xoay: 'L' (Trái/Tài xế), 'C' (Giữa), 'R' (Phải), 'W' (Lắc nhắc nhở)
  Future<void> sendCommand(String cmd) async {
    if (_txChar != null && isConnected) {
      try {
        await _txChar!.write(utf8.encode(cmd), withoutResponse: true);
      } catch (_) {}
    }
  }
}
