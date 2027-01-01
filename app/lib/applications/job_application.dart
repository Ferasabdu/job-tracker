import 'package:flutter/material.dart';

/// The names must match the Status values in the backend (main.py).
enum JobStatus {
  applied('Applied', Icons.send_outlined, Color(0xFF075985), Color(0xFFE0F2FE)),
  interview('Interview', Icons.event_outlined, Color(0xFF92400E), Color(0xFFFEF3C7)),
  offered('Offer', Icons.celebration_outlined, Color(0xFF166534), Color(0xFFDCFCE7)),
  rejected('Rejected', Icons.close, Color(0xFF991B1B), Color(0xFFFEE2E2));

  const JobStatus(this.label, this.icon, this.color, this.background);
  final String label;
  final IconData icon;
  final Color color, background;
}

class JobApplication {
  JobApplication({
    required this.id,
    required this.company,
    required this.position,
    required this.appliedOn,
    required this.status,
    this.url,
    this.notes,
  });

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    return JobApplication(
      id: json['id'] as int,
      company: json['company'] as String,
      position: json['position'] as String,
      appliedOn: DateTime.parse(json['applied_on'] as String),
      status: JobStatus.values.byName(json['status'] as String),
      url: json['url'] as String?,
      notes: json['notes'] as String?,
    );
  }

  final int id;
  final String company, position;
  final DateTime appliedOn;
  final JobStatus status;
  final String? url, notes;
}

String _two(int n) => n.toString().padLeft(2, '0');

/// 01.02.2027, for the screen
String formatDate(DateTime d) => '${_two(d.day)}.${_two(d.month)}.${d.year}';

/// 2027-02-01, for the backend
String isoDate(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';
