/// Secure ZIP and atomic file storage for C11 backups.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';

import 'backup_exception.dart';

typedef BackupRename = Future<File> Function(File source, String destination);
typedef BackupTemporaryDirectoryFactory =
    Future<Directory> Function(String prefix);

class BackupStorage {
  BackupStorage({
    bool? isWindows,
    BackupRename? rename,
    BackupTemporaryDirectoryFactory? temporaryDirectoryFactory,
    int? streamEntryLimitBytes,
    int? streamTotalLimitBytes,
  }) : _streamEntryLimitBytes = streamEntryLimitBytes ?? maxEntryBytes,
       _streamTotalLimitBytes = streamTotalLimitBytes ?? maxTotalExtractedBytes,
       _isWindows = isWindows ?? Platform.isWindows,
       _rename = rename ?? _defaultRename,
       _temporaryDirectoryFactory =
           temporaryDirectoryFactory ?? _defaultTemporaryDirectoryFactory;

  static const int ioChunkBytes = 64 * 1024;
  static const int maxWorkingMemoryBytes = 8 * 1024 * 1024;
  static const int maxNdjsonRowBytes = 4 * 1024 * 1024;
  static const int maxRestoreBatchBytes = 4 * 1024 * 1024;
  static const int maxArchiveBytes = 512 * 1024 * 1024;
  static const int maxEntryBytes = 256 * 1024 * 1024;
  static const int maxTotalExtractedBytes = 512 * 1024 * 1024;
  static const int maxEntries = 32;

  final bool _isWindows;
  final BackupRename _rename;
  final int _streamEntryLimitBytes;
  final BackupTemporaryDirectoryFactory _temporaryDirectoryFactory;
  final int _streamTotalLimitBytes;

  static Future<File> _defaultRename(File source, String destination) =>
      source.rename(destination);

  static Future<Directory> _defaultTemporaryDirectoryFactory(String prefix) =>
      Directory.systemTemp.createTemp(prefix);

  Future<Directory> createTemporaryDirectory(String prefix) =>
      _temporaryDirectoryFactory(prefix);

  /// Maximum uncompressed size accepted for one entry in both directions.
  int get entryLimitBytes => _streamEntryLimitBytes;

  static Future<String> sha256OfFile(File file) async =>
      (await sha256.bind(file.openRead()).first).toString();

  /// Writes staged files as STORE entries without materializing an Archive or
  /// the resulting ZIP in memory, then atomically installs the completed file.
  Future<void> writeStagedBackupAtomic({
    required String targetPath,
    required Map<String, File> entries,
  }) async {
    final target = File(targetPath);
    final parent = target.parent;
    if (!await parent.exists()) {
      throw FileSystemException('Backup directory does not exist', parent.path);
    }
    if (entries.length > maxEntries) {
      throw const BackupArchiveException('Archive contains too many entries');
    }
    var uncompressedTotal = 0;
    for (final entry in entries.entries) {
      _validateEntryPath(entry.key);
      final size = await entry.value.length();
      if (size > _streamEntryLimitBytes) {
        throw BackupArchiveException(
          'Backup entry exceeds limit: ${entry.key}',
        );
      }
      uncompressedTotal += size;
      if (uncompressedTotal > _streamTotalLimitBytes) {
        throw const BackupArchiveException(
          'Archive exceeds uncompressed size limit',
        );
      }
    }

    final suffix = _uniqueSuffix();
    final prepared = File('$targetPath.ziptmp.$suffix');
    final encoder = ZipFileEncoder();
    var encoderOpen = false;
    try {
      encoder.create(prepared.path, level: ZipFileEncoder.STORE);
      encoderOpen = true;
      for (final entry in entries.entries) {
        await encoder.addFile(entry.value, entry.key, ZipFileEncoder.STORE);
      }
      await encoder.close();
      encoderOpen = false;
      if (await prepared.length() > maxArchiveBytes) {
        throw const BackupArchiveException('Archive exceeds size limit');
      }
      await _replacePrepared(targetPath: targetPath, prepared: prepared);
    } finally {
      if (encoderOpen) {
        try {
          await encoder.close();
        } catch (_) {}
      }
      try {
        if (await prepared.exists()) await prepared.delete();
      } catch (_) {}
    }
  }

