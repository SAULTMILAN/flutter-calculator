import 'package:flutter/material.dart';

void main() {
  runApp(const TouristApp());
}

class TouristApp extends StatelessWidget {
  const TouristApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // removes debug tag
      title: 'Tourist App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      home: const TouristHomePage(),
    );
  }
}

class TouristHomePage extends StatelessWidget {
  const TouristHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eiffel Tower, Paris'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 🖼️ Image of the place
          Image.network(
            'https://upload.wikimedia.org/wikipedia/commons/a/a8/Tour_Eiffel_Wikimedia_Commons.jpg',
            height: 250,
            width: double.infinity,
            fit: BoxFit.cover,
          ),

          const SizedBox(height: 20),

          // ⭐ Star rating row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.star, color: Colors.orange),
              Icon(Icons.star, color: Colors.orange),
              Icon(Icons.star, color: Colors.orange),
              Icon(Icons.star_half, color: Colors.orange),
              Icon(Icons.star_border, color: Colors.orange),
            ],
          ),

          const SizedBox(height: 20),

          // 📞 Call, Route, Share buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: const [
              IconWithText(icon: Icons.call, label: 'Call'),
              IconWithText(icon: Icons.near_me, label: 'Route'),
              IconWithText(icon: Icons.share, label: 'Share'),
            ],
          ),

          const SizedBox(height: 30),

          // 📝 Description text
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'The Eiffel Tower is one of the most famous landmarks in the world, '
              'located in Paris, France. It stands 330 meters tall and attracts '
              'millions of visitors every year who come to enjoy its stunning views '
              'and romantic atmosphere.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

// 🔹 Reusable widget for icon + label
class IconWithText extends StatelessWidget {
  final IconData icon;
  final String label;

  const IconWithText({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.blueAccent),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.blueAccent)),
      ],
    );
  }
}
