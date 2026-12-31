import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/models.dart';
import 'theme.dart';

/// A drawing of a product, which the API makes from its name and category, so new products get one
/// too.
class ProductPicture extends StatelessWidget {
  ProductPicture(StockItem item, {super.key, required this.size})
    : name = item.name,
      category = item.category;

  /// For a product that is still being written down.
  const ProductPicture.of(this.name, this.category, {super.key, required this.size});

  final String name;
  final String category;
  final double size;

  /// The same in light and dark, so that white and black packs both stand out.
  static const _backdrop = Color(0xFFE6E2D6);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(size > 100 ? 24 : 12),
      child: ColoredBox(
        color: _backdrop,
        child: SvgPicture.network(
          context.api.pictureUrl(name, category),
          httpClient: context.api.client,
          width: size,
          height: size,
          placeholderBuilder: (_) => SizedBox.square(dimension: size),
          errorBuilder: (_, _, _) => SizedBox.square(
            dimension: size,
            child: Icon(LucideIcons.package, size: size * 0.4, color: ink),
          ),
        ),
      ),
    ),
  );
}

/// The categories that have drawings of their own.
const productCategories = [
  'Fruit and vegetables',
  'Dairy',
  'Eggs and bread',
  'Rice and grains',
  'Atta and flour',
  'Dal and pulses',
  'Oil and ghee',
  'Salt and masala',
  'Sugar and jaggery',
  'Tea and coffee',
  'Health drinks',
  'Biscuits',
  'Chips and namkeen',
  'Noodles and breakfast',
  'Spreads and sauces',
  'Chocolate and sweets',
  'Cold drinks',
  'Water and soda',
  'Personal care',
  'Home care',
  'Stationery',
];
