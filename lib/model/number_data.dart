// lib/number_data.dart
import 'package:flutter/material.dart';

class Number {
  final int value;
  final String name;
  final IconData visualIcon;
  final Color color;

  const Number({
    required this.value,
    required this.name,
    required this.visualIcon,
    required this.color,
  });
}

// Full list of numbers 1 to 10
const List<Number> allNumbers = [
  Number(value: 1, name: 'Star', visualIcon: Icons.star, color: Colors.red),
  Number(value: 2, name: 'Apple', visualIcon: Icons.apple, color: Colors.blue),
  Number(
    value: 3,
    name: 'Grasse',
    visualIcon: Icons.grass,
    color: Colors.green,
  ),
  Number(
    value: 4,
    name: 'Circle',
    visualIcon: Icons.circle,
    color: Colors.orange,
  ),
  Number(
    value: 5,
    name: 'WheelChair',
    visualIcon: Icons.wheelchair_pickup,
    color: Colors.purple,
  ),
  Number(value: 6, name: 'Cloud', visualIcon: Icons.cloud, color: Colors.teal),
  Number(
    value: 7,
    name: 'Mobile',
    visualIcon: Icons.mobile_friendly,
    color: Colors.brown,
  ),
  Number(
    value: 8,
    name: 'Flower',
    visualIcon: Icons.ac_unit,
    color: Colors.indigo,
  ),
  Number(
    value: 9,
    name: 'Moon',
    visualIcon: Icons.brightness_3,
    color: Colors.pink,
  ),
  Number(
    value: 10,
    name: 'Blocks',
    visualIcon: Icons.extension,
    color: Colors.cyan,
  ),
];

List<Number> numberData() {
  return allNumbers;
}
