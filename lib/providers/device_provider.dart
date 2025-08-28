import 'package:flutter/foundation.dart';
import '../models/device.dart';
import 'bluetooth_provider.dart';

class DeviceProvider extends ChangeNotifier {
  List<MeshtasticDevice> _connectedDevices = [];
  MeshtasticDevice? _selectedDevice;
  BluetoothProvider? _bluetoothProvider;
  
  List<MeshtasticDevice> get connectedDevices => _connectedDevices;
  MeshtasticDevice? get selectedDevice => _selectedDevice;
  
  void setBluetoothProvider(BluetoothProvider provider) {
    _bluetoothProvider = provider;
  }
  
  Future<void> connectDevice(MeshtasticDevice device) async {
    try {
      // Use the Bluetooth provider to connect
      if (_bluetoothProvider != null) {
        await _bluetoothProvider!.connectToDevice(device);
      }
      
      final connectedDevice = device.copyWith(isConnected: true);
      
      // Check if already in connected list
      final existingIndex = _connectedDevices.indexWhere((d) => d.id == device.id);
      if (existingIndex != -1) {
        _connectedDevices[existingIndex] = connectedDevice;
      } else {
        _connectedDevices.add(connectedDevice);
      }
      
      _selectedDevice = connectedDevice;
      notifyListeners();
    } catch (e) {
      print('Error connecting to device: $e');
      rethrow;
    }
  }
  
  Future<void> disconnectDevice(String deviceId) async {
    try {
      // Use the Bluetooth provider to disconnect
      if (_bluetoothProvider != null) {
        await _bluetoothProvider!.disconnectDevice(deviceId);
      }
      
      _connectedDevices.removeWhere((device) => device.id == deviceId);
      if (_selectedDevice?.id == deviceId) {
        _selectedDevice = null;
      }
      notifyListeners();
    } catch (e) {
      print('Error disconnecting device: $e');
    }
  }
  
  void selectDevice(MeshtasticDevice device) {
    _selectedDevice = device;
    notifyListeners();
  }
}