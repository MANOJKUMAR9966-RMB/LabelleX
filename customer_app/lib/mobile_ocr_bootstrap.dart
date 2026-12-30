import 'dart:io';

import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

typedef OcrBootstrapStatus = void Function(String status);

class MobileOcrBootstrap {
  MobileOcrBootstrap._();

  static const String _modelBaseUrl =
      'https://paddleocr.bj.bcebos.com/PP-OCRv2/lite/';

  static const String _modelArchiveName =
      'ch_PP-OCRv2.tar.gz';

  static const String _dictionaryBaseUrl =
      'https://paddleocr.bj.bcebos.com/dygraph_v2.0/lite/';

  static const String _dictionaryArchiveName =
      'ch_dict.tar.gz';

  static Future<MobileOcrModelPaths>? _sharedFuture;

  static Future<MobileOcrModelPaths> prepare({
    OcrBootstrapStatus? onStatus,
  }) {
    final Future<MobileOcrModelPaths>? existing =
        _sharedFuture;

    if (existing != null) {
      return existing;
    }

    final Future<MobileOcrModelPaths> future =
        _prepare(onStatus: onStatus);

    _sharedFuture = future;

    return future.catchError(
      (Object error, StackTrace stackTrace) {
        _sharedFuture = null;

        Error.throwWithStackTrace(
          error,
          stackTrace,
        );
      },
    );
  }

  static Future<MobileOcrModelPaths> _prepare({
    OcrBootstrapStatus? onStatus,
  }) async {
    final Directory supportDirectory =
        await getApplicationSupportDirectory();

    final Directory modelDirectory = Directory(
      '${supportDirectory.path}${Platform.pathSeparator}metify_ocr_models',
    );

    if (!modelDirectory.existsSync()) {
      modelDirectory.createSync(recursive: true);
    }

    final File detModel = File(
      '${modelDirectory.path}${Platform.pathSeparator}det_db.nb',
    );

    final File recModel = File(
      '${modelDirectory.path}${Platform.pathSeparator}rec_crnn.nb',
    );

    final File clsModel = File(
      '${modelDirectory.path}${Platform.pathSeparator}cls.nb',
    );

    final File dictionary = File(
      '${modelDirectory.path}${Platform.pathSeparator}ppocr_keys_v1.txt',
    );

    final bool modelsReady =
        detModel.existsSync() &&
        recModel.existsSync() &&
        clsModel.existsSync() &&
        dictionary.existsSync();

    if (modelsReady) {
      onStatus?.call(
        'Mobile OCR models are ready.',
      );

      return MobileOcrModelPaths(
        det: detModel.path,
        rec: recModel.path,
        cls: clsModel.path,
        dict: dictionary.path,
      );
    }

    onStatus?.call(
      'Downloading mobile OCR models...',
    );

    final Directory temporaryDirectory = Directory(
      '${modelDirectory.path}${Platform.pathSeparator}downloads',
    );

    if (!temporaryDirectory.existsSync()) {
      temporaryDirectory.createSync(recursive: true);
    }

    final File modelArchive = File(
      '${temporaryDirectory.path}${Platform.pathSeparator}$_modelArchiveName',
    );

    final File dictionaryArchive = File(
      '${temporaryDirectory.path}${Platform.pathSeparator}$_dictionaryArchiveName',
    );

    await _download(
      Uri.parse(
        '$_modelBaseUrl$_modelArchiveName',
      ),
      modelArchive,
      onStatus: onStatus,
      label: 'Downloading OCR model bundle',
    );

    await _download(
      Uri.parse(
        '$_dictionaryBaseUrl$_dictionaryArchiveName',
      ),
      dictionaryArchive,
      onStatus: onStatus,
      label: 'Downloading OCR dictionary',
    );

    onStatus?.call(
      'Extracting mobile OCR models...',
    );

    final List<int> modelGzipBytes =
        await modelArchive.readAsBytes();

    final List<int> modelTarBytes =
        GZipDecoder().decodeBytes(
      modelGzipBytes,
    );

    final Archive modelArchiveContents =
        TarDecoder().decodeBytes(
      modelTarBytes,
      storeData: true,
    );

    _extractRequiredFile(
      archive: modelArchiveContents,
      targetFileName: 'det_db.nb',
      outputFile: detModel,
    );

    _extractRequiredFile(
      archive: modelArchiveContents,
      targetFileName: 'rec_crnn.nb',
      outputFile: recModel,
    );

    _extractRequiredFile(
      archive: modelArchiveContents,
      targetFileName: 'cls.nb',
      outputFile: clsModel,
    );

    final List<int> dictionaryGzipBytes =
        await dictionaryArchive.readAsBytes();

    final List<int> dictionaryTarBytes =
        GZipDecoder().decodeBytes(
      dictionaryGzipBytes,
    );

    final Archive dictionaryArchiveContents =
        TarDecoder().decodeBytes(
      dictionaryTarBytes,
      storeData: true,
    );

    _extractRequiredFile(
      archive: dictionaryArchiveContents,
      targetFileName: 'ppocr_keys_v1.txt',
      outputFile: dictionary,
    );

    final bool extractionSucceeded =
        detModel.existsSync() &&
        recModel.existsSync() &&
        clsModel.existsSync() &&
        dictionary.existsSync();

    if (!extractionSucceeded) {
      throw StateError(
        'Mobile OCR model extraction did not produce all required files.',
      );
    }

    // The downloaded archives are only needed while preparing the
    // local model files.
    try {
      await modelArchive.delete();
    } catch (_) {}

    try {
      await dictionaryArchive.delete();
    } catch (_) {}

    try {
      await temporaryDirectory.delete(
        recursive: true,
      );
    } catch (_) {}

    onStatus?.call(
      'Mobile OCR models prepared successfully.',
    );

    return MobileOcrModelPaths(
      det: detModel.path,
      rec: recModel.path,
      cls: clsModel.path,
      dict: dictionary.path,
    );
  }

