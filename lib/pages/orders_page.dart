import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/imat_data_handler.dart';
import '../model/imat/order.dart';
import '../app_theme.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final iMat = context.watch<ImatDataHandler>();

    // Kopiera lista och sortera (senaste först)
    final List<Order> orders = List.from(iMat.orders);
    orders.sort((a, b) => b.date.compareTo(a.date));

    return Padding(
      padding: const EdgeInsets.all(24),
      child: ListView(
        children: orders.map((order) {

          final double total = order.items.fold(
            0,
            (sum, item) => sum + item.amount * item.product.price,
          );

          final String date = order.date.toString().split(' ')[0];

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(AppTheme.cardRadius),
              border: Border.all(
                color: AppTheme.border,
                width: 2,
              ),
            ),

            child: ExpansionTile(
              tilePadding: const EdgeInsets.all(20),

              // RUBRIK
              title: Text(
                'Order ${order.orderNumber}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              // TEXT
              subtitle: Text(
                '$date • ${order.items.length} varor • ${total.toStringAsFixed(2)} kr',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              children: [

                const Divider(),

                // PRODUKTER
                ...order.items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [

                        SizedBox(
                          width: 80,
                          height: 80,
                          child: iMat.getImage(item.product),
                        ),

                        const SizedBox(width: 20),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [

                              Text(
                                item.product.name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Text(
                                '${item.product.price.toStringAsFixed(2)} kr',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Text(
                          'x${item.amount.toInt()}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),

                const SizedBox(height: 10),

                // TOTAL
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Totalt:',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        '${total.toStringAsFixed(2)} kr',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.green,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // KÖP IGEN KNAPP
                _ReorderButton(order: order),

                const SizedBox(height: 20),
              ],
            ),
          );

        }).toList(),
      ),
    );
  }
}

// KÖP IGEN KNAPP


class _ReorderButton extends StatefulWidget {
  final Order order;

  const _ReorderButton({required this.order});

  @override
  State<_ReorderButton> createState() => _ReorderButtonState();
}

class _ReorderButtonState extends State<_ReorderButton> {
  bool hovering = false;

  @override
  Widget build(BuildContext context) {
    final iMat = context.read<ImatDataHandler>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: MouseRegion(
        onEnter: (_) => setState(() => hovering = true),
        onExit: (_) => setState(() => hovering = false),

        child: GestureDetector(
          onTap: () {

            for (var item in widget.order.items) {
              iMat.shoppingCartAdd(item);
            }

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Varor tillagda i varukorgen'),
              ),
            );
          },

          child: Container(
            height: 70,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(AppTheme.cardRadius),
              border: Border.all(
                color: hovering
                    ? AppTheme.green
                    : AppTheme.border,
                width: 2,
              ),
            ),
            child: const Text(
              'Köp igen',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ),
    );
  }
}