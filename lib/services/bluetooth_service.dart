import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/device.dart';

class BluetoothService {
  static final BluetoothService _instance = BluetoothService._internal();
  factory BluetoothService() => _instance;
  BluetoothService._internal();

  final _devicesController = StreamController<List<MeshtasticDevice>>.broadcast();
  Stream<List<MeshtasticDevice>> get devicesStream => _devicesController.stream;
  
  final List<MeshtasticDevice> _discoveredDevices = [];
  BluetoothDevice? _connectedDevice;
  StreamSubscription? _scanSubscription;
  
  Future<bool> isBluetoothAvailable() async {
    try {
      return await FlutterBluePlus.isAvailable;
    } catch (e) {
      print('Error checking Bluetooth availability: $e');
      return false;
    }
  }
  
  Future<bool> isBluetoothOn() async {
    try {
      final state = await FlutterBluePlus.adapterState.first;
      return state == BluetoothAdapterState.on;
    } catch (e) {
      print('Error checking Bluetooth state: $e');
      return false;
    }
  }
  
  Future<void> turnOnBluetooth() async {
    try {
      await FlutterBluePlus.turnOn();
    } catch (e) {
      print('Error turning on Bluetooth: $e');
    }
  }
  
  Future<void> startScan({Duration timeout = const Duration(seconds: 10)}) async {
    try {
      _discoveredDevices.clear();
      
      await _scanSubscription?.cancel();
      
      await FlutterBluePlus.startScan(
        timeout: timeout,
        withServices: [
          Guid('6ba1b218-15a8-461f-9fa8-5dcae273eafd'), // Meshtastic service UUID
        ],
      );
      
      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        for (ScanResult result in results) {
          if (_isMeshtasticDevice(result)) {
            final device = _convertToMeshtasticDevice(result);
            final index = _discoveredDevices.indexWhere((d) => d.id == device.id);
            
            if (index != -1) {
              _discoveredDevices[index] = device;
            } else {
              _discoveredDevices.add(device);
            }
            
            _devicesController.add(List.from(_discoveredDevices));
          }
        }
      });
    } catch (e) {
      print('Error starting scan: $e');
    }
  }
  
  Future<void> stopScan() async {
    try {
      await FlutterBluePlus.stopScan();
      await _scanSubscription?.cancel();
    } catch (e) {
      print('Error stopping scan: $e');
    }
  }
  
  Future<bool> connectToDevice(String deviceId) async {
    try {
      final device = await _findBluetoothDevice(deviceId);
      if (device == null) return false;
      
      await device.connect(
        timeout: const Duration(seconds: 10),
        autoConnect: false,
      );
      
      _connectedDevice = device;
      
      // Discover services
      await device.discoverServices();
      
      return true;
    } catch (e) {
      print('Error connecting to device: $e');
      return false;
    }
  }
  
  Future<void> disconnectDevice() async {
    try {
      await _connectedDevice?.disconnect();
      _connectedDevice = null;
    } catch (e) {
      print('Error disconnecting device: $e');
    }
  }
  
  Future<void> sendData(List<int> data) async {
    if (_connectedDevice == null) {
      throw Exception('No device connected');
    }
    
    try {
      final services = await _connectedDevice!.discoverServices();
      
      for (BluetoothService service in services) {
        if (service.uuid == Guid('6ba1b218-15a8-461f-9fa8-5dcae273eafd')) {
          for (BluetoothCharacteristic characteristic in service.characteristics) {
            if (characteristic.properties.write) {
              await characteristic.write(data);
              return;
            }
          }
        }
      }
      
      throw Exception('Write characteristic not found');
    } catch (e) {
      print('Error sending data: $e');
      rethrow;
    }
  }
  
  Stream<List<int>> receiveData() async* {
    if (_connectedDevice == null) {
      throw Exception('No device connected');
    }
    
    try {
      final services = await _connectedDevice!.discoverServices();
      
      for (BluetoothService service in services) {
        if (service.uuid == Guid('6ba1b218-15a8-461f-9fa8-5dcae273eafd')) {
          for (BluetoothCharacteristic characteristic in service.characteristics) {
            if (characteristic.properties.notify || characteristic.properties.read) {
              await characteristic.setNotifyValue(true);
              yield* characteristic.onValueReceived;
            }
          }
        }
      }
    } catch (e) {
      print('Error receiving data: $e');
    }
  }
  
  bool _isMeshtasticDevice(ScanResult result) {
    final name = result.device.platformName.toLowerCase();
    return name.contains('meshtastic') ||
           name.contains('mesh') ||
           name.contains('tbeam') ||
           name.contains('tlora') ||
           name.contains('heltec') ||
           result.advertisementData.serviceUuids.contains(
             Guid('6ba1b218-15a8-461f-9fa8-5dcae273eafd')
           );
  }
  
  MeshtasticDevice _convertToMeshtasticDevice(ScanResult result) {
    final deviceType = _determineDeviceType(result.device.platformName);
    
    return MeshtasticDevice(
      id: result.device.remoteId.str,
      name: result.device.platformName.isNotEmpty 
          ? result.device.platformName 
          : 'Unknown Meshtastic',
      macAddress: result.device.remoteId.str,
      lastSeen: DateTime.now(),
      deviceType: deviceType,
      batteryLevel: null,
      firmwareVersion: null,
      region: null,
    );
  }
  
  DeviceType _determineDeviceType(String name) {
    final lowerName = name.toLowerCase();
    if (lowerName.contains('tbeam')) return DeviceType.tbeam;
    if (lowerName.contains('tlora')) return DeviceType.tlora;
    if (lowerName.contains('techo')) return DeviceType.techo;
    if (lowerName.contains('rak')) return DeviceType.rak4631;
    if (lowerName.contains('heltec')) return DeviceType.heltec;
    if (lowerName.contains('wiphone')) return DeviceType.wiphone;
    return DeviceType.unknown;
  }
  
  Future<BluetoothDevice?> _findBluetoothDevice(String deviceId) async {
    try {
      final connectedDevices = await FlutterBluePlus.connectedDevices;
      for (var device in connectedDevices) {
        if (device.remoteId.str == deviceId) {
          return device;
        }
      }
      
      // Try to find in scan results
      final scanResults = await FlutterBluePlus.scanResults.first;
      for (var result in scanResults) {
        if (result.device.remoteId.str == deviceId) {
          return result.device;
        }
      }
      
      return null;
    } catch (e) {
      print('Error finding device: $e');
      return null;
    }
  }
  
  void dispose() {
    _scanSubscription?.cancel();
    _devicesController.close();
  }
}