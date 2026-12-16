import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// STORE ALL SAVED TRIPS
List<Map<String, dynamic>> savedTrips = [];

// DATE VALIDATION FUNCTION
DateTime? parseDate(String date) {
  try {
    final parts = date.split('/');

    if (parts.length != 3) {
      return null;
    }

    final day = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final year = int.parse(parts[2]);

    final parsedDate = DateTime(year, month, day);

    // Check that the date actually exists
    if (parsedDate.day != day ||
        parsedDate.month != month ||
        parsedDate.year != year) {
      return null;
    }

    return parsedDate;
  } catch (e) {
    return null;
  }
}

// SAVE TRIPS AND ACTIVITIES
Future<void> saveTrips() async {
  final prefs = await SharedPreferences.getInstance();

  final tripsToSave = savedTrips.map((trip) {
    final activities = trip['activities'] as List<Activity>;

    return {
      'tripName': trip['tripName'],
      'destination': trip['destination'],
      'startDate': trip['startDate'],
      'endDate': trip['endDate'],
      'activities': activities.map((activity) {
        return activity.toMap();
      }).toList(),
    };
  }).toList();

  await prefs.setString('savedTrips', jsonEncode(tripsToSave));
}

// LOAD TRIPS WHEN APP STARTS
Future<void> loadTrips() async {
  final prefs = await SharedPreferences.getInstance();

  final savedData = prefs.getString('savedTrips');

  if (savedData == null) {
    return;
  }

  final List<dynamic> decodedData = jsonDecode(savedData);

  savedTrips = decodedData.map((trip) {
    final Map<String, dynamic> tripMap = Map<String, dynamic>.from(trip);

    final List<dynamic> activityData = tripMap['activities'] ?? [];

    return {
      'tripName': tripMap['tripName'],
      'destination': tripMap['destination'],
      'startDate': tripMap['startDate'],
      'endDate': tripMap['endDate'],
      'activities': activityData.map((activity) {
        return Activity.fromMap(Map<String, dynamic>.from(activity));
      }).toList(),
    };
  }).toList();
}

// ACTIVITY CLASS
class Activity {
  String name;
  bool isCompleted;
  DateTime? activityDate;

  Activity({required this.name, this.isCompleted = false, this.activityDate});

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'isCompleted': isCompleted,
      'activityDate': activityDate?.toIso8601String(),
    };
  }

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      name: map['name'],
      isCompleted: map['isCompleted'] ?? false,
      activityDate: map['activityDate'] != null
          ? DateTime.parse(map['activityDate'])
          : null,
    );
  }
}

// MAIN FUNCTION
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await loadTrips();

  runApp(const TravelMateApp());
}

// MAIN APP
class TravelMateApp extends StatelessWidget {
  const TravelMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TravelMate',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F1E7),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFA8BDA7),
          primary: const Color(0xFF718C73),
          secondary: const Color(0xFFDCE8DC),
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF6F1E7),
          foregroundColor: Color(0xFF34483B),
          elevation: 0,
          centerTitle: true,
        ),
      ),

      home: const HomeScreen(),
    );
  }
}

