import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/models.dart';
import '../components/components.dart';

class VinylShopPage extends StatelessWidget {
  final CartManager cartManager;

  const VinylShopPage({super.key, required this.cartManager});

  void _showItemDetails(BuildContext context, VinylRecord vinyl) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: ItemDetails(
          item: Item(
            name: vinyl.title,
            description: vinyl.description,
            price: vinyl.price,
            imageUrl: vinyl.imageUrl,
          ),
          cartManager: cartManager,
          quantityUpdated: () {
            // Trigger UI update if necessary
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vinyls = VinylRecord.samples;

    return Scaffold(
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.7,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: vinyls.length,
        itemBuilder: (context, index) {
          final vinyl = vinyls[index];
          return GestureDetector(
            onTap: () => _showItemDetails(context, vinyl),
            child: Card(
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Image.asset(
                      vinyl.imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vinyl.title,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          vinyl.artist,
                          style: TextStyle(color: Colors.grey[600], fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${vinyl.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          GoRouter.of(context).push('/checkout');
        },
        label: const Text('Go to Cart'),
        icon: const Icon(Icons.shopping_basket),
      ),
    );
  }
}
