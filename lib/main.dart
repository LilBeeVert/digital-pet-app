// Name: Brendon Huang

import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 100;

  Timer? hungerTimer;
  Timer? winTimer;
  int happyDuration = 0;

  TextEditingController nameController = TextEditingController();

  String selectedActivity = "Run";
  List<String> activities = ["Run", "Sleep"];

  @override
  void initState() {
    super.initState();
    _startHungerTimer();
  }

  @override
  void dispose() {
    hungerTimer?.cancel();
    winTimer?.cancel();
    super.dispose();
  }

  void _startHungerTimer() {
    hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      setState(() {
        hungerLevel += 5;
        if (hungerLevel > 100) hungerLevel = 100;
        _checkGameStatus();
      });
    });
  }

  void _playWithPet() {
    setState(() {
      happinessLevel += 10;
      hungerLevel += 5;
      energyLevel -= 10;
      _checkGameStatus();
    });
  }

  void _feedPet() {
    setState(() {
      hungerLevel -= 15;
      if (hungerLevel < 0) hungerLevel = 0;
      happinessLevel += 5;
      _checkGameStatus();
    });
  }

  void _performActivity() {
    setState(() {
      if (selectedActivity == "Run") {
        happinessLevel += 10;
        energyLevel -= 20;
        hungerLevel += 10;
      } else if (selectedActivity == "Sleep") {
        energyLevel += 30;
        hungerLevel += 10;
      }

      if (energyLevel > 100) energyLevel = 100;
      if (energyLevel < 0) energyLevel = 0;

      _checkGameStatus();
    });
  }

  Color _moodColor() {
    if (happinessLevel > 70) {
      return Colors.green;
    } else if (happinessLevel >= 30) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  String _moodText() {
    if (happinessLevel > 70) {
      return "Happy 😊";
    } else if (happinessLevel >= 30) {
      return "Neutral 😐";
    } else {
      return "Unhappy 😢";
    }
  }

  void _checkGameStatus() {
    if (happinessLevel > 80) {
      if (winTimer == null) {
        winTimer = Timer.periodic(Duration(seconds: 1), (timer) {
          happyDuration++;
          if (happyDuration >= 180) {
            timer.cancel();
            _showDialog("You Win!");
          }
        });
      }
    } else {
      winTimer?.cancel();
      winTimer = null;
      happyDuration = 0;
    }

    if (hungerLevel >= 100 && happinessLevel <= 10) {
      _showDialog("Game Over 💀");
    }
  }

  void _showDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("OK"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Digital Pet")),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              SizedBox(height: 20),

              // Name Customization
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "Enter Pet Name",
                  border: OutlineInputBorder(),
                ),
              ),

              ElevatedButton(
                onPressed: () {
                  setState(() {
                    petName = nameController.text;
                  });
                },
                child: Text("Set Name"),
              ),

              SizedBox(height: 20),

              Text("Name: $petName", style: TextStyle(fontSize: 20)),
              Text("Mood: ${_moodText()}", style: TextStyle(fontSize: 20)),

              SizedBox(height: 20),

              // Pet Image with Color Filter
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  _moodColor(),
                  BlendMode.modulate,
                ),
                child: Image.asset(
                  'assets/pet_image.png',
                  height: 200,
                ),
              ),

              SizedBox(height: 20),

              Text("Happiness: $happinessLevel"),
              Text("Hunger: $hungerLevel"),
              Text("Energy: $energyLevel"),

              SizedBox(height: 10),

              // Energy Bar
              LinearProgressIndicator(
                value: energyLevel / 100,
                minHeight: 10,
              ),

              SizedBox(height: 20),

              ElevatedButton(
                onPressed: _playWithPet,
                child: Text("Play"),
              ),

              ElevatedButton(
                onPressed: _feedPet,
                child: Text("Feed"),
              ),

              SizedBox(height: 20),

              // Activity Dropdown
              DropdownButton<String>(
                value: selectedActivity,
                items: activities
                    .map((activity) => DropdownMenuItem(
                          value: activity,
                          child: Text(activity),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedActivity = value!;
                  });
                },
              ),

              ElevatedButton(
                onPressed: _performActivity,
                child: Text("Do Activity"),
              ),

              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
