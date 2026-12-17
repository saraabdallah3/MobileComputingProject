import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../../widgets/common.dart';
import '../owner/owner_home.dart';
import '../player/player_home.dart';
import 'login_screen.dart';

/// Picks the first screen: login, player home or owner home.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _auth = AuthService();
  late final _changes = _auth.authChanges;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _changes,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null) return const LoginScreen();
        return _RoleGate(key: ValueKey(user.uid), uid: user.uid);
      },
    );
  }
}

class _RoleGate extends StatefulWidget {
  const _RoleGate({super.key, required this.uid});

  final String uid;

  @override
  State<_RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<_RoleGate> {
  final _auth = AuthService();
  late final Stream<AppUser?> _user = _auth.userStream(widget.uid);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: _user,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user != null) {
          return user.isOwner ? const OwnerHome() : PlayerHome(user: user);
        }
        return Scaffold(
          body: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (snapshot.hasError)
                EmptyState(
                  icon: Icons.error_outline,
                  message: 'Could not load your profile.\n${snapshot.error}',
                )
              else ...[
                const Center(child: CircularProgressIndicator()),
                const SizedBox(height: 16),
                const Text('Loading your profile...'),
              ],
              const SizedBox(height: 16),
              TextButton(
                onPressed: _auth.signOut,
                child: const Text('Sign out'),
              ),
            ],
          ),
        );
      },
    );
  }
}
