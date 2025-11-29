import 'package:flutter/foundation.dart';
import '../models/url_model.dart';
import '../services/url_service.dart';

class UrlProvider with ChangeNotifier {
  final UrlService _urlService = UrlService();

  List<UrlModel> _urls = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<UrlModel> get urls => _urls;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Get total clicks across all URLs
  int get totalClicks => _urls.fold(0, (sum, url) => sum + url.clicks);

  // Get most clicked URL
  UrlModel? get mostClickedUrl {
    if (_urls.isEmpty) return null;
    return _urls.reduce((a, b) => a.clicks > b.clicks ? a : b);
  }

  // Fetch all URLs
  Future<void> fetchUrls() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _urls = await _urlService.getUrls();
      // Sort by creation date (newest first)
      _urls.sort((a, b) {
        if (a.createdAt == null) return 1;
        if (b.createdAt == null) return -1;
        return b.createdAt!.compareTo(a.createdAt!);
      });
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Shorten a new URL
  Future<bool> shortenUrl(String url) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _urlService.shortenUrl(url);
      await fetchUrls(); // Refresh list to get the new URL
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Validate URL
  bool isValidUrl(String url) {
    return _urlService.isValidUrl(url);
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear all URLs (for logout)
  void clear() {
    _urls = [];
    _errorMessage = null;
    notifyListeners();
  }
}
