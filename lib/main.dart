import 'package:flutter/material.dart';

void main() {
  runApp(const HarouAI());
}

class HarouAI extends StatelessWidget {
  const HarouAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HAROU AI',
      theme: ThemeData.dark(),
      home: Scaffold(
        backgroundColor: const Color(0xFF10101A),
        appBar: AppBar(
          title: const Text('HAROU AI'),
          centerTitle: true,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.smart_toy, size: 100),
              SizedBox(height: 20),
              Text(
                'Bonjour ! Je suis HAROU AI.',
                style: TextStyle(fontSize: 22),
              ),
              SizedBox(height: 10),
              Text('Créateur et propriétaire : HAROU CEE'),
            ],
          ),
        ),
      ),
    );
  }
}
