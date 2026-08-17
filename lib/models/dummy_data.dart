import 'restaurant_model.dart';
import 'food_model.dart';
import 'category_model.dart';

class DummyData {
  static final List<FoodCategory> categories = [
    FoodCategory(id: '1', name: 'Burger', iconUrl: 'https://cdn-icons-png.flaticon.com/512/3075/3075977.png'),
    FoodCategory(id: '2', name: 'Pizza', iconUrl: 'https://cdn-icons-png.flaticon.com/512/3595/3595458.png'),
    FoodCategory(id: '3', name: 'Sushi', iconUrl: 'https://cdn-icons-png.flaticon.com/512/2254/2254515.png'),
    FoodCategory(id: '4', name: 'Dessert', iconUrl: 'https://cdn-icons-png.flaticon.com/512/3081/3081885.png'),
    FoodCategory(id: '5', name: 'Drinks', iconUrl: 'https://cdn-icons-png.flaticon.com/512/3081/3081162.png'),
  ];

  static final List<Restaurant> restaurants = [
    Restaurant(
      id: '1',
      name: 'Burger King',
      imageUrl: 'https://images.unsplash.com/photo-1571091718767-18b5b1457add?w=500&q=80',
      rating: 4.5,
      deliveryTime: '15-25 min',
      distance: 1.2,
      deliveryFee: 1.99,
      categories: ['Burger', 'Fast Food'],
    ),
    Restaurant(
      id: '2',
      name: 'Pizza Hut',
      imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=500&q=80',
      rating: 4.2,
      deliveryTime: '30-40 min',
      distance: 3.5,
      deliveryFee: 2.99,
      categories: ['Pizza', 'Italian'],
    ),
    Restaurant(
      id: '3',
      name: 'Sushi master',
      imageUrl: 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=500&q=80',
      rating: 4.8,
      deliveryTime: '20-30 min',
      distance: 2.0,
      deliveryFee: 0.0,
      categories: ['Sushi', 'Japanese'],
    ),
  ];

  static final List<Food> foods = [
    Food(
      id: '1',
      restaurantId: '1',
      name: 'Whopper',
      description: 'Our Whopper Sandwich is a ¼ lb of savory flame-grilled beef topped with juicy tomatoes, fresh lettuce, creamy mayonnaise, ketchup, crunchy pickles, and sliced white onions on a soft sesame seed bun.',
      imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=500&q=80',
      price: 5.99,
      oldPrice: 7.99,
      rating: 4.6,
      stockQty: 10,
      ingredients: ['Beef', 'Tomato', 'Lettuce', 'Onion', 'Pickles'],
      extraToppings: ['Cheese', 'Bacon', 'Extra Patty'],
    ),
    Food(
      id: '2',
      restaurantId: '2',
      name: 'Pepperoni Pizza',
      description: 'Classic pepperoni pizza with extra cheese.',
      imageUrl: 'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=500&q=80',
      price: 12.99,
      rating: 4.4,
      stockQty: 10,
      ingredients: ['Dough', 'Tomato Sauce', 'Cheese', 'Pepperoni'],
      extraToppings: ['Extra Cheese', 'Mushrooms', 'Olives'],
    ),
    Food(
      id: '3',
      restaurantId: '3',
      name: 'Salmon Roll',
      description: 'Fresh salmon with avocado and cucumber.',
      imageUrl: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=500&q=80',
      price: 8.99,
      oldPrice: 10.99,
      rating: 4.9,
      stockQty: 10,
      ingredients: ['Rice', 'Salmon', 'Seaweed', 'Avocado'],
      extraToppings: ['Spicy Mayo', 'Eel Sauce'],
    ),
  ];
}
