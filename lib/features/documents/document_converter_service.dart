import 'dart:io';

/// Phase 1 contract. Every method redacts BEFORE persisting or returning content,
/// and flags (never auto-accepts) extractions below [minConfidence].
abstract class DocumentConverterService {
  static const double minConfidence = 0.70;

  Future<File> convertImageToMarkdown(File image);
  Future<File> convertPdfToMarkdown(File pdf);
  Future<File> convertTabularToCsv(File xlsxOrCsv);
  Future<File> mergeMarkdown(List<File> files, String outputName);
  Future<File> mergeCsv(List<File> files, String outputName);
}
