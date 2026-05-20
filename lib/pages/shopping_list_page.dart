import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../model/imat_data_handler.dart';
import '../model/imat/product.dart';
import '../model/imat/shopping_item.dart';

class ShoppingListPage extends StatefulWidget {
  const ShoppingListPage({super.key});

  @override
  State<ShoppingListPage> createState() =>
      _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  final searchController = TextEditingController();
  final nameController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final Map<String, Map<Product, int>> lists = {
    'Min lista': {},
  };

  String selectedList = 'Min lista';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLists();
    });
  }

  @override
  Widget build(BuildContext context) {
    final iMat = context.watch<ImatDataHandler>();
    final query = searchController.text.toLowerCase();

    final products = query.isEmpty
        ? iMat.products
        : iMat.products
            .where((p) =>
                p.name.toLowerCase().contains(query))
            .toList();

    final currentList = lists[selectedList]!;

    return Column(
      children: [

        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ...lists.keys.map((name) {
                final active = name == selectedList;
                bool hovering = false;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: StatefulBuilder(
                    builder: (context, setStateHover) {
                      return MouseRegion(
                        onEnter: (_) => setStateHover(() => hovering = true),
                        onExit: (_) => setStateHover(() => hovering = false),
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => selectedList = name),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppTheme.green
                                  : Colors.white,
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
                              name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),

              const SizedBox(width: 10),

              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: _createList,
                  child: const Text(
                    'Ny lista',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (lists.length <= 1) return;

                    setState(() {
                      lists.remove(selectedList);
                      selectedList = lists.keys.first;
                    });

                    _saveLists();
                  },
                  child: const Text(
                    'Ta bort denna lista',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: nameController,
                  style: const TextStyle(
                      fontSize: 20, color: Colors.black),
                  decoration: const InputDecoration(
                    hintText: 'Namnge lista...',
                    hintStyle: TextStyle(
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              SizedBox(
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.green,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20),
                  ),
                  onPressed: () {
                    final newName =
                        nameController.text.trim();
                    if (newName.isEmpty) return;

                    setState(() {
                      lists[newName] =
                          lists[selectedList]!;
                      lists.remove(selectedList);
                      selectedList = newName;
                      nameController.clear();
                    });

                    _saveLists();
                  },
                  child: const Text(
                    'Spara',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(
                fontSize: 20, color: Colors.black),
            decoration: const InputDecoration(
              hintText: 'Sök efter vara...',
              hintStyle: TextStyle(
                color: Colors.black,
              ),
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),

        Expanded(
          child: Row(
            children: [

              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisExtent: 300,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: products.length,
                  itemBuilder: (_, i) {
                    final p = products[i];
                    final amount =
                        currentList[p] ?? 0;

                    return _Tile(
                      product: p,
                      amount: amount,
                      onAdd: () {
                        setState(() =>
                            currentList[p] =
                                amount + 1);
                        _saveLists();
                      },
                      onRemove: () {
                        setState(() {
                          final n = amount - 1;
                          if (n <= 0) {
                            currentList.remove(p);
                          } else {
                            currentList[p] = n;
                          }
                        });
                        _saveLists();
                      },
                    );
                  },
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  children: [
                    Text(
                      selectedList,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),

                    Expanded(
                      child: ListView(
                        children:
                            currentList.entries.map((e) {
                          return ListTile(
                            title: Text(
                              e.key.name,
                              style:
                                  const TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                                color:
                                    Colors.black,
                              ),
                            ),
                            subtitle: Text(
                              '${e.key.price.toStringAsFixed(2)} ${e.key.unit}',
                              style: const TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                                color:
                                    Colors.black,
                              ),
                            ),
                            trailing: Text(
                              '${e.value}',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight:
                                    FontWeight.bold,
                                color:
                                    Colors.black,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 8),

                    SizedBox(
                      height: 70,
                      width: double.infinity,
                      child: ElevatedButton(
                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor:
                              AppTheme.green,
                          foregroundColor:
                              Colors.black,
                        ),
                        onPressed: () {
                          for (var e
                              in currentList
                                  .entries) {
                            for (int i = 0;
                                i < e.value;
                                i++) {
                              iMat
                                  .shoppingCartAdd(
                                      ShoppingItem(
                                          e.key));
                            }
                          }
                        },
                        child: const Text(
                          'Lägg i varukorg',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _createList() {
    final name = 'Lista ${lists.length + 1}';
    setState(() {
      lists[name] = {};
      selectedList = name;
    });
    _saveLists();
  }

  void _saveLists() {
    final iMat = context.read<ImatDataHandler>();

    final data = lists.map((key, value) {
      return MapEntry(
        key,
        value.map((p, a) =>
            MapEntry(p.productId.toString(), a)),
      );
    });

    iMat.addExtra('shopping_lists', data);
  }

  void _loadLists() {
    final iMat = context.read<ImatDataHandler>();
    final extras = iMat.getExtras();

    if (!extras.containsKey('shopping_lists')) return;

    final decoded =
        Map<String, dynamic>.from(extras['shopping_lists']);

    lists.clear();

    for (var entry in decoded.entries) {
      final name = entry.key;
      final items = Map<String, dynamic>.from(entry.value);

      final map = <Product, int>{};

      for (var item in items.entries) {
        final id = int.parse(item.key);

        final product = iMat.products.firstWhere(
          (p) => p.productId == id,
          orElse: () => iMat.products.first,
        );

        map[product] = item.value;
      }

      lists[name] = map;
    }

    if (lists.isEmpty) {
      lists['Min lista'] = {};
    }

    selectedList = lists.keys.first;

    setState(() {});
  }
}

class _Tile extends StatefulWidget {
  final Product product;
  final int amount;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const _Tile({
    required this.product,
    required this.amount,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  bool hovering = false;

  @override
  Widget build(BuildContext context) {
    final iMat = context.read<ImatDataHandler>();

    return MouseRegion(
      onEnter: (_) => setState(() => hovering = true),
      onExit: (_) => setState(() => hovering = false),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
              color:
                  hovering ? AppTheme.green : AppTheme.border,
              width: 2),
          borderRadius:
              BorderRadius.circular(
                  AppTheme.cardRadius),
        ),
        child: Column(
          children: [
            Expanded(child: iMat.getImage(widget.product)),

            Text(
              widget.product.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),

            Text(
              '${widget.product.price.toStringAsFixed(2)} ${widget.product.unit}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 8),

            widget.amount == 0
                ? SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            AppTheme.green,
                        foregroundColor:
                            Colors.black,
                      ),
                      onPressed: widget.onAdd,
                      child: const Text(
                        'Lägg till',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      _btn(Icons.remove, Colors.red,
                          widget.onRemove),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.amount}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight:
                              FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _btn(Icons.add, AppTheme.green,
                          widget.onAdd),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Widget _btn(
      IconData icon, Color color, VoidCallback onTap) {
    return SizedBox(
      width: 40,
      height: 40,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: EdgeInsets.zero,
        ),
        onPressed: onTap,
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}