import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:encrypt/encrypt.dart' as enc;
import '../theme/app_theme.dart';
import 'package:permission_handler/permission_handler.dart';

class RevealScreen extends StatefulWidget {
  const RevealScreen({super.key});

  @override
  State<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen> {
  File? _selectedVideo;
  final TextEditingController _passController = TextEditingController();
  String _statusMessage = "Seleccione un vídeo para comenzar";
  String? _decryptedMessage;
  bool _isLoading = false;
  bool _obscurePass = true;

  static const String _separator = "###ENC_DATA###";

  // --- LÓGICA DESCIFRADO ---
  enc.Key _deriveKey(String password) {
    return enc.Key.fromUtf8(password.padRight(32, '0').substring(0, 32));
  }

  String _decryptText(String encryptedFull, String password) {
    try {
      final parts = encryptedFull.split(':');
      if (parts.length != 2) throw Exception();
      
      final iv = enc.IV.fromBase64(parts[0]);
      final encryptedMsg = enc.Encrypted.fromBase64(parts[1]);
      final key = _deriveKey(password);
      final encrypter = enc.Encrypter(enc.AES(key));
      
      return encrypter.decrypt(encryptedMsg, iv: iv);
    } catch (e) {
      throw Exception("Contraseña o datos inválidos");
    }
  }

// --- SELECCIONAR VIDEO CON PERMISOS ---
  Future<void> _pickVideo() async {
    setState(() { _decryptedMessage = null; _statusMessage = ""; });

    // 1. Solicitar Permisos
    Map<Permission, PermissionStatus> statuses;
    if (Platform.isAndroid) {
      statuses = await [Permission.videos, Permission.storage].request();
    } else {
      statuses = await [Permission.photos].request();
    }

    bool isGranted = false;
    if (Platform.isAndroid) {
       isGranted = statuses[Permission.videos]!.isGranted || 
                   statuses[Permission.storage]!.isGranted;
    } else {
       isGranted = statuses[Permission.photos]!.isGranted;
    }

    // 2. Lógica
    if (isGranted) {
      final XFile? video = await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (video != null) {
        setState(() => _selectedVideo = File(video.path));
      }
    } else {
      _showPermissionDialog(); // Usa la misma función de diálogo que creamos arriba
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.secondaryDark,
        title: const Text("Acceso Requerido"),
        content: const Text("Necesitamos acceder a tus archivos para leer el video oculto."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            }, 
            child: const Text("Configuración", style: TextStyle(color: AppTheme.accentGreen))
          ),
        ],
      ),
    );
  }

  Future<void> _processReveal() async {
    if (_selectedVideo == null || _passController.text.isEmpty) {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Seleccione un vídeo e ingrese la contraseña")));
       return;
    }

    setState(() => _isLoading = true);

    try {
      List<int> bytes = await _selectedVideo!.readAsBytes();
      String fileContent = latin1.decode(bytes); // Usar latin1 para no corromper binarios

      if (fileContent.contains(_separator)) {
        String encryptedData = fileContent.split(_separator).last;
        String clearText = _decryptText(encryptedData, _passController.text);
        
        setState(() {
          _decryptedMessage = clearText;
          _statusMessage = "Mensaje descifrado con éxito!";
        });
      } else {
        setState(() => _statusMessage = "No se encontró mensaje oculto en este vídeo.");
      }
    } catch (e) {
      setState(() => _statusMessage = "Error: Contraseña incorrecta o archivo corrupto.");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Revelar Mensaje'), centerTitle: true),
      // CAMBIO: Sin FloatingActionButton
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
             GestureDetector(
              onTap: _pickVideo,
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  color: AppTheme.secondaryDark,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _selectedVideo != null ? AppTheme.accentGreen : AppTheme.textGrey),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _selectedVideo != null ? Icons.check_circle : Icons.video_file,
                      size: 40,
                      color: _selectedVideo != null ? AppTheme.accentGreen : AppTheme.textGrey,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _selectedVideo != null ? "Vídeo cargado" : "Toca para cargar vídeo",
                      style: const TextStyle(color: AppTheme.textWhite),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _passController,
              obscureText: _obscurePass,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Contraseña de Desencriptación',
                prefixIcon: const Icon(Icons.lock_open, color: AppTheme.accentGreen),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePass ? Icons.visibility : Icons.visibility_off, color: AppTheme.textGrey),
                  onPressed: () => setState(() => _obscurePass = !_obscurePass),
                ),
              ),
            ),
            const SizedBox(height: 20),

            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton(
                onPressed: _processReveal,
                child: const Text("DESCIFRAR MENSAJE"),
              ),
            
            const SizedBox(height: 30),

            // ÁREA DE RESULTADO
            if (_decryptedMessage != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.secondaryDark,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: AppTheme.accentGreen),
                ),
                child: Column(
                  children: [
                    const Text("MENSAJE SECRETO:", style: TextStyle(color: AppTheme.accentGreen, fontWeight: FontWeight.bold)),
                    const Divider(color: AppTheme.textGrey),
                    const SizedBox(height: 10),
                    SelectableText( // Permite copiar el texto
                      _decryptedMessage!,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
               Text(_statusMessage, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textGrey)),
          ],
        ),
      ),
    );
  }
}