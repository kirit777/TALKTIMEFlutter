import 'dart:convert';
import 'dart:io';

class ClockWallpaperItem {
  const ClockWallpaperItem({
    required this.id,
    required this.title,
    required this.author,
    required this.thumbnailUrl,
    required this.fullImageUrl,
  });

  final String id;
  final String title;
  final String author;
  final String thumbnailUrl;
  final String fullImageUrl;
}

abstract class WallpaperRepository {
  List<ClockWallpaperItem> curatedPresets();
  Future<List<ClockWallpaperItem>> fetchFreeWallpapers({int page = 1});
}

/// Fetches high-resolution background photos from the free, zero-API-key
/// Picsum Photos public API (`picsum.photos`), with instant offline presets.
class PicsumWallpaperService implements WallpaperRepository {
  const PicsumWallpaperService();

  static const List<ClockWallpaperItem> _curatedPresets = [
    ClockWallpaperItem(
      id: '1015',
      title: 'Fjord Horizon',
      author: 'Alexey Topolyanskiy',
      thumbnailUrl: 'https://picsum.photos/id/1015/400/600',
      fullImageUrl: 'https://picsum.photos/id/1015/1080/1920',
    ),
    ClockWallpaperItem(
      id: '1018',
      title: 'Highland Ridge',
      author: 'Andrew Ridley',
      thumbnailUrl: 'https://picsum.photos/id/1018/400/600',
      fullImageUrl: 'https://picsum.photos/id/1018/1080/1920',
    ),
    ClockWallpaperItem(
      id: '1022',
      title: 'Aurora Night Sky',
      author: 'Vashishtha Jogi',
      thumbnailUrl: 'https://picsum.photos/id/1022/400/600',
      fullImageUrl: 'https://picsum.photos/id/1022/1080/1920',
    ),
    ClockWallpaperItem(
      id: '1036',
      title: 'Alpine Twilight',
      author: 'Wolfgang Lutz',
      thumbnailUrl: 'https://picsum.photos/id/1036/400/600',
      fullImageUrl: 'https://picsum.photos/id/1036/1080/1920',
    ),
    ClockWallpaperItem(
      id: '1043',
      title: 'Misty Valley',
      author: 'Christian Joudrey',
      thumbnailUrl: 'https://picsum.photos/id/1043/400/600',
      fullImageUrl: 'https://picsum.photos/id/1043/1080/1920',
    ),
    ClockWallpaperItem(
      id: '1053',
      title: 'Deep Ocean Mist',
      author: 'Anna Demianenko',
      thumbnailUrl: 'https://picsum.photos/id/1053/400/600',
      fullImageUrl: 'https://picsum.photos/id/1053/1080/1920',
    ),
  ];

  @override
  List<ClockWallpaperItem> curatedPresets() => _curatedPresets;

  @override
  Future<List<ClockWallpaperItem>> fetchFreeWallpapers({int page = 1}) async {
    final HttpClient client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 6);
    try {
      final Uri uri = Uri.parse(
        'https://picsum.photos/v2/list?page=$page&limit=12',
      );
      final HttpClientRequest request = await client.getUrl(uri);
      final HttpClientResponse response = await request.close();
      if (response.statusCode != 200) {
        return _curatedPresets;
      }
      final String body = await response.transform(utf8.decoder).join();
      final dynamic decoded = jsonDecode(body);
      if (decoded is! List) {
        return _curatedPresets;
      }

      final List<ClockWallpaperItem> items = [];
      for (final dynamic entry in decoded) {
        if (entry is Map<String, dynamic>) {
          final String id = (entry['id'] ?? '').toString();
          final String author = (entry['author'] ?? 'Photographer').toString();
          if (id.isNotEmpty) {
            items.add(
              ClockWallpaperItem(
                id: id,
                title: 'Scenic #$id',
                author: author,
                thumbnailUrl: 'https://picsum.photos/id/$id/400/600',
                fullImageUrl: 'https://picsum.photos/id/$id/1080/1920',
              ),
            );
          }
        }
      }
      return items.isEmpty ? _curatedPresets : items;
    } catch (_) {
      return _curatedPresets;
    } finally {
      client.close(force: true);
    }
  }
}