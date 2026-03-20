import 'package:flutter/material.dart';

/// Shown while Supabase auth state and the user profile are being resolved.
/// The router redirects away from this automatically once both are ready.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}