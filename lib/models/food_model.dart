class Food {
  
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final String imageUrl;
  final double price;
  final double? oldPrice;
  final double rating;
  final int stockQty;
  final List<String> ingredients;
  final List<String> extraToppings;

  Food({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
    this.oldPrice,
    required this.rating,
    this.stockQty = 0,
    required this.ingredients,
    required this.extraToppings,
  });
}
