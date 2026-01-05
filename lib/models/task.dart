import 'package:flutter/material.dart';

// Priority enum สำหรับระดับความสำคัญ
enum Priority { high, medium, low }

// Task Model
class Task {
  final String id;
  String title;
  String description;
  Priority priority;
  bool isCompleted;
  final DateTime createdAt;
  final String? imageUrl;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = Priority.medium,
    this.isCompleted = false,
    DateTime? createdAt,
    this.imageUrl,
  }) : createdAt = createdAt ?? DateTime.now();

  // Factory สำหรับสร้าง Task ใหม่พร้อม unique ID
  factory Task.create({
    required String title,
    String description = '',
    Priority priority = Priority.medium,
    String? imageUrl,
  }) {
    return Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      priority: priority,
      imageUrl: imageUrl,
    );
  }

  // copyWith สำหรับ immutable updates
  Task copyWith({
    String? title,
    String? description,
    Priority? priority,
    bool? isCompleted,
    String? imageUrl,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
// Extension สำหรับ Priority UI
extension PriorityExtension on Priority {
  String get label {
    switch (this) {
      case Priority.high: return 'สูง';
      case Priority.medium: return 'กลาง';
      case Priority.low: return 'ต่ำ';
    }
  }

  Color get color {
    switch (this) {
      case Priority.high: return Colors.red;
      case Priority.medium: return Colors.orange;
      case Priority.low: return Colors.green;
    }
  }

  IconData get icon {
    switch (this) {
      case Priority.high: return Icons.priority_high;
      case Priority.medium: return Icons.remove;
      case Priority.low: return Icons.arrow_downward;
    }
  }
}