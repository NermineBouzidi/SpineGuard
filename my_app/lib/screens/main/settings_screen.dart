import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool vibration = true;
  bool isLoading = true;

  // Dynamic user data
  String name = "User";
  String email = "user@example.com";
  String? gender;
  String? dateOfBirth;
  String? height;
  String? weight;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  // 🔥 FETCH USER PROFILE FROM BACKEND
  Future<void> _loadUserProfile() async {
    final authService = AuthService();
    final response = await authService.getUserProfile();
    
    if (response["success"] == true && response["user"] != null) {
      setState(() {
        name = response["user"]["name"] ?? "User";
        email = response["user"]["email"] ?? "user@example.com";
        gender = response["user"]["gender"];
        dateOfBirth = response["user"]["dateOfBirth"];
        height = response["user"]["height"]?.toString();
        weight = response["user"]["weight"]?.toString();
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
      // Optional: Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response["message"] ?? "Failed to load profile"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6)))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _profileCard(),
                const SizedBox(height: 24),

                _sectionTitle("Account"),
                _settingsTile(
                  icon: Icons.person_outline,
                  title: "Edit Profile",
                  onTap: _openEditProfile,
                ),

                const SizedBox(height: 24),
                _sectionTitle("Device"),
                _settingsTile(
                  icon: Icons.tune,
                  title: "Calibration",
                  subtitle: "Calibrated",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CalibrationScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),
                _sectionTitle("Notifications"),
                _settingsTile(
                  icon: Icons.notifications_none,
                  title: "Notification Settings",
                  subtitle: "Manage alerts & reminders",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationSettingsScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),
                _sectionTitle("Preferences"),
                _switchTile(
                  icon: Icons.vibration,
                  title: "Vibration Alerts",
                  value: vibration,
                  onChanged: (val) => setState(() => vibration = val),
                ),

                const SizedBox(height: 24),
                _sectionTitle("Legal & Info"),
                _settingsTile(
                  icon: Icons.privacy_tip_outlined,
                  title: "Privacy Policy",
                  onTap: () {},
                ),

                const SizedBox(height: 32),
                _logoutButton(),
              ],
            ),
    );
  }

  // ---------------- UI PARTS ----------------

  Widget _profileCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: const Color(0xFF8B5CF6),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : "U",
              style: const TextStyle(color: Colors.white, fontSize: 22),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                Text(email,
                    style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _openEditProfile,
          ),
        ],
      ),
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

  Widget _settingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: const Color(0xFF8B5CF6)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(icon, color: const Color(0xFF8B5CF6)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFF8B5CF6),
    );
  }

  Widget _logoutButton() {
    return ElevatedButton.icon(
      onPressed: () => _handleLogout(),
      icon: const Icon(Icons.logout),
      label: const Text("Log Out"),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.redAccent,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  // ---------------- ACTIONS ----------------

  void _openEditProfile() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => EditProfileSheet(
        currentHeight: height,
        currentWeight: weight,
        currentDateOfBirth: dateOfBirth,
        currentGender: gender,
        onSave: (updatedData) async {
          // 🔥 CALL UPDATE PROFILE API
          final authService = AuthService();
          final token = await authService.getToken();
          
          if (token == null) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Authentication error. Please login again."),
                  backgroundColor: Colors.red,
                ),
              );
            }
            return;
          }

          final response = await authService.updateProfile(
            gender: updatedData['gender'] ?? gender ?? '',
            dateOfBirth: updatedData['dateOfBirth'] ?? dateOfBirth ?? '',
            height: updatedData['height'] ?? height ?? '',
            weight: updatedData['weight'] ?? weight ?? '',
            authToken: token,
          );

          if (response["success"] == true) {
            // Reload profile data
            _loadUserProfile();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Profile updated successfully!"),
                  backgroundColor: Colors.green,
                ),
              );
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(response["message"] ?? "Failed to update profile"),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
      ),
    );
  }

  Future<void> _handleLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Log out"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              "Log out",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await AuthService().logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }
}

/* ===========================================================
   EDIT PROFILE BOTTOM SHEET (FIXED)
   =========================================================== */