  /// Streams every uncompressed STORE entry into a controlled temporary
  /// directory. Limits are enforced against bytes actually read, not ZIP
  /// metadata. No archive entry path is used as a filesystem path.
  Future<StagedBackup> stageBackup(String path) async {
    final source = File(path);
    if (!await source.exists()) {
      throw FileSystemException('Backup file not found', path);
    }
    if (await source.length() > maxArchiveBytes) {
      throw const BackupArchiveException('Archive exceeds size limit');
    }

    final input = InputFileStream(path);
    final staging = await createTemporaryDirectory('legado_restore_');
    RandomAccessFile? localInput;
    try {
      localInput = await source.open();
      final directory = ZipDirectory.read(input);
      if (directory.fileHeaders.length > maxEntries) {
        throw const BackupArchiveException('Archive contains too many entries');
      }
      final files = <String, StagedBackupFile>{};
      final caseFoldedNames = <String>{};
      var actualTotal = 0;
      var index = 0;
      for (final header in directory.fileHeaders) {
        final name = header.filename;
        _validateEntryPath(name);
        if (!caseFoldedNames.add(name.toLowerCase())) {
          throw BackupArchiveException('Duplicate ZIP entry: $name');
        }
        _validateRegularStoredEntry(header);
        await _validateLocalHeader(localInput, header);
        final staged = File('${staging.path}/entry_${index++}');
        final sink = staged.openWrite();
        final digestSink = _DigestSink();
        final digestInput = sha256.startChunkedConversion(digestSink);
        var actualEntry = 0;
        var crc = 0;
        final raw = header.file!.rawContent!;
        try {
          while (!raw.isEOS) {
            final remaining = raw.length;
            if (remaining <= 0) break;
            var count = remaining < ioChunkBytes ? remaining : ioChunkBytes;
            final entryProbeBytes = _streamEntryLimitBytes - actualEntry + 1;
            final totalProbeBytes = _streamTotalLimitBytes - actualTotal + 1;
            if (count > entryProbeBytes) count = entryProbeBytes;
            if (count > totalProbeBytes) count = totalProbeBytes;
            final chunk = raw.readBytes(count).toUint8List();
            actualEntry += chunk.length;
            actualTotal += chunk.length;
            if (actualEntry > _streamEntryLimitBytes) {
              throw BackupArchiveException('ZIP entry exceeds limit: $name');
            }
            if (actualTotal > _streamTotalLimitBytes) {
              throw const BackupArchiveException(
                'Archive exceeds actual extracted size limit',
              );
            }
            crc = getCrc32(chunk, crc);
            digestInput.add(chunk);
            sink.add(chunk);
          }
          await sink.flush();
        } finally {
          await sink.close();
          digestInput.close();
        }
        if (actualEntry != header.compressedSize ||
            actualEntry != header.uncompressedSize) {
          throw BackupArchiveException(
            'ZIP entry size mismatch: $name '
            '($actualEntry != ${header.compressedSize}/${header.uncompressedSize})',
          );
        }
        if (crc != header.crc32) {
          throw BackupArchiveException(
            'ZIP entry CRC mismatch: $name ($crc != ${header.crc32})',
          );
        }
        files[name] = StagedBackupFile(
          file: staged,
          size: actualEntry,
          sha256: digestSink.value.toString(),
        );
      }
      return StagedBackup._(staging, Map.unmodifiable(files));
    } catch (_) {
      await staging.delete(recursive: true);
      rethrow;
    } finally {
      if (localInput != null) await localInput.close();
      await input.close();
    }
  }

  Future<void> _validateLocalHeader(
    RandomAccessFile input,
    ZipFileHeader central,
  ) async {
    final offset = central.localHeaderOffset;
    if (offset == null || offset < 0) {
      throw BackupArchiveException(
        'Invalid local header offset: ${central.filename}',
      );
    }
    await input.setPosition(offset);
    final fixed = await input.read(30);
    if (fixed.length != 30) {
      throw BackupArchiveException(
        'Truncated local ZIP header: ${central.filename}',
      );
    }
    final data = ByteData.sublistView(Uint8List.fromList(fixed));
    if (data.getUint32(0, Endian.little) != ZipFile.zipFileSignature) {
      throw BackupArchiveException(
        'Invalid local ZIP header: ${central.filename}',
      );
    }
    final flags = data.getUint16(6, Endian.little);
    final method = data.getUint16(8, Endian.little);
    final crc = data.getUint32(14, Endian.little);
    final compressed = data.getUint32(18, Endian.little);
    final uncompressed = data.getUint32(22, Endian.little);
    final filenameLength = data.getUint16(26, Endian.little);
    final extraLength = data.getUint16(28, Endian.little);
    final filenameBytes = await input.read(filenameLength);
    if (filenameBytes.length != filenameLength) {
      throw BackupArchiveException(
        'Truncated local ZIP filename: ${central.filename}',
      );
    }
    final expectedFilename = utf8.encode(central.filename);
    if (!_sameBytes(filenameBytes, expectedFilename) ||
        flags != central.generalPurposeBitFlag ||
        method != central.compressionMethod ||
        crc != central.crc32 ||
        compressed != central.compressedSize ||
        uncompressed != central.uncompressedSize) {
      throw BackupArchiveException(
        'Local and central ZIP headers differ: ${central.filename}',
      );
    }
    final fileLength = await input.length();
    final dataOffset = offset + 30 + filenameLength + extraLength;
    if (dataOffset < 0 ||
        dataOffset > fileLength ||
        compressed > fileLength - dataOffset) {
      throw BackupArchiveException('Truncated ZIP entry: ${central.filename}');
    }
  }

