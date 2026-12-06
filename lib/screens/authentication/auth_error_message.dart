import 'package:supabase_flutter/supabase_flutter.dart';

String authErrorMessage(AuthException error) {
  final message = error.message.toLowerCase();

  if (message.contains('invalid login credentials')) {
    return 'Email atau kata sandi salah.';
  }

  if (message.contains('user already registered') ||
      message.contains('already registered')) {
    return 'Email sudah terdaftar. Silakan masuk.';
  }

  if (message.contains('email not confirmed')) {
    return 'Email belum dikonfirmasi. Silakan periksa email Anda.';
  }

  if (message.contains('password')) {
    return 'Kata sandi tidak memenuhi ketentuan.';
  }

  if (message.contains('invalid email') || message.contains('email address')) {
    return 'Alamat email tidak valid.';
  }

  if (message.contains('rate limit') || message.contains('too many requests')) {
    return 'Terlalu banyak percobaan. Silakan coba lagi nanti.';
  }

  return 'Proses autentikasi gagal. Silakan coba lagi.';
}
