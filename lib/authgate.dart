import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'authprovider.dart'; // Update path as needed
import '../screens/AuthScreen.dart'; // Your AuthScreen widget
import '../screens/home_screen.dart'; // Your HomeScreen or Dashboard widget

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user != null) {
          return const HomeScreen(); // Authenticated user
        }
        return const AuthScreen(); // Unauthenticated user
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, trace) => Scaffold(
        body: Center(child: Text('Authentication Error: $e')),
      ),
    );
  }
}