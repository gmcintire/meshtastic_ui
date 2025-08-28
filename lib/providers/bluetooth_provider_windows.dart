import 'package:flutter/foundation.dart';
import 'package:quick_blue/quick_blue.dart';
import 'dart:async';
import '../models/device.dart';

class BluetoothProvider extends ChangeNotifier {
  bool _isBluetoothEnabled = false;
  bool _isScanning = false;
  List<MeshtasticDevice> _discoveredDevices = [];
  StreamSubscription? _scanSubscription;
  final Set<String> _discoveredIds = {};
  
  bool get isBluetoothEnabled => _isBluetoothEnabled;
  bool get isScanning => _isScanning;
  List<MeshtasticDevice> get discoveredDevices => _discoveredDevices;
  
  BluetoothProvider() {
    _initBluetooth();
  }
  
  Future<void> _initBluetooth() async {
    try {
      // Initialize QuickBlue
      QuickBlue.setLogger((level, message) {
        print('QuickBlue: $message');
      });
      
      // Check if Bluetooth is available
      await QuickBlue.isBluetoothAvailable().then((available) {
        _isBluetoothEnabled = available;
        notifyListeners();
      });
      
      // Listen to scan results
      QuickBlue.scanResultStream.listen((result) {
        _handleScanResult(result);
      });
      
    } catch (e) {
      print('Error initializing Bluetooth: $e');
      _isBluetoothEnabled = false;
      notifyListeners();
    }
  }
  
  Future<void> enableBluetooth() async {
    try {
      // On Windows, we can't directly turn on Bluetooth
      // Check status again
      final available = await QuickBlue.isBluetoothAvailable();
      _isBluetoothEnabled = available;
      notifyListeners();
    } catch (e) {
      print('Error checking Bluetooth: $e');
    }
  }
  
  Future<void> startScan() async {
    if (_isScanning) return;
    
    _isScanning = true;
    _discoveredDevices.clear();
    _discoveredIds.clear();
    notifyListeners();
    
    try {
      print('Starting Bluetooth scan...');
      
      // Start scanning
      QuickBlue.startScan();
      
      // Stop scan after timeout
      Future.delayed(const Duration(seconds: 15), () {
        if (_isScanning) {
          stopScan();
        }
      });
      
    } catch (e) {
      print('Error during scan: $e');
      _isScanning = false;
      notifyListeners();
    }
  }
  
  void _handleScanResult(BlueScanResult result) {
    try {
      // Skip if already discovered
      if (_discoveredIds.contains(result.deviceId)) {
        // Update RSSI
        final index = _discoveredDevices.indexWhere((d) => d.id == result.deviceId);
        if (index != -1) {
          final device = _discoveredDevices[index];
          _discoveredDevices[index] = device.copyWith(
            lastSeen: DateTime.now(),
          );
          notifyListeners();
        }
        return;
      }
      
      final name = result.name ?? '';
      final id = result.deviceId;
      
      // Debug: Print all discovered devices
      print('Found BLE device: $name (ID: $id)');
      print('  Service UUIDs: ${result.serviceUuids}');
      print('  Manufacturer Data: ${result.manufacturerData}');
      print('  RSSI: ${result.rssi}');
      
      // Check if it's a Meshtastic device
      if (_isMeshtasticDevice(name, result.serviceUuids, result.manufacturerData)) {
        final device = MeshtasticDevice(
          id: id,
          name: name.isNotEmpty ? name : 'Meshtastic Device',
          macAddress: id,
          lastSeen: DateTime.now(),
          deviceType: _determineDeviceType(name),
        );
        
        _discoveredIds.add(id);
        _discoveredDevices.add(device);
        notifyListeners();
        
        print('Added Meshtastic device: $name');
      } else if (name.isNotEmpty) {
        // For debugging: show all named devices
        print('Non-Meshtastic device found: $name');
        
        // Temporarily add all devices for debugging
        final device = MeshtasticDevice(
          id: id,
          name: '[Debug] $name',
          macAddress: id,
          lastSeen: DateTime.now(),
          deviceType: DeviceType.unknown,
        );
        
        _discoveredIds.add(id);
        _discoveredDevices.add(device);
        notifyListeners();
      }
    } catch (e) {
      print('Error handling scan result: $e');
    }
  }
  
