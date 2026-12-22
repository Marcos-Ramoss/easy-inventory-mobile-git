import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Salva os bytes em arquivo temporário e abre a folha nativa de compartilhamento.
class ArquivoShareHelper {
  const ArquivoShareHelper._();

  static Future<void> compartilharBytes({
    required Uint8List bytes,
    required String nomeArquivo,
    String? titulo,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$nomeArquivo');
    await file.writeAsBytes(bytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: titulo,
      ),
    );
  }
}
