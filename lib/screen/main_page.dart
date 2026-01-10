import 'package:flutter/material.dart';
import 'package:ecomerce_flutter/screen/produk/product_list_page.dart';
import 'package:ecomerce_flutter/screen/review/review_list_page.dart';
import 'package:ecomerce_flutter/screen/user/user_list_page.dart';
import 'package:ecomerce_flutter/main.dart'; // untuk akses MyApp.of
import 'package:ecomerce_flutter/screen/auth/login.dart';
import 'package:ecomerce_flutter/service/api_service.dart'; // AuthService

class MainPage extends StatefulWidget {
  const MainPage({Key? key}) : super(key: key);

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  // List halaman
  final List<Widget> _pages = [
    ProductListPage(),
    ReviewListPage(),
    UserListPage(),
  ];

  // Judul AppBar
  final List<String> _titles = [
    "Products",
    "Reviews",
    "Users",
  ];

  // Fungsi logout
  Future<void> _logout() async {
    await AuthService().logout(); // hapus token
    MyApp.of(context)?.updateLoginStatus(false); // update status login di MyApp

    // Navigasi ke LoginPage dan hapus stack
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: "Logout",
          )
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: "Products",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.reviews),
            label: "Reviews",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Users",
          ),
        ],
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
