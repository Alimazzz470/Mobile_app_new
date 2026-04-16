import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

final timeTrackingQueueProvider = TimeTrackingQueue();

class TimeTrackingQueue {
  static const String _queueKey = 'time_tracking_offline_queue';
  static const String _pendingKey = 'time_tracking_pending';

  /// Adds a time tracking operation to the queue for later processing.
  Future<void> enqueue(TimeTrackingOperation operation) async {
    try {
      final queue = await _getQueue();
      queue.add(operation.toJson());
      await _saveQueue(queue);
      debugPrint('Enqueued time tracking operation: ${operation.type}');
    } catch (e) {
      debugPrint('Failed to enqueue operation: $e');
    }
  }

  /// Returns all pending operations.
  Future<List<TimeTrackingOperation>> getPending() async {
    try {
      final queue = await _getQueue();
      return queue.map((json) => TimeTrackingOperation.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Failed to get pending operations: $e');
      return [];
    }
  }

  /// Processes all pending operations.
  /// Returns number of successfully processed operations.
  Future<int> processPending(
    Future<bool> Function(TimeTrackingOperation) processor,
  ) async {
    final pending = await getPending();
    int processed = 0;

    for (final operation in pending) {
      try {
        final success = await processor(operation);
        if (success) {
          await dequeue(operation.id);
          processed++;
        }
      } catch (e) {
        debugPrint('Failed to process operation ${operation.id}: $e');
      }
    }

    return processed;
  }

  /// Removes a specific operation from the queue.
  Future<void> dequeue(String operationId) async {
    try {
      final queue = await _getQueue();
      queue.removeWhere((op) => op['id'] == operationId);
      await _saveQueue(queue);
    } catch (e) {
      debugPrint('Failed to dequeue operation: $e');
    }
  }

  /// Clears all pending operations.
  Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_queueKey);
    } catch (e) {
      debugPrint('Failed to clear queue: $e');
    }
  }

  /// Returns true if there are pending operations.
  Future<bool> hasPending() async {
    final queue = await _getQueue();
    return queue.isNotEmpty;
  }

  Future<List<Map<String, dynamic>>> _getQueue() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_queueKey);
    if (jsonString == null) return [];

    final list = jsonDecode(jsonString) as List;
    return list.cast<Map<String, dynamic>>();
  }

  Future<void> _saveQueue(List<Map<String, dynamic>> queue) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_queueKey, jsonEncode(queue));
  }
}

enum TimeTrackingOperationType {
  startTracking,
  stopTracking,
  startBreak,
  endBreak,
  submitSignature,
}

class TimeTrackingOperation {
  final String id;
  final TimeTrackingOperationType type;
  final Map<String, dynamic> data;
  final DateTime timestamp;

  TimeTrackingOperation({
    required this.id,
    required this.type,
    required this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory TimeTrackingOperation.fromJson(Map<String, dynamic> json) {
    return TimeTrackingOperation(
      id: json['id'] as String,
      type: TimeTrackingOperationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TimeTrackingOperationType.startTracking,
      ),
      data: Map<String, dynamic>.from(json['data'] ?? {}),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'data': data,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
