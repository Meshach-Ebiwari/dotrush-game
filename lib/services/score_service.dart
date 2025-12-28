import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';

class ScoreService extends ChangeNotifier {
  static const String _highScoreKey = 'high_score';
  static const String _totalGamesKey = 'total_games';
  static const String _anonymousIdKey = 'anonymous_user_id';
  static const String _scoresCollectionKey = 'user_scores';
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  SharedPreferences? _prefs;
  String? _anonymousUserId;
  
  int _highScore = 0;
  int _totalGames = 0;
  bool _isInitialized = false;
  
  // Getters
  int get highScore => _highScore;
  int get totalGames => _totalGames;
  bool get isInitialized => _isInitialized;
  String? get anonymousUserId => _anonymousUserId;
  
  /// Initialize the score service
  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadLocalScores();
      await _generateAnonymousUserId();
      _isInitialized = true;
      notifyListeners();
      
      // Sync with Firebase in background (non-blocking)
      _syncWithFirebase();
    } catch (e) {
      debugPrint('ScoreService initialization error: $e');
      _isInitialized = true; // Still mark as initialized for offline use
      notifyListeners();
    }
  }
  
  /// Load scores from local storage
  Future<void> _loadLocalScores() async {
    _highScore = _prefs?.getInt(_highScoreKey) ?? 0;
    _totalGames = _prefs?.getInt(_totalGamesKey) ?? 0;
  }
  
  /// Generate or retrieve anonymous user ID
  Future<void> _generateAnonymousUserId() async {
    _anonymousUserId = _prefs?.getString(_anonymousIdKey);
    
    if (_anonymousUserId == null) {
      // Generate unique ID based on device info + timestamp
      try {
        final deviceInfo = DeviceInfoPlugin();
        String deviceId = '';
        
        if (Platform.isAndroid) {
          final androidInfo = await deviceInfo.androidInfo;
          deviceId = androidInfo.id;
        } else if (Platform.isIOS) {
          final iosInfo = await deviceInfo.iosInfo;
          deviceId = iosInfo.identifierForVendor ?? '';
        }
        
        _anonymousUserId = 'anon_${deviceId}_${DateTime.now().millisecondsSinceEpoch}';
        await _prefs?.setString(_anonymousIdKey, _anonymousUserId!);
      } catch (e) {
        // Fallback to timestamp-based ID
        _anonymousUserId = 'anon_fallback_${DateTime.now().millisecondsSinceEpoch}';
        await _prefs?.setString(_anonymousIdKey, _anonymousUserId!);
      }
    }
  }
  
  /// Save a new score (called after each game)
  Future<void> saveScore(int score) async {
    try {
      // Always update total games
      _totalGames++;
      await _prefs?.setInt(_totalGamesKey, _totalGames);
      
      // Update high score if needed
      if (score > _highScore) {
        _highScore = score;
        await _prefs?.setInt(_highScoreKey, _highScore);
      }
      
      notifyListeners();
      
      // Sync with Firebase in background
      _syncScoreToFirebase(score);
    } catch (e) {
      debugPrint('Error saving score locally: $e');
    }
  }
  
  /// Sync current scores with Firebase (non-blocking)
  Future<void> _syncWithFirebase() async {
    if (_anonymousUserId == null) return;
    
    try {
      final docRef = _firestore.collection(_scoresCollectionKey).doc(_anonymousUserId);
      final doc = await docRef.get();
      
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final cloudHighScore = data['highScore'] as int? ?? 0;
        final cloudTotalGames = data['totalGames'] as int? ?? 0;
        
        // Use the higher values between local and cloud
        bool updated = false;
        if (cloudHighScore > _highScore) {
          _highScore = cloudHighScore;
          await _prefs?.setInt(_highScoreKey, _highScore);
          updated = true;
        }
        
        if (cloudTotalGames > _totalGames) {
          _totalGames = cloudTotalGames;
          await _prefs?.setInt(_totalGamesKey, _totalGames);
          updated = true;
        }
        
        if (updated) {
          notifyListeners();
        }
      }
      
      // Update cloud with current local values
      await _updateFirebaseScores();
    } catch (e) {
      debugPrint('Firebase sync error: $e');
    }
  }
  
  /// Sync individual score to Firebase
  Future<void> _syncScoreToFirebase(int newScore) async {
    if (_anonymousUserId == null) return;
    
    try {
      await _updateFirebaseScores();
    } catch (e) {
      debugPrint('Error syncing score to Firebase: $e');
    }
  }
  
  /// Update Firebase with current scores
  Future<void> _updateFirebaseScores() async {
    if (_anonymousUserId == null) return;
    
    try {
      final docRef = _firestore.collection(_scoresCollectionKey).doc(_anonymousUserId);
      await docRef.set({
        'highScore': _highScore,
        'totalGames': _totalGames,
        'lastUpdated': FieldValue.serverTimestamp(),
        'deviceInfo': {
          'platform': Platform.operatingSystem,
          'version': Platform.operatingSystemVersion,
        }
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error updating Firebase scores: $e');
    }
  }
  
  /// Reset all scores (for testing or user request)
  Future<void> resetScores() async {
    try {
      _highScore = 0;
      _totalGames = 0;
      
      await _prefs?.setInt(_highScoreKey, 0);
      await _prefs?.setInt(_totalGamesKey, 0);
      
      notifyListeners();
      
      // Also reset in Firebase
      await _updateFirebaseScores();
    } catch (e) {
      debugPrint('Error resetting scores: $e');
    }
  }
  
  /// Get top scores for leaderboard display
  List<int> getTopScores({int limit = 5}) {
    // For now, return local high score and some mock data
    // In a full implementation, this would fetch from Firebase
    List<int> scores = [_highScore];
    
    // Add some example scores for demonstration
    if (_highScore > 0) {
      scores.addAll([
        (_highScore * 0.9).round(),
        (_highScore * 0.8).round(),
        (_highScore * 0.7).round(),
        (_highScore * 0.6).round(),
      ]);
    }
    
    scores.sort((a, b) => b.compareTo(a)); // Sort descending
    return scores.take(limit).toList();
  }
  
  /// Check if a score is a new high score
  bool isNewHighScore(int score) {
    return score > _highScore;
  }
}