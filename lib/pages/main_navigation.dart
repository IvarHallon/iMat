import 'dart:async';
import 'dart:ui'; //blur
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/desktop_layout.dart';
import '../app_theme.dart';
import '../model/imat_data_handler.dart';

import 'handla_page.dart';
import 'shopping_list_page.dart';
import 'cart_page.dart';
import 'orders_page.dart';
import 'account_page.dart';
import 'checkout_page.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int index = 0;
  final ScrollController handlaScroll = ScrollController();

  bool _popupShown = false;

  final icons = const [
    Icons.store,
    Icons.shopping_cart,
    Icons.list,
    Icons.history,
    Icons.person,
  ];

  final labels = const [
    'Handla',
    'Varukorg',
    'Inköpslista',
    'Tidigare köp',
    'Konto',
  ];

  void goTo(int i) {
    setState(() => index = i);
  }

  @override
  Widget build(BuildContext context) {
    final iMat = context.watch<ImatDataHandler>();

    if (!_popupShown && iMat.orders.isNotEmpty) {
      _popupShown = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showLastOrderPopup(iMat);
      });
    }

    final cart = iMat.getShoppingCart();
    final int cartCount =
        cart.items.fold(0, (sum, item) => sum + item.amount.toInt());

    final pages = [
      HandlaPage(scrollController: handlaScroll),
      CartPage(onCheckout: () => goTo(5)),
      const ShoppingListPage(),
      const OrdersPage(),
      const AccountPage(),
      CheckoutPage(onBack: () => goTo(4)),
    ];

    return Scaffold(
      body: Column(
        children: [

          Container(
            height: 72,
            color: AppTheme.green,
            alignment: Alignment.center,
            child: const Text(
              'iMat',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),

          Row(
            children: List.generate(icons.length, (i) {
              final active = index == i;

              return Expanded(
                child: Material(
                  color: active ? AppTheme.green : Colors.white,
                  child: InkWell(
                    hoverColor: AppTheme.green.withOpacity(0.2),
                    onTap: () => goTo(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [

                              Icon(
                                icons[i],
                                size: 28,
                                color: active
                                    ? Colors.white
                                    : Colors.black,
                              ),

                              if (i == 1 && cartCount > 0)
                                Positioned(
                                  right: -10,
                                  top: -10,
                                  child: Container(
                                    width: 26,
                                    height: 26,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '$cartCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          const SizedBox(height: 6),

                          Text(
                            labels[i],
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color:
                                  active ? Colors.white : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),

          Expanded(
            child: Stack(
              children: [
                DesktopLayout(child: pages[index]),

                if (index == 0) ...[
                  Positioned(
                    left: 24,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _HoldButton(
                        icon: Icons.vertical_align_top,
                        onStep: () => handlaScroll.jumpTo(0),
                      ),
                    ),
                  ),

                  Positioned(
                    right: 24,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          _HoldButton(
                            icon: Icons.keyboard_arrow_up,
                            onStep: () {
                              final next = (handlaScroll.offset - 20)
                                  .clamp(0.0, handlaScroll.position.maxScrollExtent);
                              handlaScroll.jumpTo(next);
                            },
                          ),

                          const SizedBox(height: 24),

                          _HoldButton(
                            icon: Icons.keyboard_arrow_down,
                            onStep: () {
                              final next = (handlaScroll.offset + 20)
                                  .clamp(0.0, handlaScroll.position.maxScrollExtent);
                              handlaScroll.jumpTo(next);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // POPUP
  void _showLastOrderPopup(ImatDataHandler iMat) {
  final last = iMat.orders.last;

  final total = last.items.fold<double>(
    0,
    (sum, item) => sum + item.amount * item.product.price,
  );

  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: '',
    transitionDuration: const Duration(milliseconds: 300),

    pageBuilder: (_, __, ___) {
      return Stack(
        children: [

          // BLUR
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: Container(
              color: Colors.black.withOpacity(0.2),
            ),
          ),

          Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 820, 
                padding: const EdgeInsets.all(48), 
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(AppTheme.cardRadius),
                  border: Border.all(
                      color: AppTheme.border, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    const Text(
                      'Detta köpte du senast',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // PRODUKTLISTA
                    Container(
                      constraints: const BoxConstraints(maxHeight: 350),
                      child: ListView(
                        shrinkWrap: true,
                        children: last.items.map<Widget>((item) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 10), 
                            child: Row(
                              children: [

                                
                                SizedBox(
                                  width: 90,
                                  height: 90,
                                  child: iMat.getImage(item.product),
                                ),

                                const SizedBox(width: 18),

                                
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [

                                      Text(
                                        item.product.name,
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),

                                      const SizedBox(height: 6),

                                      Text(
                                        '${item.product.price.toStringAsFixed(2)} kr',
                                        style: const TextStyle(
                                          fontSize: 20,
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
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 25),

                    
                    Text(
                      'Totalt: ${total.toStringAsFixed(2)} kr',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 25),

                    
                    const Text(
                      'Vill du lägga till varorna i varukorgen igen?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold, 
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 30),

                    Row(
                      children: [

                        Expanded(
                          child: SizedBox(
                            height: 75,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.green,
                                foregroundColor: Colors.black,
                              ),
                              onPressed: () {
                                for (var item in last.items) {
                                  iMat.shoppingCartAdd(item);
                                }
                                Navigator.pop(context);
                              },
                              child: const Text(
                                'Ja',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 16),

                        Expanded(
                          child: SizedBox(
                            height: 75,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.black,
                              ),
                              onPressed: () =>
                                  Navigator.pop(context),
                              child: const Text(
                                'Nej',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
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
            ),
          ),
        ],
      );
    },

    transitionBuilder: (_, anim, __, child) {
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween(begin: 0.9, end: 1.0).animate(anim),
          child: child,
        ),
      );
    },
  );
}
}

// HOLD BUTTON 
class _HoldButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onStep;

  const _HoldButton({
    required this.icon,
    required this.onStep,
  });

  @override
  State<_HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<_HoldButton> {
  bool hovering = false;
  Timer? _timer;

  void _start() {
    widget.onStep();
    _timer ??= Timer.periodic(
      const Duration(milliseconds: 16),
      (_) => widget.onStep(),
    );
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => hovering = true),
      onExit: (_) => setState(() => hovering = false),
      child: GestureDetector(
        onTapDown: (_) => _start(),
        onTapUp: (_) => _stop(),
        onTapCancel: _stop,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            border: Border.all(
              color: hovering ? AppTheme.green : AppTheme.border,
              width: 2,
            ),
          ),
          child: Icon(widget.icon, size: 36, color: AppTheme.green),
        ),
      ),
    );
  }
}