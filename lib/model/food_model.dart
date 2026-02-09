class FoodItem {
  final String name;
  final String imagePath;
  final bool isHealthy;

  FoodItem({
    required this.name,
    required this.imagePath,
    required this.isHealthy,
  });
}

List<FoodItem> allfood = [
  FoodItem(
    name: 'APPLE',
    imagePath: 'assets/images/food/apple.png',
    isHealthy: true,
  ),
  FoodItem(
    name: 'ICE CREAM',
    imagePath: 'assets/images/food/icecream.png',
    isHealthy: false,
  ),
  FoodItem(
    name: 'CHOCOLATE',
    imagePath: 'assets/images/food/chocolate.png',
    isHealthy: false,
  ),
  FoodItem(
    name: 'BANANA',
    imagePath: 'assets/images/food/banana.png',
    isHealthy: true,
  ),
  FoodItem(
    name: 'WATERMELON',
    imagePath: 'assets/images/food/watermelon.png',
    isHealthy: true,
  ),
  FoodItem(
    name: 'BURGER',
    imagePath: 'assets/images/food/burger.png',
    isHealthy: false,
  ),
  FoodItem(
    name: 'CHOWMIN',
    imagePath: 'assets/images/food/chowmin.png',
    isHealthy: false,
  ),
  FoodItem(
    name: 'MOMO',
    imagePath: 'assets/images/food/momo.png',
    isHealthy: false,
  ),
];
List<FoodItem> getfoods() {
  return allfood;
}

List<String> getFoodNames() {
  // Create a shuffled, modifiable copy of the Animal objects
  final shuffledFoods = List<FoodItem>.from(allfood)..shuffle();

  // 2. Take the first 8 random animals.
  final selectedFoods = shuffledFoods.take(8).toList();

  // 3. Transform the List<Animal> into a List<String>
  //    containing only the 'contentPath' property.
  final List<String> foodNames = selectedFoods
      .map((food) => food.name) // Select the specific property
      .toList();

  return foodNames;
}