// HOME SCREEN

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TravelMate',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),

      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 30),

              // Travel icon
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE8DC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.flight_takeoff,
                  size: 55,
                  color: Color(0xFF718C73),
                ),
              ),

              const SizedBox(height: 25),

              // Welcome heading
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 25),
                child: Text(
                  'Your Next Adventure Starts Here!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF34483B),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Plan your trips, organise activities and explore more.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Color(0xFF718C73)),
              ),

              const SizedBox(height: 40),

              // Create Trip button
              SizedBox(
                width: 280,
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddTripScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_location_alt),
                  label: const Text('Create Trip'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF718C73),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // My Trips button
              SizedBox(
                width: 280,
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyTripScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.luggage),
                  label: const Text('My Trips'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDCE8DC),
                    foregroundColor: const Color(0xFF34483B),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Settings button
              SizedBox(
                width: 280,
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.settings_outlined),
                  label: const Text('Settings'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF718C73),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: Color(0xFFDCE8DC)),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 35),

              const Text(
                'Make memories. Explore places. Enjoy every journey.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF718C73),
                  fontStyle: FontStyle.italic,
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

// ADD TRIP SCREEN

class AddTripScreen extends StatefulWidget {
  const AddTripScreen({super.key});

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  final TextEditingController tripNameController = TextEditingController();

  final TextEditingController destinationController = TextEditingController();

  final TextEditingController startDateController = TextEditingController();

  final TextEditingController endDateController = TextEditingController();

  @override
  void dispose() {
    tripNameController.dispose();
    destinationController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    super.dispose();
  }

  // Reusable input decoration
  InputDecoration tripInputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF718C73)),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.all(18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFDCE8DC)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFDCE8DC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF718C73), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Create Trip',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // INTRODUCTION
            Center(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE8DC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.flight_takeoff,
                  size: 45,
                  color: Color(0xFF718C73),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Center(
              child: Text(
                'Plan Your Adventure',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF34483B),
                ),
              ),
            ),

            const SizedBox(height: 8),

            const Center(
              child: Text(
                'Enter your trip details below.',
                style: TextStyle(fontSize: 15, color: Color(0xFF718C73)),
              ),
            ),

            const SizedBox(height: 35),

            // TRIP NAME
            const Text(
              'Trip Information',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF34483B),
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: tripNameController,
              decoration: tripInputDecoration(
                label: 'Trip name',
                icon: Icons.card_travel,
                hint: 'e.g. Summer Holiday',
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: destinationController,
              decoration: tripInputDecoration(
                label: 'Destination',
                icon: Icons.location_on_outlined,
                hint: 'e.g. London',
              ),
            ),

            const SizedBox(height: 30),

            // TRIP DATES
            const Text(
              'Travel Dates',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF34483B),
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: startDateController,
              decoration: tripInputDecoration(
                label: 'Start date',
                icon: Icons.calendar_today,
                hint: 'DD/MM/YYYY',
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: endDateController,
              decoration: tripInputDecoration(
                label: 'End date',
                icon: Icons.event,
                hint: 'DD/MM/YYYY',
              ),
            ),

            const SizedBox(height: 35),

            // SAVE TRIP BUTTON
            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton.icon(
                onPressed: () async {
                  String tripName = tripNameController.text.trim();

                  String destination = destinationController.text.trim();

                  String startDate = startDateController.text.trim();

                  String endDate = endDateController.text.trim();

                  // CHECK EMPTY FIELDS
                  if (tripName.isEmpty ||
                      destination.isEmpty ||
                      startDate.isEmpty ||
                      endDate.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please fill in all fields.'),
                      ),
                    );
                    return;
                  }

                  // CHECK DATE VALIDITY
                  final parsedStartDate = parseDate(startDate);
                  final parsedEndDate = parseDate(endDate);

                  if (parsedStartDate == null || parsedEndDate == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Please enter valid dates in DD/MM/YYYY format.',
                        ),
                      ),
                    );
                    return;
                  }

                  // CHECK DATE ORDER
                  if (parsedEndDate.isBefore(parsedStartDate)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('End date cannot be before start date.'),
                      ),
                    );
                    return;
                  }

                  // SAVE TRIP
                  savedTrips.add({
                    'tripName': tripName,
                    'destination': destination,
                    'startDate': startDate,
                    'endDate': endDate,
                    'activities': <Activity>[],
                  });

                  await saveTrips();

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '$tripName to $destination saved successfully!',
                      ),
                    ),
                  );

                  Navigator.pop(context);
                },

                icon: const Icon(Icons.save_outlined),

                label: const Text('Save Trip'),

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF718C73),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// MY TRIPS SCREEN

class MyTripScreen extends StatefulWidget {
  const MyTripScreen({super.key});

  @override
  State<MyTripScreen> createState() => _MyTripScreenState();
}