  static bool _sameBytes(List<int> left, List<int> right) {
    if (left.length != right.length) return false;
    for (var index = 0; index < left.length; index++) {
      if (left[index] != right[index]) return false;
    }
    return true;
  }

  void _validateRegularStoredEntry(ZipFileHeader header) {
    if (header.compressionMethod != ZipFile.zipCompressionStore ||
        header.file?.compressionMethod != ZipFile.zipCompressionStore ||
        (header.generalPurposeBitFlag & 0x1) != 0) {
      throw BackupArchiveException(
        'Only unencrypted STORE entries are allowed: ${header.filename}',
      );
    }
    final madeByUnix = header.versionMadeBy >> 8 == 3;
    final mode = (header.externalFileAttributes ?? 0) >> 16;
    final fileType = mode & 0xF000;
    if (header.filename.endsWith('/') ||
        (madeByUnix && fileType != 0 && fileType != 0x8000)) {
      throw BackupArchiveException(
        'Special ZIP entry is not allowed: ${header.filename}',
      );
    }
    final compressed = header.compressedSize;
    final uncompressed = header.uncompressedSize;
    if (compressed == null ||
        uncompressed == null ||
        compressed < 0 ||
        uncompressed < 0 ||
        compressed != uncompressed ||
        compressed > _streamEntryLimitBytes) {
      throw BackupArchiveException(
        'Invalid ZIP entry size: ${header.filename}',
      );
    }
  }

  static void _validateEntryPath(String path) {
    if (path.isEmpty ||
        path.contains('\u0000') ||
        path.startsWith('/') ||
        path.startsWith('\\') ||
        RegExp(r'^[A-Za-z]:').hasMatch(path) ||
        path.contains('\\')) {
      throw BackupArchiveException('Invalid ZIP entry path: $path');
    }
    final parts = path.split('/');
    if (parts.any((part) => part.isEmpty || part == '.' || part == '..')) {
      throw BackupArchiveException('Invalid ZIP entry path: $path');
    }
  }

  Future<void> _replacePrepared({
    required String targetPath,
    required File prepared,
  }) async {
    final target = File(targetPath);
    final suffix = _uniqueSuffix();
    final rollback = File('$targetPath.rollback.$suffix');
    var oldMoved = false;
    try {
      if (!await target.exists()) {
        await _rename(prepared, targetPath);
        return;
      }
      if (!_isWindows) {
        await _rename(prepared, targetPath);
        return;
      }
      await _rename(target, rollback.path);
      oldMoved = true;
      try {
        await _rename(prepared, targetPath);
      } catch (error) {
        try {
          await _rename(rollback, targetPath);
          oldMoved = false;
        } catch (rollbackError) {
          throw BackupAtomicReplaceException(
            'Replacement failed and old backup rollback failed',
            cause: error,
            rollbackCause: rollbackError,
          );
        }
        rethrow;
      }
      await rollback.delete();
      oldMoved = false;
    } finally {
      if (!oldMoved) {
        try {
          if (await rollback.exists()) await rollback.delete();
        } catch (_) {}
      }
    }
  }

  static String _uniqueSuffix() =>
      '${pid}_${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 32)}';
}

class StagedBackup {
  StagedBackup._(this.directory, this.files);

  final Directory directory;
  final Map<String, StagedBackupFile> files;

  Future<void> dispose() async {
    if (await directory.exists()) await directory.delete(recursive: true);
  }
}

class StagedBackupFile {
  const StagedBackupFile({
    required this.file,
    required this.size,
    required this.sha256,
  });

  final File file;
  final int size;
  final String sha256;
}

class _DigestSink implements Sink<Digest> {
  Digest? _value;

  Digest get value => _value ?? (throw StateError('Digest not completed'));

  @override
  void add(Digest data) => _value = data;

  @override
  void close() {}
}
