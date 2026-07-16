import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

Archive decodeTestArchive(List<int> bytes) => ZipDecoder().decodeBytes(bytes);

List<int> encodeStoredTestArchive(Archive archive) {
  for (final file in archive) {
    file.compress = false;
  }
  return ZipEncoder().encode(archive, level: 0)!;
}

Map<String, List<int>> extractTestEntries(List<int> bytes) {
  final archive = decodeTestArchive(bytes);
  return <String, List<int>>{
    for (final file in archive)
      file.name: List<int>.from(file.content as List<int>),
  };
}

String testSha256(List<int> bytes) => sha256.convert(bytes).toString();

final class TestZipEntryOffsets {
  const TestZipEntryOffsets({
    required this.localHeader,
    required this.localData,
    required this.centralHeader,
  });

  final int localHeader;
  final int localData;
  final int centralHeader;
}

TestZipEntryOffsets locateTestZipEntry(List<int> bytes, String name) {
  final metadata = _readCentralDirectory(bytes);
  for (final entry in metadata.entries) {
    if (entry.name == name) {
      return TestZipEntryOffsets(
        localHeader: entry.localOffset,
        localData: entry.localDataOffset(bytes),
        centralHeader: entry.centralOffset,
      );
    }
  }
  throw StateError('ZIP entry not found: $name');
}

/// A small independent reader for the STORE-only C11 ZIP profile.
///
/// It does not use [ZipDecoder], so writer tests independently verify the
/// standard local header, central directory, sizes and CRC.
Set<String> independentlyReadStoredTestZip(List<int> bytes) {
  final metadata = _readCentralDirectory(bytes);
  final names = <String>{};
  for (final entry in metadata.entries) {
    if (!names.add(entry.name)) {
      throw FormatException('Duplicate entry: ${entry.name}');
    }
    if (entry.flags & 0x1 != 0 || entry.method != 0) {
      throw FormatException('Unsupported entry: ${entry.name}');
    }
    final local = entry.localOffset;
    _requireRange(bytes, local, 30);
    if (_u32(bytes, local) != 0x04034b50) {
      throw FormatException('Invalid local header: ${entry.name}');
    }
    final localFlags = _u16(bytes, local + 6);
    final localMethod = _u16(bytes, local + 8);
    final localCrc = _u32(bytes, local + 14);
    final localCompressed = _u32(bytes, local + 18);
    final localUncompressed = _u32(bytes, local + 22);
    final nameLength = _u16(bytes, local + 26);
    final extraLength = _u16(bytes, local + 28);
    _requireRange(bytes, local + 30, nameLength + extraLength);
    final localName = utf8.decode(
      bytes.sublist(local + 30, local + 30 + nameLength),
    );
    if (localName != entry.name ||
        localFlags != entry.flags ||
        localMethod != entry.method ||
        localCrc != entry.crc ||
        localCompressed != entry.compressedSize ||
        localUncompressed != entry.uncompressedSize) {
      throw FormatException('Local/central mismatch: ${entry.name}');
    }
    final dataOffset = local + 30 + nameLength + extraLength;
    _requireRange(bytes, dataOffset, entry.compressedSize);
    final content = bytes.sublist(
      dataOffset,
      dataOffset + entry.compressedSize,
    );
    if (getCrc32(content) != entry.crc) {
      throw FormatException('CRC mismatch: ${entry.name}');
    }
  }
  return names;
}

_CentralDirectory _readCentralDirectory(List<int> bytes) {
  var eocd = -1;
  for (var index = bytes.length - 22; index >= 0; index--) {
    if (_u32(bytes, index) == 0x06054b50) {
      eocd = index;
      break;
    }
  }
  if (eocd < 0) throw const FormatException('EOCD not found');
  _requireRange(bytes, eocd, 22);
  final entryCount = _u16(bytes, eocd + 10);
  final centralSize = _u32(bytes, eocd + 12);
  final centralOffset = _u32(bytes, eocd + 16);
  final commentLength = _u16(bytes, eocd + 20);
  _requireRange(bytes, eocd + 22, commentLength);
  _requireRange(bytes, centralOffset, centralSize);

  final entries = <_CentralEntry>[];
  var offset = centralOffset;
  for (var index = 0; index < entryCount; index++) {
    _requireRange(bytes, offset, 46);
    if (_u32(bytes, offset) != 0x02014b50) {
      throw const FormatException('Invalid central header');
    }
    final nameLength = _u16(bytes, offset + 28);
    final extraLength = _u16(bytes, offset + 30);
    final commentLength = _u16(bytes, offset + 32);
    final recordLength = 46 + nameLength + extraLength + commentLength;
    _requireRange(bytes, offset, recordLength);
    final name = utf8.decode(
      bytes.sublist(offset + 46, offset + 46 + nameLength),
    );
    entries.add(
      _CentralEntry(
        name: name,
        centralOffset: offset,
        localOffset: _u32(bytes, offset + 42),
        flags: _u16(bytes, offset + 8),
        method: _u16(bytes, offset + 10),
        crc: _u32(bytes, offset + 16),
        compressedSize: _u32(bytes, offset + 20),
        uncompressedSize: _u32(bytes, offset + 24),
      ),
    );
    offset += recordLength;
  }
  if (offset != centralOffset + centralSize) {
    throw const FormatException('Central directory size mismatch');
  }
  return _CentralDirectory(entries);
}

final class _CentralDirectory {
  const _CentralDirectory(this.entries);

  final List<_CentralEntry> entries;
}

final class _CentralEntry {
  const _CentralEntry({
    required this.name,
    required this.centralOffset,
    required this.localOffset,
    required this.flags,
    required this.method,
    required this.crc,
    required this.compressedSize,
    required this.uncompressedSize,
  });

  final String name;
  final int centralOffset;
  final int localOffset;
  final int flags;
  final int method;
  final int crc;
  final int compressedSize;
  final int uncompressedSize;

  int localDataOffset(List<int> bytes) {
    _requireRange(bytes, localOffset, 30);
    return localOffset +
        30 +
        _u16(bytes, localOffset + 26) +
        _u16(bytes, localOffset + 28);
  }
}

int _u16(List<int> bytes, int offset) {
  _requireRange(bytes, offset, 2);
  return bytes[offset] | (bytes[offset + 1] << 8);
}

int _u32(List<int> bytes, int offset) {
  _requireRange(bytes, offset, 4);
  return bytes[offset] |
      (bytes[offset + 1] << 8) |
      (bytes[offset + 2] << 16) |
      (bytes[offset + 3] << 24);
}

void _requireRange(List<int> bytes, int offset, int length) {
  if (offset < 0 || length < 0 || offset > bytes.length - length) {
    throw const FormatException('Truncated ZIP');
  }
}
