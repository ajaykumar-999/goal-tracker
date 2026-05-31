import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GoalTrackerApp());
}

class GoalTrackerApp extends StatelessWidget {
  const GoalTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Goal Tracker',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),
      home: const GoalTrackerScreen(),
    );
  }
}

class GoalTrackerScreen extends StatefulWidget {
  const GoalTrackerScreen({super.key});

  @override
  State<GoalTrackerScreen> createState() => _GoalTrackerScreenState();
}

class _GoalTrackerScreenState extends State<GoalTrackerScreen> {
  final TextEditingController goalController = TextEditingController();

  static const String goalKey = "goal";
  static const String statusKey = "status";

  String goal = "";
  bool completed = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadGoal();
  }

  Future<void> loadGoal() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      goal = prefs.getString(goalKey) ?? "";
      completed = prefs.getBool(statusKey) ?? false;
      goalController.text = goal;
      loading = false;
    });
  }

  Future<void> saveGoal() async {
    if (goalController.text.trim().isEmpty) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      goalKey,
      goalController.text.trim(),
    );

    await prefs.setBool(statusKey, false);

    setState(() {
      goal = goalController.text.trim();
      completed = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Goal Saved"),
      ),
    );
  }

  Future<void> completeGoal() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(statusKey, true);

    setState(() {
      completed = true;
    });
  }

  Future<void> clearGoal() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(goalKey);
    await prefs.remove(statusKey);

    setState(() {
      goal = "";
      completed = false;
      goalController.clear();
    });
  }

  @override
  void dispose() {
    goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Goal Tracker"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: goalController,
              decoration: const InputDecoration(
                labelText: "Enter Today's Goal",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: saveGoal,
                icon: const Icon(Icons.save),
                label: const Text("Save Goal"),
              ),
            ),

            const SizedBox(height: 30),

            if (goal.isNotEmpty)
              Card(
                elevation: 5,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        "Today's Goal",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        goal,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Text(
                        completed
                            ? "Completed ✅"
                            : "Pending ⏳",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: completed
                              ? Colors.green
                              : Colors.orange,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed:
                                  completed ? null : completeGoal,
                              child: const Text(
                                "Complete",
                              ),
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: OutlinedButton(
                              onPressed: clearGoal,
                              child: const Text(
                                "Clear",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}