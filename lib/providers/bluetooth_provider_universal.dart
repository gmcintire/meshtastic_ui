import 'package:flutter/foundation.dart';
import 'package:universal_ble/universal_ble.dart';
import 'dart:async';
import '../models/device.dart';

class BluetoothProvider extends ChangeNotifier {
  bool _isBluetoothEnabled = false;
  bool _isScanning = false;
  List<MeshtasticDevice> _discoveredDevices = [];
  final Set<String> _discoveredIds = {};
  
  bool get isBluetoothEnabled => _isBluetoothEnabled;
  bool get isScanning => _isScanning;
  List<MeshtasticDevice> get discoveredDevices => _discoveredDevices;
  
  BluetoothProvider() {
    _initBluetooth();
  }
  
  Future<void> _initBluetooth() async {
    try {
      // Check Bluetooth availability
      final state = await UniversalBle.getBluetoothAvailabilityState();
      _isBluetoothEnabled = state == AvailabilityState.poweredOn;
      
      // If Bluetooth is off, try to enable it
      if (!_isBluetoothEnabled) {
        print('Bluetooth is off, attempting to enable...');
        await UniversalBle.enableBluetooth();
        // Check again
        final newState = await UniversalBle.getBluetoothAvailabilityState();
        _isBluetoothEnabled = newState == AvailabilityState.poweredOn;
      }
      
      notifyListeners();
      
      // Set callback for availability changes
      UniversalBle.onAvailabilityChange = (state) {
        _isBluetoothEnabled = state == AvailabilityState.poweredOn;
        if (_isBluetoothEnabled && !_isScanning) {
          // Auto-start scanning when Bluetooth becomes available
          startScan();
        }
        notifyListeners();
      };
      
      // Set callback for scan results
      UniversalBle.onScanResult = (scanResult) {
        _handleScanResult(scanResult);
      };
      
      // Set callback for connection changes
      UniversalBle.onConnectionChange = (deviceId, state) {
        print('Connection state changed for $deviceId: $state');
        final index = _discoveredDevices.indexWhere((d) => d.id == deviceId);
        if (index != -1) {
          _discoveredDevices[index] = _discoveredDevices[index].copyWith(
            isConnected: state == BleConnectionState.connected,
          );
          notifyListeners();
        }
      };
      
      print('Bluetooth initialized. Enabled: $_isBluetoothEnabled');
      
      // Start scanning immediately if Bluetooth is enabled
      if (_isBluetoothEnabled) {
        startScan();
      }
    } catch (e) {
      print('Error initializing Bluetooth: $e');
      _isBluetoothEnabled = false;
      notifyListeners();
    }
  }
  
  Future<void> enableBluetooth() async {
    try {
      // Request to enable Bluetooth (may not work on all platforms)
      await UniversalBle.enableBluetooth();
      
      // Check status again
      final state = await UniversalBle.getBluetoothAvailabilityState();
      _isBluetoothEnabled = state == AvailabilityState.poweredOn;
      notifyListeners();
    } catch (e) {
      print('Error enabling Bluetooth: $e');
      _isBluetoothEnabled = false;
      notifyListeners();
    }
  }
  
  Future<void> startScan() async {
    if (_isScanning) return;
    if (!_isBluetoothEnabled) {
      print('Cannot scan: Bluetooth is not enabled');
      return;
    }
    
    _isScanning = true;
    // Don't clear devices for continuous scanning
    notifyListeners();
    
    try {
      print('Starting Bluetooth scan...');
      
      // Start scanning without filter to see all devices
      await UniversalBle.startScan(
        scanFilter: ScanFilter(
          withServices: [], // Empty to scan all devices
        ),
      );
      
      // Restart scan periodically to keep finding devices
      Future.delayed(const Duration(seconds: 10), () {
        if (_isScanning) {
          stopScan();
          // Restart scan after a brief pause
          Future.delayed(const Duration(milliseconds: 500), () {
            if (_isBluetoothEnabled) {
              startScan();
            }
          });
        }
      });
      
    } catch (e) {
      print('Error during scan: $e');
      _isScanning = false;
      notifyListeners();
    }
  }
  
