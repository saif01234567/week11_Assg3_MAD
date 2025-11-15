// lib/widgets/device_card.dart
import 'package:flutter/material.dart';
import '../models/device.dart';

typedef ToggleCallback = void Function(Device device, bool newValue);
typedef TapCallback = void Function(Device device);

class DeviceCard extends StatefulWidget {
  final Device device;
  final ToggleCallback onToggle;
  final TapCallback onTap;

  const DeviceCard({
    Key? key,
    required this.device,
    required this.onToggle,
    required this.onTap,
  }) : super(key: key);

  @override
  State<DeviceCard> createState() => _DeviceCardState();
}

class _DeviceCardState extends State<DeviceCard> with SingleTickerProviderStateMixin {
  double _scale = 1.0;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 120), lowerBound: 0.0, upperBound: 0.08);
    _controller.addListener(() {
      setState(() {
        _scale = 1 - _controller.value;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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

  Color _colorForType(DeviceType t, BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    switch (t) {
      case DeviceType.light: return Colors.amber.shade700;
      case DeviceType.fan: return Colors.blue.shade400;
      case DeviceType.ac: return Colors.cyan.shade400;
      case DeviceType.camera: return Colors.deepPurple.shade400;
      default: return scheme.primary;
    }
  }

  void _onTapDown(TapDownDetails d) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails d) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.device;
    final icon = _iconForType(d.type);
    final color = _colorForType(d.type, context);
    final textStyle = Theme.of(context).textTheme.bodyMedium;

    return Transform.scale(
      scale: _scale,
      child: InkWell(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: () => widget.onTap(d),
        borderRadius: BorderRadius.circular(14),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: color.withOpacity(0.18),
                      child: Icon(icon, color: color, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(d.name, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(d.room, style: textStyle?.copyWith(color: Colors.grey)),
                        ],
                      ),
                    ),
                    Switch(
                      value: d.isOn,
                      onChanged: (val) => widget.onToggle(d, val),
                      activeColor: color,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    d.statusText,
                    style: textStyle?.copyWith(fontSize: 13, color: d.isOn ? Colors.green : Colors.redAccent),
                  ),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: d.level / 100,
                  minHeight: 6,
                  backgroundColor: Colors.grey.shade200,
                  color: color,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