class EditProfileSheet extends StatefulWidget {
  final String? currentHeight;
  final String? currentWeight;
  final String? currentDateOfBirth;
  final String? currentGender;
  final Function(Map<String, String>) onSave;

  const EditProfileSheet({
    super.key,
    this.currentHeight,
    this.currentWeight,
    this.currentDateOfBirth,
    this.currentGender,
    required this.onSave,
  });

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  late TextEditingController heightController;
  late TextEditingController weightController;
  late TextEditingController dobController;
  String? selectedGender;

  @override
  void initState() {
    super.initState();
    heightController = TextEditingController(text: widget.currentHeight);
    weightController = TextEditingController(text: widget.currentWeight);
    dobController = TextEditingController(text: widget.currentDateOfBirth);
    selectedGender = widget.currentGender;
  }

  @override
  void dispose() {
    heightController.dispose();
    weightController.dispose();
    dobController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    // Parse existing date if available
    DateTime initialDate = DateTime.now();
    if (dobController.text.isNotEmpty) {
      try {
        initialDate = DateTime.parse(dobController.text);
      } catch (e) {
        // If parsing fails, use current date
        initialDate = DateTime.now();
      }
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        dobController.text = picked.toString().split(' ')[0];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Edit Profile",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            TextField(
              controller: heightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Height (cm)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            
            TextField(
              controller: weightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Weight (kg)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            
            // 🔥 FIXED: Added readOnly to prevent keyboard from showing
            TextField(
              controller: dobController,
              readOnly: true, // 👈 This is the key fix!
              decoration: InputDecoration(
                labelText: "Date of Birth (YYYY-MM-DD)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                suffixIcon: const Icon(Icons.calendar_today),
              ),
              onTap: _selectDate, // 👈 Extracted to separate method
            ),
            const SizedBox(height: 12),
            
            DropdownButtonFormField<String>(
              value: selectedGender,
              decoration: InputDecoration(
                labelText: "Gender",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              items: const [
                DropdownMenuItem(value: "male", child: Text("Male")),
                DropdownMenuItem(value: "female", child: Text("Female")),
                DropdownMenuItem(value: "other", child: Text("Other")),
              ],
              onChanged: (value) {
                setState(() {
                  selectedGender = value;
                });
              },
            ),
            const SizedBox(height: 20),
            
            ElevatedButton(
              onPressed: () {
                widget.onSave({
                  'height': heightController.text,
                  'weight': weightController.text,
                  'dateOfBirth': dobController.text,
                  'gender': selectedGender ?? '',
                });
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: const Color(0xFF8B5CF6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text("Save"),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/* ===========================================================
   CALIBRATION SCREEN
   =========================================================== */

class CalibrationScreen extends StatelessWidget {
  const CalibrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.my_location, size: 80, color: Color(0xFF8B5CF6)),
            const SizedBox(height: 24),
            const Text(
              "Calibrate Your Belt",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              "Calibration helps your belt understand your ideal posture.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _check("Sit or stand in your best posture"),
            _check("Keep still for 3 seconds"),
            _check("Done! Your baseline is saved"),
            const Spacer(),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: const Color(0xFF8B5CF6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text("Start Calibration"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _check(String text) {
    return ListTile(
      leading: const Icon(Icons.check_circle, color: Color(0xFF8B5CF6)),
      title: Text(text),
    );
  }
}

/* ===========================================================
   NOTIFICATION SETTINGS SCREEN
   =========================================================== */

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.notifications, size: 80, color: Color(0xFF8B5CF6)),
            const SizedBox(height: 24),
            const Text(
              "Stay On Track",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              "Get gentle reminders when your posture needs attention.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _item("Posture Alerts", "When you start slouching"),
            _item("Achievements", "Celebrate your progress"),
            _item("Daily Reminders", "Start your training session"),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Not Now"),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B5CF6),
                    ),
                    child: const Text("Enable"),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _item(String title, String subtitle) {
    return ListTile(
      leading: const Icon(Icons.check_circle_outline, color: Color(0xFF8B5CF6)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
    );
  }
}