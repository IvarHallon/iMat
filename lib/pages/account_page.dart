import 'package:flutter/material.dart';
import 'package:imat_app/app_theme.dart';
import '../model/imat_data_handler.dart';
import 'package:provider/provider.dart';


class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {

  final name = TextEditingController();
  final address = TextEditingController();
  final zip = TextEditingController();
  final city = TextEditingController();
  final phone = TextEditingController();

  final card = TextEditingController();
  final date = TextEditingController();
  final cvc = TextEditingController();
  final swish = TextEditingController();

  String paymentMethod = 'Kort';

  bool hoverSave = false;
  bool hoverDelete = false;

  bool saved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
    });
  }

  @override
  void dispose() {
    name.dispose();
    address.dispose();
    zip.dispose();
    city.dispose();
    phone.dispose();
    card.dispose();
    date.dispose();
    cvc.dispose();
    swish.dispose();
    super.dispose();
  }

  void _load() {
    final iMat = context.read<ImatDataHandler>();
    final extras = iMat.getExtras();

    if (!extras.containsKey('account')) return;

    final data = Map<String, dynamic>.from(extras['account']);

    name.text = data['name'] ?? '';
    address.text = data['address'] ?? '';
    zip.text = data['zip'] ?? '';
    city.text = data['city'] ?? '';
    phone.text = data['phone'] ?? '';

    card.text = data['card'] ?? '';
    date.text = data['date'] ?? '';
    cvc.text = data['cvc'] ?? '';
    swish.text = data['swish'] ?? '';

    paymentMethod = data['paymentMethod'] ?? 'Kort';

    setState(() {});
  }

  void _save() {
    final iMat = context.read<ImatDataHandler>();

    final data = {
      'name': name.text,
      'address': address.text,
      'zip': zip.text,
      'city': city.text,
      'phone': phone.text,
      'card': card.text,
      'date': date.text,
      'cvc': cvc.text,
      'swish': swish.text,
      'paymentMethod': paymentMethod,
    };

    iMat.addExtra('account', data);

    setState(() => saved = true);

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => saved = false);
    });
  }

  void _deleteAll() {
    final iMat = context.read<ImatDataHandler>();
    iMat.removeExtra('account');

    setState(() {
      name.clear();
      address.clear();
      zip.clear();
      city.clear();
      phone.clear();
      card.clear();
      date.clear();
      cvc.clear();
      swish.clear();
      paymentMethod = 'Kort';
      saved = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Uppgifter borttagna')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Leveransuppgifter',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                _input(name, 'För- och efternamn'),
                _input(address, 'Gata och nummer'),

                Row(
                  children: [
                    Expanded(child: _input(zip, '12345')),
                    const SizedBox(width: 12),
                    Expanded(child: _input(city, 'Stad')),
                  ],
                ),

                _input(phone, 'Telefonnummer'),
              ],
            ),
          ),

          const SizedBox(width: 40),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  'Betalning',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(child: _choice('Kort')),
                    const SizedBox(width: 12),
                    Expanded(child: _choice('Swish')),
                    const SizedBox(width: 12),
                    Expanded(child: _choice('Faktura')),
                  ],
                ),

                const SizedBox(height: 20),

                if (paymentMethod == 'Kort') ...[
                  _input(card, '1234 5678 9012 3456'),

                  Row(
                    children: [
                      Expanded(child: _input(date, 'MM/YY')),
                      const SizedBox(width: 12),
                      Expanded(child: _input(cvc, '123')),
                    ],
                  ),
                ],

                if (paymentMethod == 'Swish')
                  _input(swish, '070-...'),

                if (paymentMethod == 'Faktura')
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text(
                      'Betala via faktura efter leverans.',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),

                const SizedBox(height: 40),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [

                    MouseRegion(
                      onEnter: (_) => setState(() => hoverDelete = true),
                      onExit: (_) => setState(() => hoverDelete = false),
                      child: GestureDetector(
                        onTap: _deleteAll,
                        child: Container(
                          height: 70,
                          width: 240,
                          alignment: Alignment.center,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius:
                                BorderRadius.circular(AppTheme.cardRadius),
                            border: Border.all(
                              color: hoverDelete
                                  ? Colors.red
                                  : AppTheme.border,
                              width: 2,
                            ),
                          ),
                          child: const Text(
                            'Ta bort uppgifter',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),

                    MouseRegion(
                      onEnter: (_) => setState(() => hoverSave = true),
                      onExit: (_) => setState(() => hoverSave = false),
                      child: GestureDetector(
                        onTap: _save,
                        child: Container(
                          height: 70,
                          width: 240,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: saved
                                ? Colors.green
                                : AppTheme.green,
                            borderRadius:
                                BorderRadius.circular(AppTheme.cardRadius),
                            border: Border.all(
                              color: hoverSave
                                  ? AppTheme.green
                                  : AppTheme.border,
                              width: 2,
                            ),
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              saved ? 'Sparat!' : 'Spara uppgifter',
                              key: ValueKey(saved),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _input(TextEditingController controller, String hint) {
    bool hovering = false;

    return StatefulBuilder(
      builder: (context, setState) {
        return MouseRegion(
          onEnter: (_) => setState(() => hovering = true),
          onExit: (_) => setState(() => hovering = false),
          child: Container(
            height: 56,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(AppTheme.cardRadius),
              border: Border.all(
                color: hovering
                    ? AppTheme.green
                    : AppTheme.border,width: 2,
              ),
            ),
            child: TextField(
              controller: controller,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _choice(String value) {
    bool hovering = false;
    final active = paymentMethod == value;

    return StatefulBuilder(
      builder: (context, setState) {
        return MouseRegion(
          onEnter: (_) => setState(() => hovering = true),
          onExit: (_) => setState(() => hovering = false),
          child: GestureDetector(
            onTap: () {
              setState(() {});
              this.setState(() => paymentMethod = value);
            },
            child: Container(
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? AppTheme.green : Colors.white,
                borderRadius:
                    BorderRadius.circular(AppTheme.cardRadius),
                border: Border.all(
                  color: hovering
                      ? AppTheme.green
                      : AppTheme.border,
                  width: 2,
                ),
              ),
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
