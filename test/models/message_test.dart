import 'package:flutter_test/flutter_test.dart';
import 'package:meshtastic_ui/models/message.dart';

void main() {
  group('Message', () {
    test('should create a message with all properties', () {
      final now = DateTime.now();
      final message = Message(
        id: 'msg-123',
        text: 'Hello World',
        fromId: 'node-001',
        fromName: 'Alice',
        toId: 'node-002',
        toName: 'Bob',
        timestamp: now,
        type: MessageType.direct,
        isIncoming: true,
        isAcknowledged: true,
        hopLimit: 3,
        rssi: -65,
        snr: 7.5,
      );

      expect(message.id, 'msg-123');
      expect(message.text, 'Hello World');
      expect(message.fromId, 'node-001');
      expect(message.fromName, 'Alice');
      expect(message.toId, 'node-002');
      expect(message.toName, 'Bob');
      expect(message.timestamp, now);
      expect(message.type, MessageType.direct);
      expect(message.isIncoming, true);
      expect(message.isAcknowledged, true);
      expect(message.hopLimit, 3);
      expect(message.rssi, -65);
      expect(message.snr, 7.5);
    });

    test('should create a message with minimal properties', () {
      final now = DateTime.now();
      final message = Message(
        id: 'msg-123',
        text: 'Hello',
        fromId: 'node-001',
        timestamp: now,
      );

      expect(message.id, 'msg-123');
      expect(message.text, 'Hello');
      expect(message.fromId, 'node-001');
      expect(message.fromName, null);
      expect(message.toId, null);
      expect(message.toName, null);
      expect(message.timestamp, now);
      expect(message.type, MessageType.direct);
      expect(message.isIncoming, false);
      expect(message.isAcknowledged, false);
      expect(message.hopLimit, null);
      expect(message.rssi, null);
      expect(message.snr, null);
    });

    test('copyWith should create a new instance with updated values', () {
      final now = DateTime.now();
      final original = Message(
        id: 'msg-123',
        text: 'Original',
        fromId: 'node-001',
        timestamp: now,
      );

      final updated = original.copyWith(
        text: 'Updated',
        isAcknowledged: true,
        rssi: -70,
      );

      expect(updated.id, 'msg-123');
      expect(updated.text, 'Updated');
      expect(updated.fromId, 'node-001');
      expect(updated.isAcknowledged, true);
      expect(updated.rssi, -70);
      
      // Original should remain unchanged
      expect(original.text, 'Original');
      expect(original.isAcknowledged, false);
      expect(original.rssi, null);
    });

    test('should serialize to JSON correctly', () {
      final now = DateTime.now();
      final message = Message(
        id: 'msg-123',
        text: 'Hello World',
        fromId: 'node-001',
        fromName: 'Alice',
        toId: 'node-002',
        toName: 'Bob',
        timestamp: now,
        type: MessageType.broadcast,
        isIncoming: true,
        isAcknowledged: true,
        hopLimit: 3,
        rssi: -65,
        snr: 7.5,
      );

      final json = message.toJson();

      expect(json['id'], 'msg-123');
      expect(json['text'], 'Hello World');
      expect(json['fromId'], 'node-001');
      expect(json['fromName'], 'Alice');
      expect(json['toId'], 'node-002');
      expect(json['toName'], 'Bob');
      expect(json['timestamp'], now.toIso8601String());
      expect(json['type'], MessageType.broadcast.index);
      expect(json['isIncoming'], true);
      expect(json['isAcknowledged'], true);
      expect(json['hopLimit'], 3);
      expect(json['rssi'], -65);
      expect(json['snr'], 7.5);
    });

    test('should deserialize from JSON correctly', () {
      final now = DateTime.now();
      final json = {
        'id': 'msg-123',
        'text': 'Hello World',
        'fromId': 'node-001',
        'fromName': 'Alice',
        'toId': 'node-002',
        'toName': 'Bob',
        'timestamp': now.toIso8601String(),
        'type': MessageType.broadcast.index,
        'isIncoming': true,
        'isAcknowledged': true,
        'hopLimit': 3,
        'rssi': -65,
        'snr': 7.5,
      };

      final message = Message.fromJson(json);

      expect(message.id, 'msg-123');
      expect(message.text, 'Hello World');
      expect(message.fromId, 'node-001');
      expect(message.fromName, 'Alice');
      expect(message.toId, 'node-002');
      expect(message.toName, 'Bob');
      expect(message.timestamp.toIso8601String(), now.toIso8601String());
      expect(message.type, MessageType.broadcast);
      expect(message.isIncoming, true);
      expect(message.isAcknowledged, true);
      expect(message.hopLimit, 3);
      expect(message.rssi, -65);
      expect(message.snr, 7.5);
    });

    test('MessageType enum should have correct values', () {
      expect(MessageType.values.length, 7);
      expect(MessageType.direct.index, 0);
      expect(MessageType.broadcast.index, 1);
      expect(MessageType.group.index, 2);
      expect(MessageType.position.index, 3);
      expect(MessageType.telemetry.index, 4);
      expect(MessageType.nodeInfo.index, 5);
      expect(MessageType.routing.index, 6);
    });

    test('should handle broadcast messages correctly', () {
      final message = Message(
        id: 'msg-123',
        text: 'Broadcast message',
        fromId: 'node-001',
        timestamp: DateTime.now(),
        type: MessageType.broadcast,
      );

      expect(message.type, MessageType.broadcast);
      expect(message.toId, null); // Broadcast messages don't have specific recipient
    });

    test('should handle position messages correctly', () {
      final message = Message(
        id: 'msg-123',
        text: '37.7749,-122.4194',
        fromId: 'node-001',
        timestamp: DateTime.now(),
        type: MessageType.position,
      );

      expect(message.type, MessageType.position);
      expect(message.text, contains('37.7749'));
      expect(message.text, contains('-122.4194'));
    });
  });
}