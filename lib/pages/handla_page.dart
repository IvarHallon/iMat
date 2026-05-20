import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/imat_data_handler.dart';
import '../model/imat/product.dart';
import '../widgets/product_card.dart';
import '../widgets/category_row.dart';
import '../app_theme.dart';

class HandlaPage extends StatefulWidget {
  final ScrollController scrollController;

  const HandlaPage({
    super.key,
    required this.scrollController,
  });

  @override
  State<HandlaPage> createState() => _HandlaPageState();
}

class _HandlaPageState extends State<HandlaPage> {
  final searchController = TextEditingController();
  final categoryScroll = ScrollController();

  int selectedCategory = 0;
  bool hoverSearch = false;
  int visibleCount = 20;

  final categories = const [
    'Alla',
    'Favoriter',
    'Mejeri',
    'Bröd',
    'Frukt & Grönt',
    'Kött & Fisk',
    'Pasta, Ris & Potatis',
    'Drycker',
    'Skafferi',
    'Sötsaker',
  ];

  @override
  Widget build(BuildContext context) {
    final iMat = context.watch<ImatDataHandler>();
    final query = searchController.text.toLowerCase();

    List<Product> baseProducts =
        selectedCategory == 1 ? iMat.favorites : iMat.products;

    List<Product> products;

    if (query.isNotEmpty) {
      products = iMat.products
          .where((p) => p.name.toLowerCase().contains(query))
          .toList();
    } else {
      products = baseProducts.where((p) {
        switch (selectedCategory) {
          case 2:
            return p.category == ProductCategory.DAIRIES;
          case 3:
            return p.category == ProductCategory.BREAD;
          case 4:
            return [
              ProductCategory.FRUIT,
              ProductCategory.BERRY,
              ProductCategory.ROOT_VEGETABLE,
              ProductCategory.VEGETABLE_FRUIT,
              ProductCategory.CITRUS_FRUIT,
            ].contains(p.category);
          case 5:
            return [
              ProductCategory.MEAT,
              ProductCategory.FISH,
            ].contains(p.category);
          case 6:
            return [
              ProductCategory.PASTA,
              ProductCategory.POTATO_RICE,
            ].contains(p.category);
          case 7:
            return [
              ProductCategory.HOT_DRINKS,
              ProductCategory.COLD_DRINKS,
            ].contains(p.category);
          case 8:
            return [
              ProductCategory.FLOUR_SUGAR_SALT,
              ProductCategory.NUTS_AND_SEEDS,
              ProductCategory.POD,
              ProductCategory.HERB,
            ].contains(p.category);
          case 9:
            return p.category == ProductCategory.SWEET;
          default:
            return true;
        }
      }).toList();
    }

    final visibleProducts = products.take(visibleCount).toList();

    return Column(
      children: [

        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [

              MouseRegion(
                onEnter: (_) => setState(() => hoverSearch = true),
                onExit: (_) => setState(() => hoverSearch = false),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(AppTheme.cardRadius),
                    border: Border.all(
                      color:
                          hoverSearch ? AppTheme.green : AppTheme.border,
                      width: 2,
                    ),
                  ),
                  child: TextField(
                    controller: searchController,
                    onChanged: (_) => setState(() {
                      visibleCount = 20;
                    }),
                    style: const TextStyle(fontSize: 20),
                    decoration: const InputDecoration(
                      hintText: 'Sök efter vara...',
                      prefixIcon: Icon(Icons.search, size: 28),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 18,
                        horizontal: 10,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              CategoryRow(
                categories: categories,
                selected: selectedCategory,
                controller: categoryScroll,
                onSelect: (i) => setState(() {
                  selectedCategory = i;
                  visibleCount = 20;
                }),
              ),
            ],
          ),
        ),

        Expanded(
          child: CustomScrollView(
            controller: widget.scrollController,
            slivers: [

              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      return ProductCard(
                          product: visibleProducts[i]);
                    },
                    childCount: visibleProducts.length,
                  ),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 440,
                  ),
                ),
              ),

              if (visibleCount < products.length)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    child: _loadMoreButton(products.length),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _loadMoreButton(int total) {
    bool hovering = false;

    return StatefulBuilder(
      builder: (context, setStateHover) {
        return Center(
          child: MouseRegion(
            onEnter: (_) => setStateHover(() => hovering = true),
            onExit: (_) => setStateHover(() => hovering = false),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  visibleCount += 20;
                });
              },
              child: Container(
                height: 70,
                width: 320,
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
                child: Text(
                  'Visa fler (${visibleCount} / $total)',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
