import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bluetooth_provider.dart';
import '../providers/device_provider.dart';
import '../models/device.dart';

class DevicesScreen extends StatelessWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Devices'),
        actions: [
          Consumer<BluetoothProvider>(
            builder: (context, bluetoothProvider, child) {
              if (bluetoothProvider.isScanning) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer2<BluetoothProvider, DeviceProvider>(
        builder: (context, bluetoothProvider, deviceProvider, child) {
          if (!bluetoothProvider.isBluetoothEnabled) {
            // Try to enable Bluetooth automatically
            bluetoothProvider.enableBluetooth();
            
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Enabling Bluetooth...',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please enable Bluetooth in your system settings if prompted',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }
          
          final allDevices = [
            ...deviceProvider.connectedDevices,
            ...bluetoothProvider.discoveredDevices,
          ];
          
          if (allDevices.isEmpty && !bluetoothProvider.isScanning) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bluetooth_searching,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Meshtastic devices found',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Make sure your Meshtastic device is powered on',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Scanning will continue automatically...',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          }
          
          if (bluetoothProvider.isScanning && allDevices.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Scanning for Meshtastic devices...',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This may take up to 15 seconds',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: allDevices.length,
            itemBuilder: (context, index) {
              final device = allDevices[index];
              return _DeviceCard(device: device);
            },
          );
        },
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  final MeshtasticDevice device;
  
  const _DeviceCard({required this.device});
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: device.isConnected
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceVariant,
          child: Icon(
            _getDeviceIcon(device.deviceType),
            color: device.isConnected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        title: Text(device.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (device.macAddress != null)
              Text('MAC: ${device.macAddress}'),
            if (device.firmwareVersion != null)
              Text('Firmware: ${device.firmwareVersion}'),
            if (device.batteryLevel != null)
              Row(
                children: [
                  const Icon(Icons.battery_full, size: 16),
                  const SizedBox(width: 4),
                  Text('${device.batteryLevel}%'),
                ],
              ),
          ],
        ),
        trailing: device.isConnected
            ? ElevatedButton.icon(
                onPressed: () {
                  context.read<DeviceProvider>().disconnectDevice(device.id);
                },
                icon: const Icon(Icons.link_off, size: 18),
                label: const Text('Disconnect'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: theme.colorScheme.onError,
                ),
              )
            : ElevatedButton.icon(
                onPressed: () {
                  context.read<DeviceProvider>().connectDevice(device);
                },
                icon: const Icon(Icons.link, size: 18),
                label: const Text('Connect'),
              ),
        onTap: () => _showDeviceDetails(context, device),
      ),
    );
  }
  
  IconData _getDeviceIcon(DeviceType type) {
    switch (type) {
      case DeviceType.tbeam:
      case DeviceType.tlora:
      case DeviceType.techo:
        return Icons.developer_board;
      case DeviceType.rak4631:
        return Icons.memory;
      case DeviceType.heltec:
        return Icons.router;
      case DeviceType.wiphone:
        return Icons.phone_android;
      default:
        return Icons.devices_other;
    }
  }
  
  void _showDeviceDetails(BuildContext context, MeshtasticDevice device) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(device.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailRow('Device ID', device.id),
            if (device.macAddress != null)
              _DetailRow('MAC Address', device.macAddress!),
            _DetailRow('Device Type', device.deviceType.name),
            if (device.firmwareVersion != null)
              _DetailRow('Firmware', device.firmwareVersion!),
            if (device.region != null)
              _DetailRow('Region', device.region!),
            if (device.batteryLevel != null)
              _DetailRow('Battery', '${device.batteryLevel}%'),
            _DetailRow('Status', device.isConnected ? 'Connected' : 'Disconnected'),
            _DetailRow('Last Seen', _formatTime(device.lastSeen)),
          ],
        ),
        actions: [
          if (device.isConnected)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Configure'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
  
  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inDays > 0) {
      return '${diff.inDays} days ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours} hours ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  
  const _DetailRow(this.label, this.value);
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}