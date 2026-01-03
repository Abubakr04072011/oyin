import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class SupabaseService {
  static Future<List<Map<String, dynamic>>> getQuestions({
    int limit = 20,
  }) async {
    try {
      final response = await supabase.from('questions').select().limit(100);
      List<Map<String, dynamic>> allQuestions = List<Map<String, dynamic>>.from(
        response,
      );
      allQuestions.shuffle(Random());
      return allQuestions.take(limit).toList();
    } catch (e) {
      print('Savollarni olishda xato: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> loginUser(
    String username,
    String password,
  ) async {
    try {
      final response = await supabase
          .from('users')
          .select()
          .eq('username', username)
          .eq('password', password)
          .maybeSingle();

      if (response != null) {
        await supabase
            .from('users')
            .update({'is_online': true})
            .eq('username', username);
      }

      return response;
    } catch (e) {
      print('Login xatosi: $e');
      return null;
    }
  }

  static Future<bool> registerUser(String username, String password) async {
    try {
      final existing = await supabase
          .from('users')
          .select()
          .eq('username', username)
          .maybeSingle();

      if (existing != null) {
        return false;
      }

      await supabase.from('users').insert({
        'username': username,
        'password': password,
        'score': 0,
        'is_online': false,
      });

      return true;
    } catch (e) {
      print('Register xatosi: $e');
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> getLeaderboard() async {
    try {
      final response = await supabase
          .from('users')
          .select('username, score, is_online')
          .order('score', ascending: false)
          .limit(20);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Reyting xatosi: $e');
      return [];
    }
  }

  static Future<void> updateScore(String username, int newScore) async {
    try {
      final user = await supabase
          .from('users')
          .select('score')
          .eq('username', username)
          .single();

      int currentScore = user['score'] ?? 0;

      if (newScore > currentScore) {
        await supabase
            .from('users')
            .update({'score': newScore})
            .eq('username', username);
      }
    } catch (e) {
      print('Ball yangilash xatosi: $e');
    }
  }

  static Future<void> setOffline(String username) async {
    try {
      await supabase
          .from('users')
          .update({'is_online': false})
          .eq('username', username);
    } catch (e) {
      print('Offline xatosi: $e');
    }
  }

  static Future<int> getUserScore(String username) async {
    try {
      final user = await supabase
          .from('users')
          .select('score')
          .eq('username', username)
          .single();
      return user['score'] ?? 0;
    } catch (e) {
      print('Ballni olishda xato: $e');
      return 0;
    }
  }
}
