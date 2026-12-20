import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:farmfleet/core/config/app_config.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

enum AppImageSource {
  gallery,
  camera,
}

enum ImageErrorCode {
  offline,
  permissionDenied,
  timeout,
  compressFailed,
  uploadFailed,
}

class ImageServiceException implements Exception {
  const ImageServiceException(this.code, {this.cause});

  final ImageErrorCode code;
  final Object? cause;

  String localize(AppLocalizations l10n) {
    return switch (code) {
      ImageErrorCode.offline => l10n.offlinePhotoUploadBlocked,
      ImageErrorCode.permissionDenied => l10n.imageErrorPermission,
      ImageErrorCode.timeout => l10n.imageErrorTimeout,
      ImageErrorCode.compressFailed => l10n.imageErrorCompress,
      ImageErrorCode.uploadFailed => l10n.imageErrorUpload,
    };
  }

  @override
  String toString() => 'ImageServiceException(${code.name})';
}

typedef ImageBytesCompressor = Future<Uint8List> Function(
  Uint8List bytes, {
  required int minWidth,
  required int minHeight,
  required int quality,
});

final imageServiceProvider = Provider<ImageService>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return ImageService(httpClient: client);
});

class ImageService {
  ImageService({
    ImagePicker? picker,
    http.Client? httpClient,
    String cloudName = AppConfig.cloudinaryCloudName,
    String uploadPreset = AppConfig.cloudinaryUploadPreset,
    Duration uploadTimeout = const Duration(seconds: 30),
    ImageBytesCompressor? compressor,
  }) : _picker = picker ?? ImagePicker(),
       _httpClient = httpClient ?? http.Client(),
       _cloudName = cloudName,
       _uploadPreset = uploadPreset,
       _uploadTimeout = uploadTimeout,
       _compressor = compressor ?? _defaultCompressor;

  static const String equipmentFolder = 'farmfleet/equipment';
  static const int maxLongestEdgePx = 1080;
  static const int initialQuality = 70;
  static const int targetBytes = 150 * 1024;
  static const int maxBytesThreshold = 200 * 1024;
  static const List<int> _fallbackQualities = <int>[52, 36, 22];

  final ImagePicker _picker;
  final http.Client _httpClient;
  final String _cloudName;
  final String _uploadPreset;
  final Duration _uploadTimeout;
  final ImageBytesCompressor _compressor;

  static Future<Uint8List> _defaultCompressor(
    Uint8List bytes, {
    required int minWidth,
    required int minHeight,
    required int quality,
  }) {
    return FlutterImageCompress.compressWithList(
      bytes,
      minWidth: minWidth,
      minHeight: minHeight,
      quality: quality,
      format: CompressFormat.jpeg,
    );
  }

  /// Maps any [error] thrown by [ImageService] to a localized user-facing string.
  static String localizeError(Object error, AppLocalizations l10n) {
    if (error is ImageServiceException) {
      return error.localize(l10n);
    }
    if (error is TimeoutException) {
      return l10n.imageErrorTimeout;
    }
    if (error is SocketException) {
      return l10n.offlinePhotoUploadBlocked;
    }
    return l10n.imageErrorUpload;
  }

