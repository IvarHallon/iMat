import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../model/imat_data_handler.dart';
import '../model/imat/shopping_item.dart';
import '../model/imat/product.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool hovering = false;

  @override
  Widget build(BuildContext context) {
    final iMat = context.watch<ImatDataHandler>();
    final cart = iMat.getShoppingCart();

    final isFav = iMat.isFavorite(widget.product);
    final items = cart.items
        .where((e) => e.product.productId == widget.product.productId)
        .toList();
    final amount = items.isEmpty ? 0 : items.first.amount.toInt();

    return MouseRegion(
      onEnter: (_) => setState(() => hovering = true),
      onExit: (_) => setState(() => hovering = false),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          border: Border.all(
            color: hovering ? AppTheme.green : AppTheme.border,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.favorite,
                    color: isFav ? Colors.red : Colors.grey,
                    size: 26,
                  ),
                  onPressed: () =>
                      iMat.toggleFavorite(widget.product),
                ),
                IconButton(
                  icon: const Icon(Icons.info_outline, size: 26),
                  onPressed: () => _openDetail(context),
                ),
              ],
            ),

            AspectRatio(
              aspectRatio: 1.25,
              child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(AppTheme.cardRadius),
                child: iMat.getImage(widget.product),
              ),
            ),

            const SizedBox(height: 12),

            Text(
              widget.product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              '${widget.product.price} ${widget.product.unit}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            amount == 0
                ? SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.green,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: () => iMat.shoppingCartAdd(
                        ShoppingItem(widget.product),
                      ),
                      child: const Text(
                        '+ Lägg till',
                        style: TextStyle(fontSize: 20),
                      ),
                    ),
                  )
                : SizedBox(
                    height: 56,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _qty(Icons.remove, Colors.red, () {
                          iMat.shoppingCartUpdate(
                            items.first,
                            delta: -1,
                          );
                        }),
                        const SizedBox(width: 20),
                        Text(
                          '$amount',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 20),
                        _qty(Icons.add, AppTheme.green, () {
                          iMat.shoppingCartAdd(
                            ShoppingItem(widget.product),
                          );
                        }),
                      ],
                    ),
                  ),
          ],
        ),
      ),
    );
  }

// INFO
  void _openDetail(BuildContext context) {
    final iMat = context.read<ImatDataHandler>();
    final detail = iMat.getDetail(widget.product);
    final cart = iMat.getShoppingCart();

    showDialog(
      context: context,
      builder: (_) {
        int amount = cart.items
                .where((e) =>
                    e.product.productId ==
                    widget.product.productId)
                .isEmpty
            ? 0
            : cart.items
                .firstWhere((e) =>
                    e.product.productId ==
                    widget.product.productId)
                .amount
                .toInt();

        return StatefulBuilder(
          builder: (context, setState) {
            return Center(
              child: Material(
                borderRadius:
                    BorderRadius.circular(AppTheme.cardRadius),
                child: Container(
                 
                  width: 780,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                     
                      SizedBox(
                        height: 320,
                        child: iMat.getImage(widget.product),
                      ),

                      const SizedBox(height: 20),

                      
                      Text(
                        widget.product.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),

                      const SizedBox(height: 14),

                    
                      Text(
                        detail?.description ??
                            'Ingen ytterligare information.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.black,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // VARUKORG LOGIK
                      amount == 0
                          ? SizedBox(
                              height: 56,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      AppTheme.green,
                                  foregroundColor:
                                      Colors.black,
                                ),
                                onPressed: () {
                                  iMat.shoppingCartAdd(
                                    ShoppingItem(
                                        widget.product),
                                  );
                                  setState(() => amount = 1);
                                },
                                child: const Text(
                                  'Lägg till i Varukorg',
                                  style:
                                      TextStyle(fontSize: 20),
                                ),
                              ),
                            )
                          : SizedBox(
                              height: 56,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  _qty(Icons.remove, Colors.red,
                                      () {
                                    iMat.shoppingCartUpdate(
                                      cart.items.firstWhere((e) =>
                                          e.product.productId ==
                                          widget.product
                                              .productId),
                                      delta: -1,
                                    );
                                    setState(() => amount--);
                                  }),
                                  const SizedBox(width: 20),
                                  Text(
                                    '$amount',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  _qty(Icons.add, AppTheme.green,
                                      () {
                                    iMat.shoppingCartAdd(
                                      ShoppingItem(
                                          widget.product),
                                    );
                                    setState(() => amount++);
                                  }),
                                ],
                              ),
                            ),

                      const SizedBox(height: 20),

                      //STÄNG
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          onPressed: () =>
                              Navigator.pop(context),
                          child: const Text(
                            'Stäng',
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _qty(
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return SizedBox(
      width: 56,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: EdgeInsets.zero,
        ),
        onPressed: onTap,
        child: Icon(icon, size: 30, color: Colors.white),
      ),
    );
  }
}