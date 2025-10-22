import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../models/game.dart';
import '../models/user.dart';
import '../models/transaction.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  final String _baseUrl = 'http://localhost:8000/api';

  factory ApiService() {
    return _instance;
  }

  ApiService._internal();

  // Headers for API requests
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Error handling for HTTP responses
  Future<dynamic> _handleResponse(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to process request: ${response.statusCode} - ${response.body}',
      );
    }
  }

  // GET: User profile by ID
  Future<Map<String, dynamic>> getUserProfile(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/users/$userId'),
        headers: _headers,
      );
      return await _handleResponse(response);
    } catch (e) {
      debugPrint('Error fetching user profile: $e');
      rethrow;
    }
  }

  // GET: Game history for a user
  Future<List<Map<String, dynamic>>> getUserGameHistory(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/users/$userId/games'),
        headers: _headers,
      );
      final data = await _handleResponse(response);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint('Error fetching game history: $e');
      rethrow;
    }
  }

  // GET: Transaction history for a user
  Future<List<Map<String, dynamic>>> getUserTransactions(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/users/$userId/transactions'),
        headers: _headers,
      );
      final data = await _handleResponse(response);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint('Error fetching transactions: $e');
      rethrow;
    }
  }

  // GET: Leaderboard
  Future<List<Map<String, dynamic>>> getLeaderboard(String type) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/leaderboard?type=$type'),
        headers: _headers,
      );
      final data = await _handleResponse(response);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint('Error fetching leaderboard: $e');
      rethrow;
    }
  }

  // POST: Record game result
  Future<Map<String, dynamic>> recordGameResult(GameHistory gameHistory) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/games'),
        headers: _headers,
        body: jsonEncode(gameHistory.toMap()),
      );
      return await _handleResponse(response);
    } catch (e) {
      debugPrint('Error recording game result: $e');
      rethrow;
    }
  }

  // POST: Create transaction
  Future<Map<String, dynamic>> createTransaction(
    Transaction transaction,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/transactions'),
        headers: _headers,
        body: jsonEncode(transaction.toMap()),
      );
      return await _handleResponse(response);
    } catch (e) {
      debugPrint('Error creating transaction: $e');
      rethrow;
    }
  }

  // PUT: Update user profile
  Future<Map<String, dynamic>> updateUserProfile(User user) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/users/${user.id}'),
        headers: _headers,
        body: jsonEncode(user.toMap()),
      );
      return await _handleResponse(response);
    } catch (e) {
      debugPrint('Error updating user profile: $e');
      rethrow;
    }
  }

  // GET: Game configuration
  Future<List<Map<String, dynamic>>> getGameConfigurations() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/games/config'),
        headers: _headers,
      );
      final data = await _handleResponse(response);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint('Error fetching game configurations: $e');
      rethrow;
    }
  }
}
