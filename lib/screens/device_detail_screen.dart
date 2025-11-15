// lib/screens/device_detail_screen.dart
import 'package:flutter/material.dart';
import '../models/device.dart';

class DeviceDetailScreen extends StatefulWidget {
  final Device device;
  final ValueChanged<Device> onUpdate;

  const DeviceDetailScreen({Key? key, required this.device, required this.onUpdate}) : super(key: key);

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  late Device _deviceCopy;

  @override
  void initState() {
    super.initState();
    // work on a copy so user can cancel edits if needed
    _deviceCopy = Device(
      id: widget.device.id,
      name: widget.device.name,
      room: widget.device.room,
      type: widget.device.type,
      isOn: widget.device.isOn,
      level: widget.device.level,
    );
  }

  IconData _iconForType(DeviceType t) {
    switch (t) {
      case DeviceType.light: return Icons.lightbulb_rounded;
      case DeviceType.fan: return Icons.toys_rounded;
      case DeviceType.ac: return Icons.ac_unit_rounded;
      case DeviceType.camera: return Icons.videocam_rounded;
      default: return Icons.devices_other_rounded;
    }
  }

  String _labelForType(DeviceType t) {
    switch (t) {
      case DeviceType.light: return 'Brightness';
      case DeviceType.fan: return 'Speed';
      case DeviceType.ac: return 'Temperature';
      default: return 'Level';
    }
  }

  @override
  Widget build(BuildContext context) {
    final icon = _iconForType(_deviceCopy.type);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.device.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            widget.onUpdate(_deviceCopy); // return updated device
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.12),
              child: Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(_deviceCopy.statusText, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_labelForType(_deviceCopy.type)),
                const SizedBox(width: 12),
                Text("${_deviceCopy.level.toInt()}%", style: const TextStyle(fontWeight: FontWeight.bold))
              ],
            ),
            Slider(
              value: _deviceCopy.level,
              min: 0,
              max: 100,
              divisions: 20,
              label: _deviceCopy.level.toInt().toString(),
              onChanged: _deviceCopy.isOn
                  ? (v) => setState(() => _deviceCopy.level = v)
                  : null, // disabled when off
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _deviceCopy.isOn = !_deviceCopy.isOn;
                });
              },
              icon: Icon(_deviceCopy.isOn ? Icons.power_settings_new : Icons.power_off),
              label: Text(_deviceCopy.isOn ? 'Turn OFF' : 'Turn ON'),
            ),
          ],
        ),
      ),
    );
  }
}
