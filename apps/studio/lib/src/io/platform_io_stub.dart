import 'platform_io.dart';

StudioIo createStudioIo() => _UnsupportedIo();

class _UnsupportedIo implements StudioIo {
  @override
  Future<List<PickedFile>> pickFiles({
    required List<String> extensions,
    bool multiple = false,
  }) async => const [];

  @override
  Future<String> export(ExportBundle bundle) =>
      throw UnsupportedError('File export needs the web build.');
}
