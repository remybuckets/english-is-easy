import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ── Supabase client ───────────────────────────────────────────────────────────
// Single source of truth for the Supabase client throughout the app.
// Use this instead of calling Supabase.instance.client directly in widgets.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

// ── Auth state stream ─────────────────────────────────────────────────────────
// Emits every time the user signs in, signs out, or the token refreshes.
// The router listens to this to trigger redirects.
final authStateProvider = StreamProvider<AuthState>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange;
});

// ── Current user (nullable) ───────────────────────────────────────────────────
// Convenience provider — returns the Supabase User or null if signed out.
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.whenOrNull(
    data: (state) => state.session?.user,
  );
});

// ── Current user profile ──────────────────────────────────────────────────────
// Fetches the profiles row for the signed-in user.
// Returns null while loading or when signed out.
// The router uses the role field to decide which shell to show.
final currentProfileProvider = FutureProvider((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;

  final client = ref.watch(supabaseClientProvider);
  final response = await client
      .from('profiles')
      .select()
      .eq('id', user.id)
      .maybeSingle();

  return response;
});