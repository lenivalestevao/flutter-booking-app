import 'package:flutter/material.dart';

class Service {
  const Service({
    required this.id,
    required this.name,
    required this.category,
    required this.duration,
    required this.priceCents,
    required this.icon,
  });

  final String id;
  final String name;
  final String category;
  final Duration duration;
  final int priceCents;
  final IconData icon;
}

class Professional {
  const Professional({
    required this.id,
    required this.name,
    required this.role,
    required this.serviceIds,
  });

  final String id;
  final String name;
  final String role;
  final Set<String> serviceIds;

  bool offers(Service service) => serviceIds.contains(service.id);

  String get initials => name
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
}

class Booking {
  const Booking({
    required this.id,
    required this.service,
    required this.professional,
    required this.start,
    required this.customerName,
    required this.phone,
    this.cancelled = false,
  });

  final String id;
  final Service service;
  final Professional professional;
  final DateTime start;
  final String customerName;
  final String phone;
  final bool cancelled;

  DateTime get end => start.add(service.duration);

  Booking copyWith({
    DateTime? start,
    Professional? professional,
    bool? cancelled,
  }) {
    return Booking(
      id: id,
      service: service,
      professional: professional ?? this.professional,
      start: start ?? this.start,
      customerName: customerName,
      phone: phone,
      cancelled: cancelled ?? this.cancelled,
    );
  }
}
