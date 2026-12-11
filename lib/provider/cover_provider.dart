import '../component/photo/portfolio_image.dart';
import '../utils/image_url.dart';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CoverProvider extends ChangeNotifier {
  List<String> _photoUrls = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _isDisposed = false;

  static const int _maxAttempts = 4;
  static const Duration _requestTimeout = Duration(seconds: 12);

  List<String> get photoUrls => _photoUrls;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get photoCount => _photoUrls.length;

  // ✅ 動態建立圖片 Widget
  Widget getPhoto(int index) {
    if (index < 0 || index >= _photoUrls.length) {
      return Container(color: Colors.grey[900]);
    }

    final url = imageUrlFor(_photoUrls[index], ImageUsage.homeCover);
    return PortfolioImage(
      url: url,
      priority: true,
      fit: BoxFit.cover,
      alt: 'Lighting design portfolio',
    );
  }

  Future<void> loadPhotos(String csvUrl, BuildContext context) async {
    _isLoading = true;
    _errorMessage = null;

    Object? lastError;
    for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
      try {
        final response = await http
            .get(Uri.parse(csvUrl))
            .timeout(_requestTimeout);
        if (response.statusCode != 200) {
          throw Exception('HTTP ${response.statusCode}');
        }

        final rows = const CsvToListConverter().convert(response.body);
        final photoUrls = rows
            .where((row) => row.isNotEmpty)
            .map((row) => row.first.toString().trim())
            .where((url) => url.isNotEmpty)
            .toList();
        if (photoUrls.isEmpty) {
          throw const FormatException('The cover CSV contains no image URLs.');
        }

        if (_isDisposed) return;
        _photoUrls = photoUrls;
        _isLoading = false;
        notifyListeners();
        return;
      } catch (error) {
        lastError = error;
        debugPrint('Cover load attempt $attempt/$_maxAttempts failed: $error');
        if (attempt < _maxAttempts) {
          await Future<void>.delayed(Duration(seconds: attempt * 2));
        }
      }
    }

    if (_isDisposed) return;
    _isLoading = false;
    _errorMessage = 'Cover photos are temporarily unavailable.';
    debugPrint(
      'Cover loading stopped after $_maxAttempts attempts: $lastError',
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _photoUrls.clear();
    super.dispose();
  }
}
