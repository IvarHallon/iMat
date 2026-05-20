import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../model/imat_data_handler.dart';
import '../model/imat/shopping_item.dart';

class CartPage extends StatefulWidget {
  final VoidCallback onCheckout; 

  const CartPage({
    super.key,
    required this.onCheckout,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  Widget build(BuildContext context) {
    final iMat = context.watch<ImatDataHandler>();
    final items = iMat.getShoppingCart().items;

    final total = items.fold<double>(
      0,
      (sum, item) => sum + item.total,
    );

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Din varukorg',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 24),

          Expanded(
            child: GridView.builder(
              itemCount: items.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 24,
                crossAxisSpacing: 24,
                childAspectRatio: 2.6,
              ),
              itemBuilder: (_, i) {
                return _CartItem(item: items[i]);
              },
            ),
          ),

          const SizedBox(height: 20),

          // TOTAL
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(AppTheme.cardRadius),
              border:
                  Border.all(color: AppTheme.border, width: 2),
            ),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Totalt:',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${total.toStringAsFixed(2)} kr',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.green,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // CHECKOUT
          Center(
            child: SizedBox(
              height: 72,
              width: 500,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.green,
                  foregroundColor: Colors.black,
                ),
                onPressed: widget.onCheckout, 
                child: const Text(
                  'Gå till kassan',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// ITEM 

class _CartItem extends StatefulWidget {
  final ShoppingItem item;
  const _CartItem({required this.item});

  @override
  State<_CartItem> createState() => _CartItemState();
}

class _CartItemState extends State<_CartItem> {
  bool hovering = false;

  @override
  Widget build(BuildContext context) {
    final iMat = context.read<ImatDataHandler>();

    return MouseRegion(
      onEnter: (_) => setState(() => hovering = true),
      onExit: (_) => setState(() => hovering = false),
      child: Container(
        padding: const EdgeInsets.all(20),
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
        child: Row(
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: iMat.getImage(widget.item.product),
            ),

            const SizedBox(width: 24),

            Expanded(
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                crossAxisAlignment:
                    CrossAxisAlignment.center,
                children: [
                  Text(
                    widget.item.product.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      _qty(Icons.remove, Colors.red, Colors.white, () {
                        iMat.shoppingCartUpdate(
                          widget.item,
                          delta: -1,
                        );
                      }),
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          widget.item.amount.toInt().toString(),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _qty(Icons.add, AppTheme.green, Colors.white, () {
                        iMat.shoppingCartAdd(widget.item);
                      }),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 24),

            Column(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.red,
                    size: 30,
                  ),
                  onPressed: () =>
                      iMat.shoppingCartRemove(widget.item),
                ),

                Text(
                  '${widget.item.product.price.toStringAsFixed(2)} ${widget.item.product.unit}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                Text(
                  '${widget.item.total.toStringAsFixed(2)} kr',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _qty(
    IconData icon,
    Color bg,
    Color fg,
    VoidCallback onTap,
  ) {
    return SizedBox(
      width: 44,
      height: 44,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          padding: EdgeInsets.zero,
        ),
        onPressed: onTap,
        child: Icon(icon, size: 24),
      ),
    );
  }
}