  bool _isMeshtasticDevice(String name, List<String>? serviceUuids, Uint8List? manufacturerData) {
    final lowerName = name.toLowerCase();
    
    // Check device name patterns
    if (lowerName.contains('meshtastic') ||
        lowerName.contains('mesh') ||
        lowerName.contains('tbeam') ||
        lowerName.contains('t-beam') ||
        lowerName.contains('tlora') ||
        lowerName.contains('t-lora') ||
        lowerName.contains('heltec') ||
        lowerName.contains('rak') ||
        lowerName.contains('lilygo') ||
        lowerName.contains('wisblock')) {
      return true;
    }
    
    // Check for Meshtastic service UUID
    // Standard Meshtastic UUID: 6ba1b218-15a8-461f-9fa8-5dcae273eafd
    if (serviceUuids != null) {
      for (final uuid in serviceUuids) {
        if (uuid.toLowerCase().contains('6ba1b218') ||
            uuid.toLowerCase().contains('meshtastic')) {
          return true;
        }
      }
    }
    
    // Check if it could be an ESP32 or nRF52 device
    if (lowerName.contains('esp32') || 
        lowerName.contains('nrf52') ||
        lowerName.contains('nrf') ||
        lowerName.contains('nordic')) {
      return true;
    }
    
    return false;
  }
  
  DeviceType _determineDeviceType(String name) {
    final lowerName = name.toLowerCase();
    if (lowerName.contains('tbeam') || lowerName.contains('t-beam')) return DeviceType.tbeam;
    if (lowerName.contains('tlora') || lowerName.contains('t-lora')) return DeviceType.tlora;
    if (lowerName.contains('techo') || lowerName.contains('t-echo')) return DeviceType.techo;
    if (lowerName.contains('rak') || lowerName.contains('wisblock')) return DeviceType.rak4631;
    if (lowerName.contains('heltec')) return DeviceType.heltec;
    if (lowerName.contains('wiphone')) return DeviceType.wiphone;
    return DeviceType.unknown;
  }
  
  void stopScan() {
    try {
      QuickBlue.stopScan();
      _isScanning = false;
      notifyListeners();
      print('Bluetooth scan stopped. Found ${_discoveredDevices.length} devices.');
    } catch (e) {
      print('Error stopping scan: $e');
    }
  }
  
  Future<void> connectToDevice(MeshtasticDevice device) async {
    try {
      print('Connecting to device: ${device.name} (${device.id})');
      
      QuickBlue.connect(device.id);
      
      // Listen for connection state
      QuickBlue.setConnectionHandler((deviceId, state) {
        print('Device $deviceId connection state: $state');
        if (deviceId == device.id) {
          if (state == BlueScanResult.connectionState.connected) {
            print('Connected to ${device.name}');
            // Update device connection state
            final index = _discoveredDevices.indexWhere((d) => d.id == device.id);
            if (index != -1) {
              _discoveredDevices[index] = _discoveredDevices[index].copyWith(
                isConnected: true,
              );
              notifyListeners();
            }
          } else if (state == BlueScanResult.connectionState.disconnected) {
            print('Disconnected from ${device.name}');
            // Update device connection state
            final index = _discoveredDevices.indexWhere((d) => d.id == device.id);
            if (index != -1) {
              _discoveredDevices[index] = _discoveredDevices[index].copyWith(
                isConnected: false,
              );
              notifyListeners();
            }
          }
        }
      });
      
    } catch (e) {
      print('Error connecting to device: $e');
      throw e;
    }
  }
  
  Future<void> disconnectDevice(String deviceId) async {
    try {
      QuickBlue.disconnect(deviceId);
    } catch (e) {
      print('Error disconnecting device: $e');
    }
  }
  
  @override
  void dispose() {
    try {
      QuickBlue.stopScan();
    } catch (e) {
      // Ignore
    }
    _scanSubscription?.cancel();
    super.dispose();
  }
}