import 'package:flutter_test/flutter_test.dart';
import 'package:meshtastic_ui/models/node.dart';

void main() {
  group('Node', () {
    test('should create a node with all properties', () {
      final now = DateTime.now();
      final node = Node(
        nodeId: 'node-001',
        name: 'Base Station',
        latitude: 37.7749,
        longitude: -122.4194,
        altitude: 50.5,
        batteryLevel: 85,
        lastHeard: now,
        rssi: -65,
        snr: 7.5,
        deviceMetrics: 'metrics',
        isOnline: true,
        role: NodeRole.router,
      );

      expect(node.nodeId, 'node-001');
      expect(node.name, 'Base Station');
      expect(node.latitude, 37.7749);
      expect(node.longitude, -122.4194);
      expect(node.altitude, 50.5);
      expect(node.batteryLevel, 85);
      expect(node.lastHeard, now);
      expect(node.rssi, -65);
      expect(node.snr, 7.5);
      expect(node.deviceMetrics, 'metrics');
      expect(node.isOnline, true);
      expect(node.role, NodeRole.router);
      expect(node.hasPosition, true);
    });

    test('hasPosition should return true when lat/lng are present', () {
      final node = Node(
        nodeId: 'node-001',
        latitude: 37.7749,
        longitude: -122.4194,
        lastHeard: DateTime.now(),
      );

      expect(node.hasPosition, true);
    });

    test('hasPosition should return false when lat/lng are null', () {
      final node = Node(
        nodeId: 'node-001',
        lastHeard: DateTime.now(),
      );

      expect(node.hasPosition, false);
    });

    test('hasPosition should return false when only latitude is present', () {
      final node = Node(
        nodeId: 'node-001',
        latitude: 37.7749,
        lastHeard: DateTime.now(),
      );

      expect(node.hasPosition, false);
    });

    test('hasPosition should return false when only longitude is present', () {
      final node = Node(
        nodeId: 'node-001',
        longitude: -122.4194,
        lastHeard: DateTime.now(),
      );

      expect(node.hasPosition, false);
    });

    test('copyWith should create a new instance with updated values', () {
      final now = DateTime.now();
      final original = Node(
        nodeId: 'node-001',
        name: 'Original',
        batteryLevel: 50,
        lastHeard: now,
      );

      final updated = original.copyWith(
        name: 'Updated',
        batteryLevel: 75,
        isOnline: true,
        latitude: 37.7749,
        longitude: -122.4194,
      );

      expect(updated.nodeId, 'node-001');
      expect(updated.name, 'Updated');
      expect(updated.batteryLevel, 75);
      expect(updated.isOnline, true);
      expect(updated.latitude, 37.7749);
      expect(updated.longitude, -122.4194);
      expect(updated.hasPosition, true);
      
      // Original should remain unchanged
      expect(original.name, 'Original');
      expect(original.batteryLevel, 50);
      expect(original.isOnline, false);
      expect(original.hasPosition, false);
    });

    test('should serialize to JSON correctly', () {
      final now = DateTime.now();
      final node = Node(
        nodeId: 'node-001',
        name: 'Base Station',
        latitude: 37.7749,
        longitude: -122.4194,
        altitude: 50.5,
        batteryLevel: 85,
        lastHeard: now,
        rssi: -65,
        snr: 7.5,
        deviceMetrics: 'metrics',
        isOnline: true,
        role: NodeRole.router,
      );

      final json = node.toJson();

      expect(json['nodeId'], 'node-001');
      expect(json['name'], 'Base Station');
      expect(json['latitude'], 37.7749);
      expect(json['longitude'], -122.4194);
      expect(json['altitude'], 50.5);
      expect(json['batteryLevel'], 85);
      expect(json['lastHeard'], now.toIso8601String());
      expect(json['rssi'], -65);
      expect(json['snr'], 7.5);
      expect(json['deviceMetrics'], 'metrics');
      expect(json['isOnline'], true);
      expect(json['role'], NodeRole.router.index);
    });

    test('should deserialize from JSON correctly', () {
      final now = DateTime.now();
      final json = {
        'nodeId': 'node-001',
        'name': 'Base Station',
        'latitude': 37.7749,
        'longitude': -122.4194,
        'altitude': 50.5,
        'batteryLevel': 85,
        'lastHeard': now.toIso8601String(),
        'rssi': -65,
        'snr': 7.5,
        'deviceMetrics': 'metrics',
        'isOnline': true,
        'role': NodeRole.router.index,
      };

      final node = Node.fromJson(json);

      expect(node.nodeId, 'node-001');
      expect(node.name, 'Base Station');
      expect(node.latitude, 37.7749);
      expect(node.longitude, -122.4194);
      expect(node.altitude, 50.5);
      expect(node.batteryLevel, 85);
      expect(node.lastHeard.toIso8601String(), now.toIso8601String());
      expect(node.rssi, -65);
      expect(node.snr, 7.5);
      expect(node.deviceMetrics, 'metrics');
      expect(node.isOnline, true);
      expect(node.role, NodeRole.router);
    });

    test('NodeRole enum should have correct values', () {
      expect(NodeRole.values.length, 7);
      expect(NodeRole.client.index, 0);
      expect(NodeRole.clientMute.index, 1);
      expect(NodeRole.router.index, 2);
      expect(NodeRole.routerClient.index, 3);
      expect(NodeRole.repeater.index, 4);
      expect(NodeRole.tracker.index, 5);
      expect(NodeRole.sensor.index, 6);
    });

    test('should handle different node roles correctly', () {
      final routerNode = Node(
        nodeId: 'router-001',
        lastHeard: DateTime.now(),
        role: NodeRole.router,
      );
      expect(routerNode.role, NodeRole.router);

      final repeaterNode = Node(
        nodeId: 'repeater-001',
        lastHeard: DateTime.now(),
        role: NodeRole.repeater,
      );
      expect(repeaterNode.role, NodeRole.repeater);

      final trackerNode = Node(
        nodeId: 'tracker-001',
        lastHeard: DateTime.now(),
        role: NodeRole.tracker,
      );
      expect(trackerNode.role, NodeRole.tracker);
    });

    test('should handle sensor nodes correctly', () {
      final sensorNode = Node(
        nodeId: 'sensor-001',
        lastHeard: DateTime.now(),
        role: NodeRole.sensor,
        deviceMetrics: 'temp:25C,humidity:60%',
      );

      expect(sensorNode.role, NodeRole.sensor);
      expect(sensorNode.deviceMetrics, contains('temp'));
      expect(sensorNode.deviceMetrics, contains('humidity'));
    });
  });
}