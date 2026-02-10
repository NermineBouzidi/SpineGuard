import 'package:flutter/material.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, String>> messages = [];

  final List<Map<String, String>> faqs = [
    {
      "question": "How do I calibrate the device?",
      "answer":
          "Go to Settings > Device > Calibration. Sit straight and tap Calibrate. Hold still for 2 seconds while the device calibrates to your posture."
    },
    {
      "question": "Why is my device not connecting?",
      "answer":
          "Make sure Bluetooth is enabled on your phone. Check that the device is charged and within range. Try turning Bluetooth off and on again, or restart the app."
    },
    {
      "question": "How often should I use Spine Guard?",
      "answer":
          "For best results, wear your Spine Guard during work hours or whenever you're sitting for extended periods. Regular use helps build better posture habits."
    },
    {
      "question": "Can I shower with the device?",
      "answer":
          "No, the Spine Guard is not waterproof. Please remove it before showering, swimming, or exposing it to water. Clean it with a slightly damp cloth only."
    },
  ];

  void _sendMessage() {
    if (_chatController.text.trim().isEmpty) return;

    setState(() {
      messages.add({"user": _chatController.text.trim()});
      messages.add({
        "bot":
            "Thanks for reaching out! Our support team will get back to you shortly. For immediate help, check our FAQs below."
      });
      _chatController.clear();
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ===================== USER GUIDE MODAL =====================
  void _openUserGuide() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _dialogHeader("User Guide"),
                const SizedBox(height: 12),
                _sectionTitle("Getting Started"),
                _bullet("Charge your Spine Guard fully"),
                _bullet("Place device on your lower back"),
                _bullet("Enable Bluetooth"),
                _bullet("Pair device from settings"),
                const SizedBox(height: 16),
                _sectionTitle("Calibration"),
                const Text(
                  "Sit straight and tap Calibrate. Hold still for 2 seconds.",
                ),
                const SizedBox(height: 16),
                _sectionTitle("Posture Zones"),
                _zone("Excellent", "Perfect alignment", const Color(0xFF8B5CF6)),
                _zone("Good", "Minor deviation", const Color(0xFFBA9EF5)),
                _zone("Normal", "Needs attention", Colors.orange),
                _zone("Bad", "Significant slouching", Colors.red),
                const SizedBox(height: 16),
                _sectionTitle("Vibration Alerts"),
                const Text(
                  "Device vibrates when posture is bad for too long.",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===================== PRIVACY POLICY MODAL =====================
  void _openPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _dialogHeader("Privacy Policy"),
                const SizedBox(height: 6),
                Text(
                  "Last updated: January 16, 2026",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const SizedBox(height: 16),
                _sectionTitle("Information We Collect"),
                _bullet("Posture data"),
                _bullet("Account info (email, name)"),
                _bullet("Usage statistics"),
                const SizedBox(height: 16),
                _sectionTitle("How We Use Data"),
                const Text(
                  "Used to personalize feedback and improve services.",
                ),
                const SizedBox(height: 16),
                _sectionTitle("Security"),
                const Text(
                  "All data is encrypted. We never sell personal data.",
                ),
                const SizedBox(height: 16),
                _sectionTitle("Contact"),
                const Text("privacy@spineguard.com"),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===================== ABOUT APP MODAL =====================
  void _openAboutApp() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _dialogHeader("About App"),
                const SizedBox(height: 12),
                const Text(
                  "Spine Guard",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "Version 1.0.0",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Your personal posture companion for a healthier back and better habits.",
                ),
                const SizedBox(height: 16),
                _sectionTitle("Features"),
                _bullet("Real-time posture monitoring"),
                _bullet("Smart vibration alerts"),
                _bullet("Progress tracking"),
                _bullet("Personalized insights"),
                const SizedBox(height: 16),
                const Text("© 2026 Spine Guard. All rights reserved."),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===================== CHAT WITH AI (MODAL) =====================
  void _openChatWithAI() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.all(16),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: _dialogHeader("Chat with AI"),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ...messages.map((msg) {
                      final isUser = msg.containsKey("user");
                      return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isUser
                                ? const Color(0xFF8B5CF6)
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context).size.width * 0.7,
                          ),
                          child: Text(
                            isUser ? msg["user"]! : msg["bot"]!,
                            style: TextStyle(
                                color: isUser ? Colors.white : Colors.black87),
                          ),
                        ),
                      );
                    }),
                    if (messages.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(Icons.chat_bubble_outline,
                                  size: 64, color: Colors.grey.shade300),
                              const SizedBox(height: 16),
                              Text(
                                "Get instant help",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _chatController,
                        decoration: InputDecoration(
                          hintText: "Type a message...",
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: _sendMessage,
                      child: const CircleAvatar(
                        backgroundColor: Color(0xFF8B5CF6),
                        radius: 24,
                        child: Icon(Icons.send, color: Colors.white),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===================== CONTACT US (EMAIL) =====================
  void _contactUs() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Contact Us"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Need help? Reach out to our support team:"),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.email, color: Color(0xFF8B5CF6)),
                const SizedBox(width: 8),
                const Text("support@spineguard.com"),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Close",
              style: TextStyle(color: Color(0xFF8B5CF6)),
            ),
          ),
        ],
      ),
    );
  }

  // ===================== UI HELPERS =====================
  Widget _dialogHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.close, color: Color(0xFF8B5CF6)),
        )
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("• "),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _zone(String title, String desc, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 6),
          Text("$title: ", style: TextStyle(color: color)),
          Expanded(child: Text(desc)),
        ],
      ),
    );
  }

  // ===================== MAIN UI =====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Support"),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Chat with AI & Contact Us Cards
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _openChatWithAI,
                      child: Container(
                        height: 100,
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Icon(
                                Icons.chat_bubble,
                                color: Colors.white,
                                size: 28,
                              ),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Chat with AI",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    "Get instant help",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _contactUs,
                      child: Container(
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Icon(
                                Icons.email_outlined,
                                color: Color(0xFF8B5CF6),
                                size: 28,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Contact Us",
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    "Email support",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Frequently Asked Questions
              Text(
                "FREQUENTLY ASKED QUESTIONS",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 12),

              ...faqs.map(
                (faq) => Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    leading: const Icon(Icons.help_outline, color: Color(0xFF8B5CF6)),
                    title: Text(
                      faq["question"]!,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(56, 0, 16, 16),
                        child: Text(
                          faq["answer"]!,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            height: 1.5,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Resources
              Text(
                "RESOURCES",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 12),

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.menu_book, color: Color(0xFF8B5CF6)),
                title: const Text(
                  "User Guide",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openUserGuide,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.privacy_tip_outlined, color: Color(0xFF8B5CF6)),
                title: const Text(
                  "Privacy Policy",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openPrivacyPolicy,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.info_outline, color: Color(0xFF8B5CF6)),
                title: const Text(
                  "About App",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openAboutApp,
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}