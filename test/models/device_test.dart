import 'package:flutter_test/flutter_test.dart';
import 'package:meshtastic_ui/models/device.dart';

void main() {
  group('MeshtasticDevice', () {
    test('should create a device with all properties', () {
      final now = DateTime.now();
      final device = MeshtasticDevice(
        id: 'test-123',
        name: 'Test Device',
        macAddress: 'AA:BB:CC:DD:EE:FF',
        batteryLevel: 75,
        isConnected: true,
        lastSeen: now,
        deviceType: DeviceType.tbeam,
        firmwareVersion: '2.1.0',
        region: 'US',
      );

      expect(device.id, 'test-123');
      expect(device.name, 'Test Device');
      expect(device.macAddress, 'AA:BB:CC:DD:EE:FF');
      expect(device.batteryLevel, 75);
      expect(device.isConnected, true);
      expect(device.lastSeen, now);
      expect(device.deviceType, DeviceType.tbeam);
      expect(device.firmwareVersion, '2.1.0');
      expect(device.region, 'US');
    });

    test('should create a device with minimal properties', () {
      final now = DateTime.now();
      final device = MeshtasticDevice(
        id: 'test-123',
        name: 'Test Device',
        lastSeen: now,
      );

      expect(device.id, 'test-123');
      expect(device.name, 'Test Device');
      expect(device.macAddress, null);
      expect(device.batteryLevel, null);
      expect(device.isConnected, false);
      expect(device.lastSeen, now);
      expect(device.deviceType, DeviceType.unknown);
      expect(device.firmwareVersion, null);
      expect(device.region, null);
    });

    test('copyWith should create a new instance with updated values', () {
      final now = DateTime.now();
      final original = MeshtasticDevice(
        id: 'test-123',
        name: 'Original Name',
        batteryLevel: 50,
        lastSeen: now,
      );

      final updated = original.copyWith(
        name: 'Updated Name',
        batteryLevel: 75,
        isConnected: true,
      );

      expect(updated.id, 'test-123');
      expect(updated.name, 'Updated Name');
      expect(updated.batteryLevel, 75);
      expect(updated.isConnected, true);
      expect(updated.lastSeen, now);
      
      // Original should remain unchanged
      expect(original.name, 'Original Name');
      expect(original.batteryLevel, 50);
      expect(original.isConnected, false);
    });

    test('should serialize to JSON correctly', () {
      final now = DateTime.now();
      final device = MeshtasticDevice(
        id: 'test-123',
        name: 'Test Device',
        macAddress: 'AA:BB:CC:DD:EE:FF',
        batteryLevel: 75,
        isConnected: true,
        lastSeen: now,
        deviceType: DeviceType.tbeam,
        firmwareVersion: '2.1.0',
        region: 'US',
      );

      final json = device.toJson();

      expect(json['id'], 'test-123');
      expect(json['name'], 'Test Device');
      expect(json['macAddress'], 'AA:BB:CC:DD:EE:FF');
      expect(json['batteryLevel'], 75);
      expect(json['isConnected'], true);
      expect(json['lastSeen'], now.toIso8601String());
      expect(json['deviceType'], DeviceType.tbeam.index);
      expect(json['firmwareVersion'], '2.1.0');
      expect(json['region'], 'US');
    });

    test('should deserialize from JSON correctly', () {
      final now = DateTime.now();
      final json = {
        'id': 'test-123',
        'name': 'Test Device',
        'macAddress': 'AA:BB:CC:DD:EE:FF',
        'batteryLevel': 75,
        'isConnected': true,
        'lastSeen': now.toIso8601String(),
        'deviceType': DeviceType.tbeam.index,
        'firmwareVersion': '2.1.0',
        'region': 'US',
      };

      final device = MeshtasticDevice.fromJson(json);

      expect(device.id, 'test-123');
      expect(device.name, 'Test Device');
      expect(device.macAddress, 'AA:BB:CC:DD:EE:FF');
      expect(device.batteryLevel, 75);
      expect(device.isConnected, true);
      expect(device.lastSeen.toIso8601String(), now.toIso8601String());
      expect(device.deviceType, DeviceType.tbeam);
      expect(device.firmwareVersion, '2.1.0');
      expect(device.region, 'US');
    });

    test('should handle null values in JSON deserialization', () {
      final now = DateTime.now();
      final json = {
        'id': 'test-123',
        'name': 'Test Device',
        'lastSeen': now.toIso8601String(),
      };

      final device = MeshtasticDevice.fromJson(json);

      expect(device.id, 'test-123');
      expect(device.name, 'Test Device');
      expect(device.macAddress, null);
      expect(device.batteryLevel, null);
      expect(device.isConnected, false);
      expect(device.deviceType, DeviceType.unknown);
    });

    test('DeviceType enum should have correct values', () {
      expect(DeviceType.values.length, 8);
      expect(DeviceType.unknown.index, 0);
      expect(DeviceType.tbeam.index, 1);
      expect(DeviceType.tlora.index, 2);
      expect(DeviceType.techo.index, 3);
      expect(DeviceType.rak4631.index, 4);
      expect(DeviceType.heltec.index, 5);
      expect(DeviceType.wiphone.index, 6);
      expect(DeviceType.custom.index, 7);
    });
  });
}