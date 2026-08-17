import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/api_service.dart';
import '../../models/food_model.dart';
import '../../widgets/cards/food_card.dart';
import 'food_detail_screen.dart';

class AllFoodsScreen extends StatelessWidget {
  const AllFoodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommended Foods'),
      ),
      body: FutureBuilder<List<Food>>(
        future: ApiService.getFoods(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final foods = snapshot.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.spacingXl),
            itemCount: foods.length,
            itemBuilder: (context, index) {
              return FoodCard(
                food: foods[index],
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FoodDetailScreen(food: foods[index]),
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
