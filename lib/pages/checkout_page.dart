import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../model/imat_data_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CheckoutPage extends StatefulWidget {
  final VoidCallback onBack;

  const CheckoutPage({
    super.key,
    required this.onBack,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String? selectedDay;
  String? selectedTime;
  String delivery = 'Hemleverans';
  bool done = false;

  final times = const ['08-12', '12-16', '16-20'];

  final weekdays = const ['Mån','Tis','Ons','Tor','Fre','Lör','Sön'];
  final months = const ['jan','feb','mar','apr','maj','jun','jul','aug','sep','okt','nov','dec'];

  List<String> getDays() {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final d = now.add(Duration(days: i + 1));
      return '${weekdays[d.weekday - 1]} ${d.day} ${months[d.month - 1]}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final iMat = context.watch<ImatDataHandler>();
    final total = iMat.shoppingCartTotal();
    final days = getDays();

    if (done) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(40),
          width: 650,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            border: Border.all(color: AppTheme.border, width: 2),
          ),
          child: const Text(
            'Tack för ditt köp!\n\nDin beställning finns under Tidigare köp.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),

      // STOPPAR overflow
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Välj leveranstid',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            // DAGAR + LEVERANS
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // DAGAR
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const Text(
                        'Dag',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 15),

                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: days.map((d) => _box(
                          d,
                          selectedDay == d,
                          () => setState(() => selectedDay = d),
                        )).toList(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 40),

                // LEVERANS
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const Text(
                        'Leverans',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 15),

                      _box(
                        'Hemleverans',
                        delivery == 'Hemleverans',
                        () => setState(() => delivery = 'Hemleverans'),
                      ),

                      const SizedBox(height: 16),

                      _box(
                        'Upphämtning',
                        delivery == 'Upphämtning',
                        () => setState(() => delivery = 'Upphämtning'),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // TID
            const Text(
              'Tid',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            Row(
              children: times.map((t) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: _box(
                      t,
                      selectedTime == t,
                      () => setState(() => selectedTime = t),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 40),

            // TOTAL + KNAPP
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Att betala: ${total.toStringAsFixed(2)} kr',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                SizedBox(
                  height: 75,
                  width: 280,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.green,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: selectedDay != null && selectedTime != null
                        ? () async {

                            final prefs = await SharedPreferences.getInstance();

                            final hasData =
                                (prefs.getString('name') ?? '').isNotEmpty &&
                                (prefs.getString('address') ?? '').isNotEmpty;

                            if (!hasData) {
                              _showMissingInfo(context);
                              return;
                            }

                            iMat.placeOrder();
                            setState(() => done = true);
                          }
                        : null,
                    child: const Text(
                      'Genomför köp',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // INFO RUTA
  void _showMissingInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Center(
        child: Container(
          width: 700,
          padding: const EdgeInsets.all(50),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            border: Border.all(color: AppTheme.border, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              const Text(
                'Du måste fylla i dina uppgifter först',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 25),

              const Text(
                'Gå till Konto och fyll i dina uppgifter innan du kan slutföra ditt köp.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24),
              ),

              const SizedBox(height: 40),

              Row(
                children: [

                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.green,
                        foregroundColor: Colors.black,
                        minimumSize: const Size(0, 70),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onBack();
                      },
                      child: const Text('Gå till konto', style: TextStyle(fontSize: 22)),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.black,
                        minimumSize: const Size(0, 70),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Stäng', style: TextStyle(fontSize: 22)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _box(String text, bool selected, VoidCallback tap) {
    bool hovering = false;

    return StatefulBuilder(
      builder: (context, setState) {
        return MouseRegion(
          onEnter: (_) => setState(() => hovering = true),
          onExit: (_) => setState(() => hovering = false),
          child: GestureDetector(
            onTap: tap,
            child: Container(
              height: 85,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppTheme.green : Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                border: Border.all(
                  color: hovering || selected
                      ? AppTheme.green
                      : AppTheme.border,
                  width: 2,
                ),
              ),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
