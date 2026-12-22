import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

/// Kiểm định đồng bộ cấu trúc giữa ảnh chuẩn macOS (`test/app/goldens/*.png`)
/// và Linux CI (`test/app/goldens/linux/*.png`) để ngăn tái diễn lỗi P0-01
/// (cập nhật golden cục bộ trên macOS nhưng bỏ sót bản Linux FreeType trên CI).
///
/// NOTE: `matchesGoldenFile` vẫn giữ ngưỡng tuyệt đối 0.00% (0 px) trên từng hệ điều hành.
/// Bài test này chạy trong mọi lượt `flutter test` để đảm bảo mỗi cặp macOS/Linux
/// có cùng kích thước khung hình và chỉ khác biệt subpixel khử răng cưa phông chữ
/// (CoreText vs FreeType <= 3% điểm ảnh lệch kênh > 48), bắt ngay mọi lệch bố cục/màu sắc.
void main() {
  test('Mọi ảnh golden macOS và Linux CI đều đồng bộ 1:1 về danh mục, kích thước và bố cục', () async {
    final macDir = Directory('test/app/goldens');
    final linuxDir = Directory('test/app/goldens/linux');

    expect(macDir.existsSync(), isTrue, reason: 'Thiếu thư mục test/app/goldens');
    expect(linuxDir.existsSync(), isTrue, reason: 'Thiếu thư mục test/app/goldens/linux');

    final macFiles =
        macDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.png'))
            .map((f) => f.uri.pathSegments.last)
            .toList()
          ..sort();
    final linuxFiles =
        linuxDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.png'))
            .map((f) => f.uri.pathSegments.last)
            .toList()
          ..sort();

    expect(macFiles, isNotEmpty);
    expect(
      linuxFiles,
      equals(macFiles),
      reason: 'Danh sách ảnh golden Linux CI lệch với macOS. Hãy cập nhật đồng bộ cả hai bộ ảnh.',
    );

    for (final fileName in macFiles) {
      final macImage = await _decodePng(File('test/app/goldens/$fileName'));
      final linuxImage = await _decodePng(File('test/app/goldens/linux/$fileName'));

      expect(
        (linuxImage.width, linuxImage.height),
        equals((macImage.width, macImage.height)),
        reason: 'Kích thước ảnh $fileName giữa Linux và macOS không khớp.',
      );

      final totalPixels = macImage.width * macImage.height;
      final macBytes = macImage.rgba;
      final linuxBytes = linuxImage.rgba;
      var anyDiffPixels = 0;
      var strongDiffPixels = 0;

      for (var offset = 0; offset < macBytes.length; offset += 4) {
        final dr = (macBytes[offset] - linuxBytes[offset]).abs();
        final dg = (macBytes[offset + 1] - linuxBytes[offset + 1]).abs();
        final db = (macBytes[offset + 2] - linuxBytes[offset + 2]).abs();
        final da = (macBytes[offset + 3] - linuxBytes[offset + 3]).abs();
        var maxDelta = dr;
        if (dg > maxDelta) maxDelta = dg;
        if (db > maxDelta) maxDelta = db;
        if (da > maxDelta) maxDelta = da;
        if (maxDelta > 0) {
          anyDiffPixels++;
          if (maxDelta > 48) {
            strongDiffPixels++;
          }
        }
      }

      final anyRatio = anyDiffPixels / totalPixels;
      final strongRatio = strongDiffPixels / totalPixels;

      expect(
        strongRatio,
        lessThanOrEqualTo(0.03),
        reason:
            'Ảnh test/app/goldens/linux/$fileName lệch bố cục/màu sắc ${(strongRatio * 100).toStringAsFixed(2)}% '
            '(vượt ngưỡng khử răng cưa CoreText/FreeType 3.00%).',
      );
      expect(
        anyRatio,
        lessThanOrEqualTo(0.08),
        reason:
            'Ảnh test/app/goldens/linux/$fileName có tổng điểm ảnh khác biệt ${(anyRatio * 100).toStringAsFixed(2)}% '
            '(vượt ngưỡng 8.00%).',
      );
    }
  });
}

typedef _DecodedRgba = ({int width, int height, List<int> rgba});

Future<_DecodedRgba> _decodePng(File file) async {
  final bytes = await file.readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  final image = frame.image;
  try {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (byteData == null) {
      fail('Không thể giải mã RGBA cho ${file.path}');
    }
    return (width: image.width, height: image.height, rgba: byteData.buffer.asUint8List());
  } finally {
    image.dispose();
    codec.dispose();
  }
}
