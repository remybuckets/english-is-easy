import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers/auth_provider.dart';

// ── Auth repository provider ──────────────────────────────────────────────────
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider));
});

// ── Auth repository ───────────────────────────────────────────────────────────
class AuthRepository {
  const AuthRepository(this._client);
  final SupabaseClient _client;

  // ── Sign in ─────────────────────────────────────────────────────────────────
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    // On success Supabase updates the session automatically.
    // authStateProvider emits a new value → router redirects by role.
    // On failure it throws an AuthException which the UI catches.
  }

  // ── Register ────────────────────────────────────────────────────────────────
  Future<void> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String role,        // 'student' | 'teacher'
    String? schoolCode,          // null for self-study students
  }) async {
    // Step 1: create the auth user
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        'full_name': fullName.trim(),
      },
    );

    final userId = response.user?.id;
    if (userId == null) throw Exception('Registration failed — no user returned.');

    // Step 2: resolve school_id from code (if provided)
    String? schoolId;
    if (schoolCode != null && schoolCode.trim().isNotEmpty) {
      final school = await _client
          .from('schools')
          .select('id')
          .eq('code', schoolCode.trim().toUpperCase())
          .maybeSingle();

      if (school == null) {
        throw Exception('School code not found. Please check with your teacher.');
      }
      schoolId = school['id'] as String;
    }

    // Step 3: insert the profiles row
    // (A Supabase DB trigger could do this automatically, but explicit is
    //  clearer for an MVP and easier to debug.)
    await _client.from('profiles').insert({
      'id': userId,
      'full_name': fullName.trim(),
      'role': role,
      if (schoolId != null) 'school_id': schoolId,
    });

    if (role == 'student'){
      await _client.rpc(
        'initialise_student_progress',
        params: {'p_student_id': userId},
      );
    }
  }

  // ── Sign out ────────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // ── Password reset ──────────────────────────────────────────────────────────
  Future<void> sendPasswordReset(String email) async {
    await _client.auth.resetPasswordForEmail(email.trim());
  }
}