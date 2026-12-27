/// The CRC-32 checksum of [bytes], as used by ZIP and PNG files.
///
/// It finds damage. It is no protection against someone changing a save on
/// purpose, and a game played alone needs none.
int crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    crc = _table[(crc ^ byte) & 0xFF] ^ (crc >> 8);
  }
  return crc ^ 0xFFFFFFFF;
}

final List<int> _table = List.generate(256, (index) {
  var value = index;
  for (var bit = 0; bit < 8; bit++) {
    value = value.isOdd ? 0xEDB88320 ^ (value >> 1) : value >> 1;
  }
  return value;
});
