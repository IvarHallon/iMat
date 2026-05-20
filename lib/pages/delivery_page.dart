import 'package:flutter/material.dart';
import '../app_theme.dart';

class DeliveryPage extends StatelessWidget {
  const DeliveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final days = [
      'Imorgon',
      'Onsdag',
      'Torsdag',
      'Fredag'
    ];

    final times = [
      '08:00 - 12:00',
      '12:00 - 16:00',
      '16:00 - 20:00'
    ];

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Välj leveranstid',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Välj dag',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            Wrap(
              spacing: 12,
              children: days
                  .map((d) => _choiceBox(d))
                  .toList(),
            ),

            const SizedBox(height: 30),

            const Text(
              'Välj tid',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            Wrap(
              spacing: 12,
              children: times
                  .map((t) => _choiceBox(t))
                  .toList(),
            ),

            const Spacer(),

            SizedBox(
              height: 70,
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.green,
                  foregroundColor: Colors.black,
                ),
                onPressed: () {},
                child: const Text(
                  'Bekräfta köp',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _choiceBox(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(
          color: AppTheme.border,
          width: 2,
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
