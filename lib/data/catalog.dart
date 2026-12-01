import 'package:flutter/material.dart';

import '../models/models.dart';

/// Demo data. Replace it with the services and people of your business,
/// or load them from your backend.
const List<Service> services = [
  Service(
    id: 'haircut',
    name: 'Haircut',
    category: 'Hair',
    duration: Duration(minutes: 30),
    priceCents: 2500,
    icon: Icons.content_cut_rounded,
  ),
  Service(
    id: 'beard',
    name: 'Beard trim',
    category: 'Hair',
    duration: Duration(minutes: 30),
    priceCents: 1500,
    icon: Icons.face_rounded,
  ),
  Service(
    id: 'color',
    name: 'Hair coloring',
    category: 'Hair',
    duration: Duration(minutes: 90),
    priceCents: 7000,
    icon: Icons.palette_outlined,
  ),
  Service(
    id: 'manicure',
    name: 'Manicure',
    category: 'Nails',
    duration: Duration(minutes: 45),
    priceCents: 2000,
    icon: Icons.back_hand_outlined,
  ),
  Service(
    id: 'facial',
    name: 'Facial care',
    category: 'Skin',
    duration: Duration(minutes: 60),
    priceCents: 4500,
    icon: Icons.spa_outlined,
  ),
];

const List<Professional> professionals = [
  Professional(
    id: 'alex',
    name: 'Alex Silva',
    role: 'Barber',
    serviceIds: {'haircut', 'beard'},
  ),
  Professional(
    id: 'bia',
    name: 'Bia Santos',
    role: 'Stylist',
    serviceIds: {'haircut', 'color', 'manicure'},
  ),
  Professional(
    id: 'carla',
    name: 'Carla Lima',
    role: 'Beautician',
    serviceIds: {'manicure', 'facial'},
  ),
];
