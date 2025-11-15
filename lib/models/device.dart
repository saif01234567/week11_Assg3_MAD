// lib/models/device.dart
enum DeviceType { light, fan, ac, camera, other }

class Device {
  String id;
  String name;
  String room;
  DeviceType type;
  bool isOn;
  double level; // brightness for light / speed for fan (0-100)

  Device({
    required this.id,
    required this.name,
    required this.room,
    required this.type,
    this.isOn = false,
    this.level = 100,
  });

  String get statusText => isOn ? "${name} is ON" : "${name} is OFF";
}
