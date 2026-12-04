import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/dictionary_entry.dart';
import 'dictionary_api.dart';

typedef ShareInvoker = Future<ShareResult> Function(ShareParams params);
typedef TempDirectoryProvider = Future<Directory> Function();

class EntryShareService {
  const EntryShareService({
    http.Client? client,
    TempDirectoryProvider? tempDirectoryProvider,
    ShareInvoker? shareInvoker,
  })  : _client = client,
        _tempDirectoryProvider = tempDirectoryProvider,
        _shareInvoker = shareInvoker;

  final http.Client? _client;
  final TempDirectoryProvider? _tempDirectoryProvider;
  final ShareInvoker? _shareInvoker;

  static String buildShareText(
    DictionaryEntry entry, {
    Uri? audioUri,
    bool includeAudioLink = false,
  }) {
    final buffer = StringBuffer()
      ..writeln('${entry.word} (${entry.category.toLowerCase()})');

    final phonetic = entry.pronunciation?.trim();
    if (phonetic != null && phonetic.isNotEmpty) {
      buffer.writeln('Phonetic: $phonetic');
    }

    buffer.writeln('Meaning: ${entry.translation}');

    if (includeAudioLink && audioUri != null) {
      buffer.writeln('Audio: $audioUri');
    }

    buffer
      ..writeln()
      ..write('Shared from Amassoma Dictionary (ACDS)');

    return buffer.toString();
  }

  Future<ShareResult> shareEntry(
    DictionaryEntry entry,
    DictionaryApi api,
  ) async {
    final invokeShare = _shareInvoker ?? SharePlus.instance.share;
    final subject = '${entry.word} — Amassoma Dictionary';
    final rawAudio = entry.audioUrl?.trim();
    final audioUri =
        (rawAudio != null && rawAudio.isNotEmpty) ? api.audioUri(rawAudio) : null;

    if (audioUri != null) {
      final audioFile = await _downloadAudioToTempFile(entry, audioUri);
      if (audioFile != null) {
        return invokeShare(
          ShareParams(
            text: buildShareText(entry),
            subject: subject,
            files: [
              XFile(
                audioFile.path,
                mimeType: _mimeTypeForPath(audioFile.path),
              ),
            ],
          ),
        );
      }
    }

    return invokeShare(
      ShareParams(
        text: buildShareText(
          entry,
          audioUri: audioUri,
          includeAudioLink: audioUri != null,
        ),
        subject: subject,
      ),
    );
  }

  Future<File?> _downloadAudioToTempFile(
    DictionaryEntry entry,
    Uri audioUri,
  ) async {
    final client = _client ?? http.Client();
    try {
      final response =
          await client.get(audioUri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        return null;
      }

      final tempDir =
          await (_tempDirectoryProvider ?? getTemporaryDirectory)();
      final ext = _extractExtension(audioUri.path);
      final safeName = _sanitizeFileName(entry.word);
      final file = File('${tempDir.path}${Platform.pathSeparator}$safeName$ext');
      await file.writeAsBytes(response.bodyBytes, flush: true);
      return file;
    } catch (_) {
      return null;
    } finally {
      if (_client == null) client.close();
    }
  }

  static String _sanitizeFileName(String word) {
    final cleaned = word
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return cleaned.isEmpty ? 'amassoma_word' : cleaned;
  }

  static String _extractExtension(String path) {
    final lastDot = path.lastIndexOf('.');
    final lastSlash = path.lastIndexOf('/');
    if (lastDot > lastSlash && lastDot != -1) {
      final ext = path.substring(lastDot).toLowerCase();
      if (ext.length >= 2 && ext.length <= 6) {
        return ext;
      }
    }
    return '.mp3';
  }

  static String _mimeTypeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.wav')) return 'audio/wav';
    if (lower.endsWith('.m4a')) return 'audio/mp4';
    if (lower.endsWith('.ogg')) return 'audio/ogg';
    if (lower.endsWith('.aac')) return 'audio/aac';
    return 'audio/mpeg';
  }
}
