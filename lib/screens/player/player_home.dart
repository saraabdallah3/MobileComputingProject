import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../../services/cart_service.dart';
import 'cart_screen.dart';
import 'my_rentals_screen.dart';
import 'shop_screen.dart';

class PlayerHome extends StatefulWidget {
  const PlayerHome({super.key, required this.user});

  final AppUser user;

  @override
  State<PlayerHome> createState() => _PlayerHomeState();
}

class _PlayerHomeState extends State<PlayerHome> {
  int _tab = 0;

  Future<void> _logout() async {
    cart.clear();
    await AuthService().signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, ${widget.user.name}'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      // IndexedStack keeps the search text when switching tabs.
      body: IndexedStack(
        index: _tab,
        children: [
          const ShopScreen(),
          CartScreen(
            user: widget.user,
            onSubmitted: () => setState(() => _tab = 2),
          ),
          MyRentalsScreen(userId: widget.user.id),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: cart,
        builder: (context, _) => NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) => setState(() => _tab = index),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.storefront),
              label: 'Shop',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: cart.count > 0,
                label: Text('${cart.count}'),
                child: const Icon(Icons.shopping_cart),
              ),
              label: 'Cart',
            ),
            const NavigationDestination(
              icon: Icon(Icons.receipt_long),
              label: 'My rentals',
            ),
          ],
        ),
      ),
    );
  }
}