class _MyTripScreenState extends State<MyTripScreen> {
  // EDIT TRIP
  Future<void> editTrip(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EditTripScreen(tripIndex: index, trip: savedTrips[index]),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      setState(() {});
    }
  }

  // OPEN ACTIVITIES
  void openActivities(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ActivityScreen(tripIndex: index)),
    );
  }

  // DELETE TRIP
  Future<void> deleteTrip(int index) async {
    setState(() {
      savedTrips.removeAt(index);
    });

    await saveTrips();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Trip deleted successfully!')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Trips',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),

      body: savedTrips.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.luggage_outlined,
                    size: 75,
                    color: Color(0xFFA8BDA7),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'No trips added yet!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF34483B),
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Your next adventure is waiting.',
                    style: TextStyle(fontSize: 15, color: Color(0xFF718C73)),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: savedTrips.length,

              itemBuilder: (context, index) {
                final trip = savedTrips[index];

                return Card(
                  color: Colors.white,
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 18),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: Color(0xFFDCE8DC)),
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(18),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // TRIP NAME AND ICON
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCE8DC),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.flight_takeoff,
                                color: Color(0xFF718C73),
                                size: 28,
                              ),
                            ),

                            const SizedBox(width: 14),

                            Expanded(
                              child: Text(
                                trip['tripName'] ?? 'Unnamed Trip',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF34483B),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // DESTINATION
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: Color(0xFF718C73),
                            ),

                            const SizedBox(width: 8),

                            Expanded(
                              child: Text(
                                trip['destination'] ?? 'Not provided',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF526454),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // START DATE
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 18,
                              color: Color(0xFF718C73),
                            ),

                            const SizedBox(width: 8),

                            Text(
                              'Start: ${trip['startDate'] ?? 'Not provided'}',
                              style: const TextStyle(color: Color(0xFF526454)),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // END DATE
                        Row(
                          children: [
                            const Icon(
                              Icons.event,
                              size: 18,
                              color: Color(0xFF718C73),
                            ),

                            const SizedBox(width: 8),

                            Text(
                              'End: ${trip['endDate'] ?? 'Not provided'}',
                              style: const TextStyle(color: Color(0xFF526454)),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        const Divider(color: Color(0xFFDCE8DC)),

                        // ACTION BUTTONS
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            // ACTIVITIES
                            TextButton.icon(
                              onPressed: () {
                                openActivities(index);
                              },
                              icon: const Icon(Icons.event_note),
                              label: const Text('Activities'),
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFF718C73),
                              ),
                            ),

                            // EDIT
                            IconButton(
                              tooltip: 'Edit trip',
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: Color(0xFF718C73),
                              ),
                              onPressed: () {
                                editTrip(index);
                              },
                            ),

                            // DELETE
                            IconButton(
                              tooltip: 'Delete trip',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                              ),
                              onPressed: () {
                                deleteTrip(index);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// EDIT TRIP SCREEN
class EditTripScreen extends StatefulWidget {
  final int tripIndex;
  final Map<String, dynamic> trip;

  const EditTripScreen({
    super.key,
    required this.tripIndex,
    required this.trip,
  });

  @override
  State<EditTripScreen> createState() => _EditTripScreenState();
}

class _EditTripScreenState extends State<EditTripScreen> {
  late TextEditingController tripNameController;
  late TextEditingController destinationController;
  late TextEditingController startDateController;
  late TextEditingController endDateController;

  @override
  void initState() {
    super.initState();

    tripNameController = TextEditingController(
      text: widget.trip['tripName'] ?? '',
    );

    destinationController = TextEditingController(
      text: widget.trip['destination'] ?? '',
    );

    startDateController = TextEditingController(
      text: widget.trip['startDate'] ?? '',
    );

    endDateController = TextEditingController(
      text: widget.trip['endDate'] ?? '',
    );
  }

  @override
  void dispose() {
    tripNameController.dispose();
    destinationController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Trip')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: tripNameController,
                decoration: const InputDecoration(
                  labelText: 'Trip name',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: destinationController,
                decoration: const InputDecoration(
                  labelText: 'Destination',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: startDateController,
                decoration: const InputDecoration(
                  labelText: 'Start date',
                  hintText: 'DD/MM/YYYY',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: endDateController,
                decoration: const InputDecoration(
                  labelText: 'End date',
                  hintText: 'DD/MM/YYYY',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: () async {
                  String tripName = tripNameController.text.trim();

                  String destination = destinationController.text.trim();

                  String startDate = startDateController.text.trim();

                  String endDate = endDateController.text.trim();

                  // CHECK EMPTY FIELDS
                  if (tripName.isEmpty ||
                      destination.isEmpty ||
                      startDate.isEmpty ||
                      endDate.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please fill in all fields.'),
                      ),
                    );
                    return;
                  }

                  // CHECK DATE VALIDITY
                  final parsedStartDate = parseDate(startDate);
                  final parsedEndDate = parseDate(endDate);

                  if (parsedStartDate == null || parsedEndDate == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Please enter valid dates in DD/MM/YYYY format.',
                        ),
                      ),
                    );
                    return;
                  }

                  // CHECK DATE ORDER
                  if (parsedEndDate.isBefore(parsedStartDate)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('End date cannot be before start date.'),
                      ),
                    );
                    return;
                  }

                  // UPDATE TRIP
                  savedTrips[widget.tripIndex] = {
                    'tripName': tripName,
                    'destination': destination,
                    'startDate': startDate,
                    'endDate': endDate,
                    'activities': savedTrips[widget.tripIndex]['activities'],
                  };

                  await saveTrips();

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Trip updated successfully!')),
                  );

                  Navigator.pop(context, true);
                },
                child: const Text('Update Trip'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ACTIVITY SCREEN

class ActivityScreen extends StatefulWidget {
  final int tripIndex;

  const ActivityScreen({super.key, required this.tripIndex});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final TextEditingController activityController = TextEditingController();

  DateTime? selectedActivityDate;

  @override
  void dispose() {
    activityController.dispose();
    super.dispose();
  }

  // ADD A NEW ACTIVITY
  Future<void> addActivity() async {
    final name = activityController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an activity name.')),
      );
      return;
    }

    final trip = savedTrips[widget.tripIndex];

    final tripStartDate = parseDate(trip['startDate']);
    final tripEndDate = parseDate(trip['endDate']);

    if (selectedActivityDate != null) {
      final activityDate = selectedActivityDate!;

      if (tripStartDate == null || tripEndDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('The trip dates are invalid.')),
        );
        return;
      }

      if (activityDate.isBefore(tripStartDate) ||
          activityDate.isAfter(tripEndDate)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Activity date must be within your trip dates.'),
          ),
        );
        return;
      }
    }

    final List<Activity> activities =
        savedTrips[widget.tripIndex]['activities'] as List<Activity>;

    setState(() {
      activities.add(Activity(name: name, activityDate: selectedActivityDate));

      selectedActivityDate = null;
    });

    await saveTrips();

    if (!mounted) return;

    activityController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Activity added successfully!')),
    );
  }

  // EDIT AN EXISTING ACTIVITY
  Future<void> editActivity(List<Activity> activities, int index) async {
    final TextEditingController editController = TextEditingController(
      text: activities[index].name,
    );

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Activity'),
          content: TextField(
            controller: editController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Activity name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final updatedName = editController.text.trim();

                if (updatedName.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Activity name cannot be empty.'),
                    ),
                  );
                  return;
                }

                setState(() {
                  activities[index].name = updatedName;
                });

                await saveTrips();

                if (!mounted) return;

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Activity updated successfully!'),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    editController.dispose();
  }

  // DELETE AN ACTIVITY
  Future<void> deleteActivity(List<Activity> activities, int index) async {
    setState(() {
      activities.removeAt(index);
    });

    await saveTrips();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Activity deleted successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Activity> activities =
        savedTrips[widget.tripIndex]['activities'] as List<Activity>;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Trip Activities',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ADD ACTIVITY FORM
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFDCE8DC)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Plan an Activity',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF34483B),
                    ),
                  ),

                  const SizedBox(height: 18),

                  TextField(
                    controller: activityController,
                    decoration: InputDecoration(
                      labelText: 'Activity name',
                      hintText: 'e.g. Visit the Eiffel Tower',
                      prefixIcon: const Icon(
                        Icons.local_activity_outlined,
                        color: Color(0xFF718C73),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF6F1E7),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // DATE PICKER
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          selectedActivityDate == null
                              ? 'No date selected'
                              : 'Date: ${selectedActivityDate!.day}/${selectedActivityDate!.month}/${selectedActivityDate!.year}',
                          style: const TextStyle(color: Color(0xFF526454)),
                        ),
                      ),

                      TextButton.icon(
                        onPressed: () async {
                          final DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: selectedActivityDate ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2101),
                          );

                          if (pickedDate != null) {
                            setState(() {
                              selectedActivityDate = pickedDate;
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_month),
                        label: const Text('Choose Date'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF718C73),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // ADD BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: addActivity,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Activity'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF718C73),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // ACTIVITIES HEADING
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'My Activities',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF34483B),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ACTIVITIES LIST
            Expanded(
              child: activities.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.event_note,
                            size: 60,
                            color: Color(0xFFA8BDA7),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No activities added yet!',
                            style: TextStyle(
                              fontSize: 17,
                              color: Color(0xFF718C73),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: activities.length,
                      itemBuilder: (context, index) {
                        final activity = activities[index];

                        return Card(
                          color: Colors.white,
                          elevation: 1,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: Color(0xFFDCE8DC)),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),

                            // COMPLETION CHECKBOX
                            leading: Checkbox(
                              value: activity.isCompleted,
                              activeColor: const Color(0xFF718C73),
                              onChanged: (bool? value) async {
                                setState(() {
                                  activity.isCompleted = value ?? false;
                                });

                                await saveTrips();
                              },
                            ),

                            // ACTIVITY NAME
                            title: Text(
                              activity.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                decoration: activity.isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: activity.isCompleted
                                    ? Colors.grey
                                    : const Color(0xFF34483B),
                              ),
                            ),

                            // ACTIVITY DATE
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Text(
                                activity.activityDate == null
                                    ? 'No date set'
                                    : 'Date: ${activity.activityDate!.day}/${activity.activityDate!.month}/${activity.activityDate!.year}',
                                style: const TextStyle(
                                  color: Color(0xFF718C73),
                                ),
                              ),
                            ),

                            // EDIT AND DELETE
                            trailing: Wrap(
                              spacing: 0,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: Color(0xFF718C73),
                                  ),
                                  tooltip: 'Edit activity',
                                  onPressed: () {
                                    editActivity(activities, index);
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.redAccent,
                                  ),
                                  tooltip: 'Delete activity',
                                  onPressed: () {
                                    deleteActivity(activities, index);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// SETTINGS SCREEN

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFFDCE8DC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.settings,
                  size: 45,
                  color: Color(0xFF718C73),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Center(
              child: Text(
                'Make TravelMate Yours',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF34483B),
                ),
              ),
            ),

            const SizedBox(height: 10),

            const Center(
              child: Text(
                'Manage your app preferences',
                style: TextStyle(fontSize: 15, color: Colors.grey),
              ),
            ),

            const SizedBox(height: 35),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),

              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Color(0xFF718C73), size: 28),

                  SizedBox(width: 15),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'About TravelMate',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF34483B),
                          ),
                        ),

                        SizedBox(height: 5),

                        Text(
                          'Your personal companion for planning and organising trips.',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),

              child: const Row(
                children: [
                  Icon(
                    Icons.favorite_outline,
                    color: Color(0xFF718C73),
                    size: 28,
                  ),

                  SizedBox(width: 15),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Travel Made Simple',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF34483B),
                          ),
                        ),

                        SizedBox(height: 5),

                        Text(
                          'Plan your trips, organise activities and keep everything in one place.',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            const Center(
              child: Text(
                'TravelMate',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF718C73),
                ),
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
