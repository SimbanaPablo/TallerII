// import 'dart:io';
// import 'dart:typed_data';
// import 'package:path_provider/path_provider.dart';

// class StegoLogic {
//   final String _terminator = "#####"; // Marca de fin de mensaje

//   // 1. OCULTAR MENSAJE
//   Future<String?> hideMessageInVideo(String videoPath, String message) async {
//     final tempDir = await getTemporaryDirectory();
//     final framesDir = Directory('${tempDir.path}/frames_temp');
//     if (framesDir.existsSync()) framesDir.deleteSync(recursive: true);
//     framesDir.createSync();

//     // A. Descomponer video en imágenes (frames)
//     // Usamos png para no perder calidad de píxeles
//     await FFmpegKit.execute('-y -i "$videoPath" -vsync 0 "${framesDir.path}/frame_%04d.png"');

//     // B. Preparar mensaje (Texto + Terminador -> Binario)
//     String binaryMsg = _textToBinary(message + _terminator);
    
//     // C. Insertar bits en las imágenes
//     final frameFiles = framesDir.listSync()..sort((a, b) => a.path.compareTo(b.path));
//     int msgIndex = 0;

//     for (var file in frameFiles) {
//       if (msgIndex >= binaryMsg.length) break;
//       if (file is File && file.path.endsWith('.png')) {
//         Uint8List bytes = await file.readAsBytes();
        
//         // Modificar bytes (LSB)
//         // Empezamos desde el byte 100 para saltar encabezados del PNG
//         for (int i = 100; i < bytes.length; i++) {
//           if (msgIndex >= binaryMsg.length) break;
          
//           int bit = int.parse(binaryMsg[msgIndex]);
//           // Apagar último bit y poner el nuestro
//           bytes[i] = (bytes[i] & 0xFE) | bit; 
//           msgIndex++;
//         }
//         await file.writeAsBytes(bytes);
//       }
//     }

//     if (msgIndex < binaryMsg.length) {
//       throw Exception("El video es muy corto para este mensaje.");
//     }

//     // D. Recomponer video (IMPORTANTE: crf 0 para que sea sin pérdidas y no borre el mensaje)
//     final outputPath = '${tempDir.path}/video_secreto.mp4';
//     final cmd = '-y -framerate 30 -i "${framesDir.path}/frame_%04d.png" -c:v libx264 -preset ultrafast -crf 0 -pix_fmt yuv420p "$outputPath"';
    
//     final session = await FFmpegKit.execute(cmd);
//     if (!ReturnCode.isSuccess(await session.getReturnCode())) {
//       throw Exception("Error creando video final");
//     }

//     return outputPath;
//   }

//   // 2. LEER MENSAJE
//   Future<String> readMessageFromVideo(String videoPath) async {
//     final tempDir = await getTemporaryDirectory();
//     final framesDir = Directory('${tempDir.path}/frames_read');
//     if (framesDir.existsSync()) framesDir.deleteSync(recursive: true);
//     framesDir.createSync();

//     // A. Extraer frames
//     await FFmpegKit.execute('-y -i "$videoPath" -vsync 0 "${framesDir.path}/frame_%04d.png"');

//     // B. Leer bits
//     final frameFiles = framesDir.listSync()..sort((a, b) => a.path.compareTo(b.path));
//     String binaryString = "";
    
//     for (var file in frameFiles) {
//       if (file is File && file.path.endsWith('.png')) {
//         Uint8List bytes = await file.readAsBytes();
//         for (int i = 100; i < bytes.length; i++) {
//           binaryString += (bytes[i] & 1).toString();
//         }
        
//         // Optimización: Intentar buscar terminador cada cierto tiempo
//         if (binaryString.length > (8 * 20)) { // Cada 20 caracteres
//            try {
//              String temp = _binaryToText(binaryString);
//              if (temp.contains(_terminator)) {
//                return temp.split(_terminator)[0];
//              }
//            } catch (e) {}
//         }
//       }
//     }
//     return "No se encontró mensaje válido.";
//   }

//   // --- Auxiliares ---
//   String _textToBinary(String text) {
//     return text.codeUnits.map((c) => c.toRadixString(2).padLeft(8, '0')).join();
//   }

//   String _binaryToText(String binary) {
//     String text = "";
//     for (int i = 0; i < binary.length; i += 8) {
//       if (i + 8 > binary.length) break;
//       text += String.fromCharCode(int.parse(binary.substring(i, i + 8), radix: 2));
//     }
//     return text;
//   }
// }