import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/booking_store.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'success_screen.dart';

class ConfirmScreen extends StatefulWidget {
  const ConfirmScreen({
    super.key,
    required this.service,
    required this.professional,
    required this.start,
  });

  final Service service;
  final Professional professional;
  final DateTime start;

  @override
  State<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends State<ConfirmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _confirm() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    try {
      final booking = BookingScope.of(context).book(
        service: widget.service,
        professional: widget.professional,
        start: widget.start,
        customerName: _name.text,
        phone: _phone.text,
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(
          builder: (_) => SuccessScreen(booking: booking),
        ),
        (route) => route.isFirst,
      );
    } on SlotTakenException catch (error) {
      showMessage(context, error.toString());
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm')),
      bottomNavigationBar: BottomAction(
        label: 'Confirm booking',
        onPressed: _confirm,
      ),
      body: Centered(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        _Line(widget.service.icon, widget.service.name),
                        _Line(Icons.person_outline_rounded,
                            widget.professional.name),
                        _Line(
                          Icons.event_outlined,
                          '${Format.date(widget.start)} at '
                          '${Format.time(widget.start)}',
                        ),
                        _Line(Icons.payments_outlined,
                            Format.price(widget.service.priceCents)),
                      ],
                    ),
                  ),
                ),
                const SectionTitle('Your details'),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (value) => (value ?? '').trim().length < 2
                      ? 'Please enter your name'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  onFieldSubmitted: (_) => _confirm(),
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (value) =>
                      (value ?? '').replaceAll(RegExp(r'\D'), '').length < 8
                          ? 'Please enter a valid phone number'
                          : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ListTile(dense: true, leading: Icon(icon), title: Text(text));
  }
}
