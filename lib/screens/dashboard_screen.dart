// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import '../models/device.dart';
import '../widgets/device_card.dart';
import 'device_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<Device> _devices = [
    Device(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Living Room Light',
      room: 'Living Room',
      type: DeviceType.light,
      isOn: true,
      level: 80,
    ),
    Device(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      name: 'Bedroom Fan',
      room: 'Bedroom',
      type: DeviceType.fan,
      isOn: false,
      level: 40,
    ),
    Device(
      id: (DateTime.now().millisecondsSinceEpoch + 2).toString(),
      name: 'AC - Hall',
      room: 'Hall',
      type: DeviceType.ac,
      isOn: false,
      level: 22,
    ),
    Device(
      id: (DateTime.now().millisecondsSinceEpoch + 3).toString(),
      name: 'Front Door Cam',
      room: 'Porch',
      type: DeviceType.camera,
      isOn: true,
    ),
  ];

  bool _isGrid = true;

  void _toggleDevice(Device d, bool value) {
    setState(() {
      final idx = _devices.indexWhere((e) => e.id == d.id);
      if (idx != -1) _devices[idx].isOn = value;
    });
  }

  void _openDetails(Device d) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DeviceDetailScreen(
          device: d,
          onUpdate: (updated) {
            setState(() {
              final idx = _devices.indexWhere((e) => e.id == updated.id);
              if (idx != -1) _devices[idx] = updated;
            });
          },
        ),
      ),
    );
  }

  void _showAddDeviceDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final _formKey = GlobalKey<FormState>();
        String name = '';
        String room = '';
        DeviceType type = DeviceType.light;
        return AlertDialog(
          title: const Text('Add New Device'),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Device Name'),
                    onSaved: (v) => name = v?.trim() ?? '',
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter name' : null,
                  ),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Room'),
                    onSaved: (v) => room = v?.trim() ?? '',
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter room' : null,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<DeviceType>(
                    value: type,
                    items: DeviceType.values
                        .map((t) => DropdownMenuItem(
                      value: t,
                      child: Text(t.toString().split('.').last),
                    ))
                        .toList(),
                    onChanged: (v) => type = v ?? DeviceType.light,
                    decoration: const InputDecoration(labelText: 'Device Type'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (_formKey.currentState?.validate() ?? false) {
                  _formKey.currentState?.save();
                  final newDevice = Device(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: name,
                    room: room,
                    type: type,
                    isOn: false,
                    level: type == DeviceType.camera ? 0 : 100,
                  );
                  setState(() {
                    _devices.insert(0, newDevice);
                  });
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  int _calcLearned() {
    return _devices.where((d) => d.isOn).length;
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final crossAxis = mq.size.width > 700 ? 3 : (mq.size.width > 480 ? 2 : 1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Home Dashboard'),
        leading: IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: CircleAvatar(
              radius: 18,
              backgroundImage: NetworkImage(
                'https://i.pravatar.cc/150?img=3', // ✅ profile picture from internet
              ),
              backgroundColor: Colors.transparent,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Devices', style: Theme.of(context).textTheme.headlineSmall),
                ),
                Text(
                  '${_calcLearned()} of ${_devices.length} ON',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: Icon(_isGrid ? Icons.view_list : Icons.grid_view),
                  onPressed: () => setState(() => _isGrid = !_isGrid),
                )
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _isGrid
                  ? GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxis,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemCount: _devices.length,
                itemBuilder: (ctx, i) {
                  final d = _devices[i];
                  return DeviceCard(device: d, onToggle: _toggleDevice, onTap: _openDetails);
                },
              )
                  : ListView.separated(
                itemCount: _devices.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (ctx, i) {
                  final d = _devices[i];
                  return DeviceCard(device: d, onToggle: _toggleDevice, onTap: _openDetails);
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(onPressed: _showAddDeviceDialog, child: const Icon(Icons.add)),
    );
  }
}
