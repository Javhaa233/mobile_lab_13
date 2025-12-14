import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/provider/globalProvider.dart';
import 'login_page.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
  return Consumer<Global_provider>(
    builder: (context, provider, child) {
      final lang = provider.languageCode;

        // Helper: хэлээр text буцаах
      String t(String en, String mn) => lang == 'mn' ? mn : en;
      // ------------------- NOT LOGGED IN -------------------
      if (!provider.isLoggedIn) {
        return Scaffold(
          appBar: AppBar(
            title: Text(t("Profile", "Профайл")),
          ),
          body: Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => LoginPage()),
                );
              },
              child: Text(
                  t("Log in to view your profile",
                      "Профайлыг харахын тулд нэвтэрнэ үү"),
                  style: const TextStyle(fontSize: 16),
                ),
            ),
          ),
        );
      }

      // ------------------- LOGGED IN -------------------
      final user = provider.loggedUser!;

      return Scaffold(
        appBar: AppBar(
          title: Text(t("Profile", "Профайл")),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                provider.logout();
              },
            )
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // --- Profile Avatar + Name ---
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.blue.shade100,
                      child: const Icon(
                        Icons.person,
                        size: 55,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "${user.name!.firstname} ${user.name!.lastname}",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      user.email ?? "",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // --- Information Card ---
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade300,
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _infoRow(Icons.phone, t("Phone", "Утас"), user.phone ?? ""),
                    const Divider(),
                    _infoRow(Icons.location_city, t("City", "Хот"), user.address!.city ?? ""),
                    const Divider(),
                    _infoRow(Icons.home, t("Street", "Гудамж"), user.address!.street ?? ""),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 3,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t("Language", "Хэл"),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      DropdownButton<String>(
                        value: provider.languageCode,
                        items: [
                          DropdownMenuItem(
                            value: 'en',
                            child: Text(t("English", "Англи")),
                          ),
                          DropdownMenuItem(
                            value: 'mn',
                            child: Text(t("Mongolian", "Монгол")),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            provider.setLanguage(val);
                          }
                        },
                      ),
                    ],
                  ),
                ),

              // --- Logout Button ---
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: Colors.red.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label:  Text(
                    t("Logout", "Гарах"),
                    style: TextStyle(color: Colors.red, fontSize: 16),
                  ),
                  onPressed: () {
                    provider.logout();
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _infoRow(IconData icon, String label, String value) {
  return Row(
    children: [
      Icon(icon, size: 28, color: Colors.blue),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500)),
            const SizedBox(height: 3),
            Text(value, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    ],
  );
}

}