  /// Picks an image from [source] and compresses it to at most 1080px longest
  /// edge at initial quality 70 (target ~150KB), re-compressing at lower
  /// qualities if the output remains above 200KB.
  ///
  /// Returns `null` if the user cancels the picker.
  Future<File?> pickAndCompress(AppImageSource source) async {
    final pickerSource = switch (source) {
      AppImageSource.gallery => ImageSource.gallery,
      AppImageSource.camera => ImageSource.camera,
    };

    final XFile? picked;
    try {
      picked = await _picker.pickImage(
        source: pickerSource,
        maxWidth: maxLongestEdgePx.toDouble(),
        maxHeight: maxLongestEdgePx.toDouble(),
      );
    } on PlatformException catch (e) {
      final codeLower = e.code.toLowerCase();
      if (codeLower.contains('denied') ||
          codeLower.contains('permission') ||
          codeLower.contains('access')) {
        throw ImageServiceException(ImageErrorCode.permissionDenied, cause: e);
      }
      throw ImageServiceException(ImageErrorCode.compressFailed, cause: e);
    } catch (e) {
      throw ImageServiceException(ImageErrorCode.compressFailed, cause: e);
    }

    if (picked == null) {
      return null;
    }

    try {
      final rawBytes = await picked.readAsBytes();
      if (rawBytes.isEmpty) {
        throw const ImageServiceException(ImageErrorCode.compressFailed);
      }

      final (int targetW, int targetH) = await _computeTargetDimensions(
        rawBytes,
      );

      var compressed = await _compressor(
        rawBytes,
        minWidth: targetW,
        minHeight: targetH,
        quality: initialQuality,
      );

      if (compressed.length > maxBytesThreshold) {
        for (final nextQuality in _fallbackQualities) {
          compressed = await _compressor(
            rawBytes,
            minWidth: targetW,
            minHeight: targetH,
            quality: nextQuality,
          );
          if (compressed.length <= maxBytesThreshold) {
            break;
          }
        }
      }

      final tempFile = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}'
        'farmfleet_img_${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      await tempFile.writeAsBytes(compressed, flush: true);
      return tempFile;
    } on ImageServiceException {
      rethrow;
    } catch (e) {
      throw ImageServiceException(ImageErrorCode.compressFailed, cause: e);
    }
  }

  Future<(int, int)> _computeTargetDimensions(Uint8List bytes) async {
    ui.ImmutableBuffer? buffer;
    ui.ImageDescriptor? descriptor;
    try {
      buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      final origW = descriptor.width;
      final origH = descriptor.height;
      final longest = math.max(origW, origH);
      if (longest <= 0) {
        return (maxLongestEdgePx, maxLongestEdgePx);
      }
      final scale = longest > maxLongestEdgePx
          ? maxLongestEdgePx / longest
          : 1.0;
      final targetW = math.max(1, (origW * scale).round());
      final targetH = math.max(1, (origH * scale).round());
      return (targetW, targetH);
    } catch (_) {
      return (maxLongestEdgePx, maxLongestEdgePx);
    } finally {
      descriptor?.dispose();
      buffer?.dispose();
    }
  }

  /// Uploads [file] via unsigned multipart POST to Cloudinary and returns its
  /// `secure_url`. Reports progress (`0.0..1.0`), enforces a 30s timeout, and
  /// retries once on transient failures.
  Future<String> uploadToCloudinary(
    File file, {
    String folder = equipmentFolder,
    ValueChanged<double>? onProgress,
  }) async {
    final Uint8List bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (e) {
      throw ImageServiceException(ImageErrorCode.compressFailed, cause: e);
    }
    if (bytes.isEmpty) {
      throw const ImageServiceException(ImageErrorCode.compressFailed);
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );

    ImageServiceException? lastError;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        onProgress?.call(0.02);
        final request = _ProgressMultipartRequest(
          'POST',
          uri,
          onProgress: (sent, total) {
            if (total > 0 && onProgress != null) {
              final ratio = (sent / total).clamp(0.02, 0.95);
              onProgress(ratio);
            }
          },
        );
        request.fields['upload_preset'] = _uploadPreset;
        request.fields['folder'] = folder;
        request.files.add(
          http.MultipartFile.fromBytes(
            'file',
            bytes,
            filename: 'equipment_photo.jpg',
          ),
        );

        final streamedResponse = await _httpClient
            .send(request)
            .timeout(_uploadTimeout);
        final bodyString = await streamedResponse.stream
            .bytesToString()
            .timeout(_uploadTimeout);

        if (streamedResponse.statusCode >= 200 &&
            streamedResponse.statusCode < 300) {
          final decoded = jsonDecode(bodyString);
          final secureUrl = decoded is Map
              ? (decoded['secure_url'] as String?)?.trim()
              : null;
          if (secureUrl != null && secureUrl.isNotEmpty) {
            onProgress?.call(1.0);
            return secureUrl;
          }
          throw const ImageServiceException(ImageErrorCode.uploadFailed);
        }

        lastError = const ImageServiceException(ImageErrorCode.uploadFailed);
      } on TimeoutException catch (e) {
        lastError = ImageServiceException(ImageErrorCode.timeout, cause: e);
      } on SocketException catch (e) {
        lastError = ImageServiceException(ImageErrorCode.offline, cause: e);
      } on http.ClientException catch (e) {
        lastError = ImageServiceException(ImageErrorCode.uploadFailed, cause: e);
      } on FormatException catch (e) {
        lastError = ImageServiceException(ImageErrorCode.uploadFailed, cause: e);
      } on ImageServiceException catch (e) {
        lastError = e;
      }
    }

    throw lastError ?? const ImageServiceException(ImageErrorCode.uploadFailed);
  }
}

class _ProgressMultipartRequest extends http.MultipartRequest {
  _ProgressMultipartRequest(
    super.method,
    super.url, {
    this.onProgress,
  });

  final void Function(int bytesSent, int totalBytes)? onProgress;

  @override
  http.ByteStream finalize() {
    final byteStream = super.finalize();
    final callback = onProgress;
    if (callback == null) {
      return byteStream;
    }
    final total = contentLength;
    var sent = 0;
    final transformer = StreamTransformer<List<int>, List<int>>.fromHandlers(
      handleData: (data, sink) {
        sent += data.length;
        callback(sent, total);
        sink.add(data);
      },
    );
    return http.ByteStream(byteStream.transform(transformer));
  }
}
