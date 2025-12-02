// test_screen.dart - COMPLETE FILE
import 'package:flutter/material.dart';
import '../services/tmdb_service.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  String _status = 'Checking API configuration...';
  bool _isTesting = false;

  Future<void> _testApiConnection() async {
    setState(() {
      _isTesting = true;
      _status = 'Testing API connection...';
    });

    try {
      // Check if API key is configured
      if (!TMDbService.isApiKeyConfigured) {
        setState(() {
          _status = '❌ API Key not configured!\n\nPlease replace "YOUR_ACTUAL_API_KEY_HERE" in tmdb_config.dart with your actual TMDb API key.\n\nGet your API key from: https://www.themoviedb.org/settings/api';
        });
        return;
      }

      setState(() {
        _status = '✅ API Key configured\nTesting network connection...';
      });

      // Test a simple API call
      final service = TMDbService();
      final movies = await service.getTrendingMovies();

      setState(() {
        _status = '✅ SUCCESS!\n\nLoaded ${movies.length} trending movies\n\nFirst movie: ${movies.first.title}';
      });
    } catch (e) {
      setState(() {
        _status = '❌ ERROR: $e';
      });
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('API Test'),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.movie,
              size: 80,
              color: Colors.orange,
            ),
            const SizedBox(height: 20),
            const Text(
              'FilmTrail API Test',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _status,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isTesting ? null : _testApiConnection,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
              child: _isTesting
                  ? const CircularProgressIndicator(color: Colors.black)
                  : const Text('Test API Connection'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushReplacementNamed('/home');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Go to Home Screen'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushReplacementNamed('/login');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Go to Login Screen'),
            ),
          ],
        ),
      ),
    );
  }
}