  void _handleScanResult(BleDevice device) {
    try {
      // Skip if already discovered
      if (_discoveredIds.contains(device.deviceId)) {
        // Update last seen
        final index = _discoveredDevices.indexWhere((d) => d.id == device.deviceId);
        if (index != -1) {
          _discoveredDevices[index] = _discoveredDevices[index].copyWith(
            lastSeen: DateTime.now(),
          );
        }
        return;
      }
      
      final name = device.name ?? '';
      final id = device.deviceId;
      
      // Debug: Print all discovered devices
      print('Found BLE device: $name (ID: $id)');
      print('  Service UUIDs: ${device.services}');
      print('  Manufacturer Data: ${device.manufacturerData}');
      print('  RSSI: ${device.rssi}');
      
      // Only add if it's a Meshtastic device
      final isMeshtastic = _isMeshtasticDevice(name, device.services);
      
      if (isMeshtastic) {
        print('Found Meshtastic device: $name');
        
        // Use the actual device name if available
        String deviceName = name;
        if (deviceName.isEmpty) {
          // Generate a more friendly name based on last part of MAC address
          final parts = id.split(':');
          if (parts.length >= 2) {
            deviceName = 'Meshtastic ${parts[parts.length - 2].toUpperCase()}:${parts[parts.length - 1].toUpperCase()}';
          } else {
            deviceName = 'Meshtastic ${id.substring(0, 8)}';
          }
        }
        
        final meshtasticDevice = MeshtasticDevice(
          id: id,
          name: deviceName,
          macAddress: id,
          lastSeen: DateTime.now(),
          deviceType: _determineDeviceType(name),
        );
        
        _discoveredIds.add(id);
        _discoveredDevices.add(meshtasticDevice);
        notifyListeners();
        
        print('Added Meshtastic device: $deviceName');
      }
      
    } catch (e) {
      print('Error handling scan result: $e');
    }
  }
  
  bool _isMeshtasticDevice(String? name, List<String>? serviceUuids) {
    // First priority: Check for Meshtastic service UUID
    // Standard Meshtastic UUID: 6ba1b218-15a8-461f-9fa8-5dcae273eafd
    if (serviceUuids != null && serviceUuids.isNotEmpty) {
      for (final uuid in serviceUuids) {
        if (uuid.toLowerCase().contains('6ba1b218-15a8-461f-9fa8-5dcae273eafd') ||
            uuid.toLowerCase().contains('6ba1b218')) {
          return true; // Definitely a Meshtastic device
        }
      }
    }
    
    // If no name and no service UUID, can't identify
    if ((name == null || name.isEmpty) && (serviceUuids == null || serviceUuids.isEmpty)) return false;
    
    // If no name but has service UUIDs already checked above, not Meshtastic
    if (name == null || name.isEmpty) return false;
    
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
    
    // Check if it could be an ESP32 or nRF52 device (lower confidence)
    if (lowerName.contains('esp32') || 
        lowerName.contains('nrf52') ||
        lowerName.contains('nrf') ||
        lowerName.contains('nordic')) {
      return true;
    }
    
    return false;
  }
  
  DeviceType _determineDeviceType(String? name) {
    if (name == null) return DeviceType.unknown;
    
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
      UniversalBle.stopScan();
      _isScanning = false;
      notifyListeners();
      print('Bluetooth scan stopped. Found ${_discoveredDevices.length} devices.');
    } catch (e) {
      print('Error stopping scan: $e');
      _isScanning = false;
      notifyListeners();
    }
  }
  
  Future<void> connectToDevice(MeshtasticDevice device) async {
    try {
      print('Connecting to device: ${device.name} (${device.id})');
      
      await UniversalBle.connect(device.id);
      
      // Update device connection state
      final index = _discoveredDevices.indexWhere((d) => d.id == device.id);
      if (index != -1) {
        _discoveredDevices[index] = _discoveredDevices[index].copyWith(
          isConnected: true,
        );
        notifyListeners();
      }
      
      print('Connected to ${device.name}');
      
      // Discover services
      await UniversalBle.discoverServices(device.id);
      
    } catch (e) {
      print('Error connecting to device: $e');
      throw e;
    }
  }
  
  Future<void> disconnectDevice(String deviceId) async {
    try {
      await UniversalBle.disconnect(deviceId);
      
      // Update device connection state
      final index = _discoveredDevices.indexWhere((d) => d.id == deviceId);
      if (index != -1) {
        _discoveredDevices[index] = _discoveredDevices[index].copyWith(
          isConnected: false,
        );
        notifyListeners();
      }
    } catch (e) {
      print('Error disconnecting device: $e');
    }
  }
  
  @override
  void dispose() {
    try {
      UniversalBle.stopScan();
    } catch (e) {
      // Ignore
    }
    super.dispose();
  }
}