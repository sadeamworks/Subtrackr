// Run with: dart run tool/generate_icon.dart
// Generates a simple app icon PNG

import 'dart:io';
import 'dart:typed_data';
import 'dart:math';

// Creates a minimal 1024x1024 PNG with the SubTrackr brand color (#4E45E4)
// and a white "S" letter centered

void main() {
  final size = 1024;
  final pixels = Uint8List(size * size * 4); // RGBA

  // Brand colors
  final bgR = 0x4E, bgG = 0x45, bgB = 0xE4;

  // Fill background with brand color
  for (var i = 0; i < size * size; i++) {
    pixels[i * 4] = bgR;
    pixels[i * 4 + 1] = bgG;
    pixels[i * 4 + 2] = bgB;
    pixels[i * 4 + 3] = 255;
  }

  // Draw a simple white circle in the center
  final cx = size / 2, cy = size / 2;
  final radius = size * 0.35;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final dx = x - cx, dy = y - cy;
      final dist = sqrt(dx * dx + dy * dy);
      if (dist < radius) {
        // White circle with slight transparency
        pixels[(y * size + x) * 4] = 255;
        pixels[(y * size + x) * 4 + 1] = 255;
        pixels[(y * size + x) * 4 + 2] = 255;
        pixels[(y * size + x) * 4 + 3] = 40;
      }
    }
  }

  // Draw "S" shape using simple rectangle segments
  void fillRect(int x1, int y1, int x2, int y2) {
    for (var y = y1; y < y2 && y < size; y++) {
      for (var x = x1; x < x2 && x < size; x++) {
        if (x >= 0 && y >= 0) {
          pixels[(y * size + x) * 4] = 255;
          pixels[(y * size + x) * 4 + 1] = 255;
          pixels[(y * size + x) * 4 + 2] = 255;
          pixels[(y * size + x) * 4 + 3] = 255;
        }
      }
    }
  }

  // "S" composed of horizontal and vertical bars
  final t = 80; // thickness
  final left = 340, right = 684, top_ = 280, bottom_ = 744;
  final midY = (top_ + bottom_) ~/ 2;

  // Top horizontal bar
  fillRect(left, top_, right, top_ + t);
  // Left vertical (top half)
  fillRect(left, top_, left + t, midY + t ~/ 2);
  // Middle horizontal bar
  fillRect(left, midY - t ~/ 2, right, midY + t ~/ 2);
  // Right vertical (bottom half)
  fillRect(right - t, midY - t ~/ 2, right, bottom_);
  // Bottom horizontal bar
  fillRect(left, bottom_ - t, right, bottom_);

  // Encode as PNG
  final png = _encodePng(size, size, pixels);
  File('assets/icon/app_icon.png').writeAsBytesSync(png);
  print('Icon generated: assets/icon/app_icon.png');
}

// Minimal PNG encoder
Uint8List _encodePng(int width, int height, Uint8List rgba) {
  final raw = <int>[];
  for (var y = 0; y < height; y++) {
    raw.add(0); // filter: none
    for (var x = 0; x < width; x++) {
      final i = (y * width + x) * 4;
      raw.addAll([rgba[i], rgba[i + 1], rgba[i + 2], rgba[i + 3]]);
    }
  }

  final compressed = zlib.encode(raw);

  final out = BytesBuilder();

  // PNG signature
  out.add([137, 80, 78, 71, 13, 10, 26, 10]);

  void writeChunk(String type, List<int> data) {
    final typeBytes = type.codeUnits;
    final len = data.length;
    out.add(_uint32(len));
    out.add(typeBytes);
    out.add(data);
    final crc = _crc32([...typeBytes, ...data]);
    out.add(_uint32(crc));
  }

  // IHDR
  final ihdr = BytesBuilder();
  ihdr.add(_uint32(width));
  ihdr.add(_uint32(height));
  ihdr.add([8, 6, 0, 0, 0]); // 8-bit RGBA
  writeChunk('IHDR', ihdr.toBytes());

  // IDAT
  writeChunk('IDAT', compressed);

  // IEND
  writeChunk('IEND', []);

  return out.toBytes();
}

List<int> _uint32(int value) => [
      (value >> 24) & 0xFF,
      (value >> 16) & 0xFF,
      (value >> 8) & 0xFF,
      value & 0xFF,
    ];

int _crc32(List<int> data) {
  var crc = 0xFFFFFFFF;
  for (final byte in data) {
    crc ^= byte;
    for (var i = 0; i < 8; i++) {
      if (crc & 1 == 1) {
        crc = (crc >> 1) ^ 0xEDB88320;
      } else {
        crc >>= 1;
      }
    }
  }
  return crc ^ 0xFFFFFFFF;
}
