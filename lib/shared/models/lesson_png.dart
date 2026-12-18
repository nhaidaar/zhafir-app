import 'dart:convert';
import 'dart:typed_data';

const lessonPngPrefix = 'data:image/png;base64,';

Uint8List lessonPngBytes(String value) {
  if (!value.startsWith(lessonPngPrefix) ||
      value.length > lessonPngPrefix.length + 349528) {
    throw const FormatException('Invalid lesson PNG');
  }
  final bytes = base64.decode(value.substring(lessonPngPrefix.length));
  final header = ByteData.sublistView(bytes);
  if (bytes.length < 33 ||
      bytes.length > 256 * 1024 ||
      header.getUint32(0) != 0x89504e47 ||
      header.getUint32(4) != 0x0d0a1a0a ||
      header.getUint32(12) != 0x49484452 ||
      header.getUint32(16) == 0 ||
      header.getUint32(16) > 1024 ||
      header.getUint32(20) == 0 ||
      header.getUint32(20) > 1024) {
    throw const FormatException('Invalid lesson PNG');
  }
  return bytes;
}
