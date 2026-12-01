import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../widgets/common.dart';
import 'schedule_screen.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  String _query = '';
  String? _category;

  @override
  Widget build(BuildContext context) {
    final categories = services.map((s) => s.category).toSet().toList();
    final query = _query.trim().toLowerCase();
    final results = services
        .where((s) =>
            (_category == null || s.category == _category) &&
            s.name.toLowerCase().contains(query))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Book an appointment')),
      body: Centered(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            TextField(
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search services',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                for (final category in categories)
                  ChoiceChip(
                    label: Text(category),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (results.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('No services found')),
              ),
            for (final service in results)
              ServiceCard(
                service: service,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ScheduleScreen(service: service),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
