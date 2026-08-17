import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/api_service.dart';
import '../../models/restaurant_model.dart';
import '../../widgets/cards/restaurant_card.dart';
import 'restaurant_detail_screen.dart';

class AllRestaurantsScreen extends StatelessWidget {
  const AllRestaurantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Popular Restaurants'),
      ),
      body: FutureBuilder<List<Restaurant>>(
        future: ApiService.getRestaurants(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final restaurants = snapshot.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.spacingXl),
            itemCount: restaurants.length,
            itemBuilder: (context, index) {
              return RestaurantCard(
                restaurant: restaurants[index],
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RestaurantDetailScreen(restaurant: restaurants[index]),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
