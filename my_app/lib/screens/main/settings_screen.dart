import 'package:flutter/material.dart';
import '../../widgets/bottom_nav.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool darkMode = false;
  bool vibration = true;

  // Simulated user profile
  String name = "Nermine";
  String email = "nermine@example.com";
  int height = 170;
  int weight = 60;
  String goal = "Reduce back pain";

  // Dialog controllers
  bool showEditProfile = false;

  // Temporary edit controllers
  final _nameController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _goalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = name;
    _heightController.text = height.toString();
    _weightController.text = weight.toString();
    _goalController.text = goal;
  }

  void _saveProfile() {
    setState(() {
      name = _nameController.text;
      height = int.tryParse(_heightController.text) ?? height;
      weight = int.tryParse(_weightController.text) ?? weight;
      goal = _goalController.text;
      showEditProfile = false;
    });
  }

  void _logout() {
    // Here you can call your auth logout logic
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ListView(
                children: [
                  const SizedBox(height: 20),
                  Text(
                    "Settings",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Profile Card
                  Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                child: Text(
                                  name[0].toUpperCase(),
                                  style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                                backgroundColor: Colors.purple,
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    email,
                                    style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade600),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () {
                                  setState(() {
                                    showEditProfile = true;
                                  });
                                },
                              )
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _profileStat("Height", "$height cm"),
                              _profileStat("Weight", "$weight kg"),
                              _profileStat("Goal", goal),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Device Section
                  _sectionTitle("Device"),
                  _settingsButton(
                      icon: Icons.bluetooth,
                      label: "Calibration",
                      subtitle: "Not calibrated",
                      onTap: () {}),
                  const SizedBox(height: 20),

                  // Notifications
                  _sectionTitle("Notifications"),
                  _settingsButton(
                      icon: Icons.notifications,
                      label: "Notification Settings",
                      subtitle: "Manage alerts & reminders",
                      onTap: () {}),
                  const SizedBox(height: 20),

                  // Preferences
                  _sectionTitle("Preferences"),
                  _settingsSwitch(
                      icon: Icons.dark_mode,
                      label: "Dark Mode",
                      value: darkMode,
                      onChanged: (val) {
                        setState(() {
                          darkMode = val;
                        });
                      }),
                  _settingsSwitch(
                      icon: Icons.vibration,
                      label: "Vibration Alerts",
                      value: vibration,
                      onChanged: (val) {
                        setState(() {
                          vibration = val;
                        });
                      }),
                  const SizedBox(height: 30),

                  // Logout
                  ElevatedButton.icon(
                    onPressed: _logout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.logout),
                    label: const Text("Log Out"),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      "SpineGuide v1.0.0",
                      style:
                          TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),

            // Edit Profile Dialog
            if (showEditProfile)
              _editProfileDialog(context),
          ],
        ),
      ),
    );
  }

  Widget _profileStat(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.grey.shade500,
      ),
    );
  }

  Widget _settingsButton(
      {required IconData icon,
      required String label,
      String? subtitle,
      required VoidCallback onTap}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 2,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: Colors.purple),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  Widget _settingsSwitch(
      {required IconData icon,
      required String label,
      required bool value,
      required Function(bool) onChanged}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, color: Colors.purple),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.purple,
        ),
      ),
    );
  }

  Widget _editProfileDialog(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => showEditProfile = false),
      child: Container(
        color: Colors.black54,
        alignment: Alignment.center,
        child: GestureDetector(
          onTap: () {},
          child: Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Edit Profile",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _profileTextField("Name", _nameController),
                  const SizedBox(height: 8),
                  _profileTextField("Height (cm)", _heightController,
                      isNumber: true),
                  const SizedBox(height: 8),
                  _profileTextField("Weight (kg)", _weightController,
                      isNumber: true),
                  const SizedBox(height: 8),
                  _profileTextField("Goal", _goalController),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              showEditProfile = false;
                            });
                          },
                          child: const Text("Cancel"),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saveProfile,
                          child: const Text("Save"),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _profileTextField(String label, TextEditingController controller,
      {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }
}