  static Future<void> _download(
    Uri uri,
    File destination, {
    required OcrBootstrapStatus? onStatus,
    required String label,
  }) async {
    onStatus?.call(label);

    final http.Response response =
        await http.get(uri);

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw HttpException(
        'Failed to download OCR resource '
        '${response.statusCode}: ${response.reasonPhrase ?? 'Unknown error'}',
        uri: uri,
      );
    }

    if (response.bodyBytes.isEmpty) {
      throw StateError(
        'Downloaded OCR resource was empty.',
      );
    }

    await destination.writeAsBytes(
      response.bodyBytes,
      flush: true,
    );
  }

  static void _extractRequiredFile({
    required Archive archive,
    required String targetFileName,
    required File outputFile,
  }) {
    ArchiveFile? match;

    for (final ArchiveFile entry in archive) {
      if (!entry.isFile) {
        continue;
      }

      final String normalized =
          entry.name.replaceAll('\\', '/');

      final String basename =
          normalized.split('/').last;

      if (basename == targetFileName) {
        match = entry;
        break;
      }
    }

    if (match == null) {
      throw StateError(
        'OCR archive does not contain required file: $targetFileName',
      );
    }

    final List<int>? bytes =
        match.readBytes();

    if (bytes == null || bytes.isEmpty) {
      throw StateError(
        'OCR model file is empty: $targetFileName',
      );
    }

    outputFile.parent.createSync(
      recursive: true,
    );

    outputFile.writeAsBytesSync(
      bytes,
      flush: true,
    );
  }
}

class MobileOcrModelPaths {
  const MobileOcrModelPaths({
    required this.det,
    required this.rec,
    required this.cls,
    required this.dict,
  });

  final String det;
  final String rec;
  final String cls;
  final String dict;
}