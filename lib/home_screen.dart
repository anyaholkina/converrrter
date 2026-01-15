import 'package:flutter/material.dart';
import 'conversion_screen.dart';

class HomeScreen extends StatelessWidget {
  final List<ConversionCategory> categories = [
    ConversionCategory(
      name: 'Длина',
      icon: Icons.straighten,
      units: [
        Unit('Метры', 'м', 1.0),
        Unit('Сантиметры', 'см', 100.0),
        Unit('Километры', 'км', 0.001),
        Unit('Футы', 'фт', 3.28084),
        Unit('Дюймы', 'дюйм', 39.3701),
      ],
    ),
    ConversionCategory(
      name: 'Вес',
      icon: Icons.scale,
      units: [
        Unit('Килограммы', 'кг', 1.0),
        Unit('Граммы', 'г', 1000.0),
        Unit('Фунты', 'фунт', 2.20462),
        Unit('Унции', 'унция', 35.274),
        Unit('Тонны', 'т', 0.001),
      ],
    ),
    ConversionCategory(
      name: 'Температура',
      icon: Icons.thermostat,
      units: [
        Unit('Цельсий', '°C', 1.0),
        Unit('Фаренгейт', '°F', 33.8),
        Unit('Кельвин', 'K', 274.15),
      ],
      isTemperature: true,
    ),
    ConversionCategory(
      name: 'Площадь',
      icon: Icons.square_foot,
      units: [
        Unit('Кв. метры', 'м²', 1.0),
        Unit('Кв. сантиметры', 'см²', 10000.0),
        Unit('Кв. километры', 'км²', 0.000001),
        Unit('Гектары', 'га', 0.0001),
        Unit('Акры', 'акр', 0.000247105),
      ],
    ),
    ConversionCategory(
      name: 'Объём',
      icon: Icons.water_drop,
      units: [
        Unit('Литр', 'л', 1.0),
        Unit('Милилитр', 'мл', 1000.0),
        Unit('Галлон', 'гал', 0.264172),
        Unit('Куб. метр', 'м³', 0.001),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Конвертер единиц'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF3E5F5),
              Color(0xFFE1BEE7),
            ],
          ),
        ),
        child: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return Card(
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.white,
            child: ListTile(
                leading: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Color(0xFFE1BEE7).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(category.icon, color: Color(0xFF9C27B0)),
                ),
              title: Text(
                category.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6A1B9A),
                  ),
              ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Color(0xFF9C27B0),
                ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ConversionScreen(category: category),
                  ),
                );
              },
            ),
          );
        },
        ),
      ),
    );
  }
}

class ConversionCategory {
  final String name;
  final IconData icon;
  final List<Unit> units;
  final bool isTemperature;

  ConversionCategory({
    required this.name,
    required this.icon,
    required this.units,
    this.isTemperature = false,
  });
}

class Unit {
  final String name;
  final String symbol;
  final double factor;

  Unit(this.name, this.symbol, this.factor);
}