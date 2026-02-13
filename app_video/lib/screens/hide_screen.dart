import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';
import 'package:encrypt/encrypt.dart' as enc; // Librería de cifrado
import '../theme/app_theme.dart';
import 'package:permission_handler/permission_handler.dart';

class HideScreen extends StatefulWidget {
  const HideScreen({super.key});

  @override
  State<HideScreen> createState() => _HideScreenState();
}

class _HideScreenState extends State<HideScreen> {
  File? _selectedVideo;
  
  // Controladores
  final TextEditingController _msgController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _filenameController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscurePass = true;
  static const String _separator = "###ENC_DATA###";

  // --- LÓGICA DE CIFRADO ---
  enc.Key _deriveKey(String password) {
    return enc.Key.fromUtf8(password.padRight(32, '0').substring(0, 32));
  }

  String _encryptText(String plainText, String password) {
    final key = _deriveKey(password);
    final iv = enc.IV.fromLength(16);
    final encrypter = enc.Encrypter(enc.AES(key));
    final encrypted = encrypter.encrypt(plainText, iv: iv);
    return "${iv.base64}:${encrypted.base64}";
  }

  // --- SELECCIONAR VIDEO CON PERMISOS ---
  Future<void> _pickVideo() async {
    // 1. Definir qué permisos necesitamos según la versión de Android
    Map<Permission, PermissionStatus> statuses;
    
    if (Platform.isAndroid) {
      // Android 13+ necesita 'videos', anteriores necesitan 'storage'
      // Pedimos ambos para asegurar compatibilidad
      statuses = await [
        Permission.videos, 
        Permission.storage,
      ].request();
    } else {
      // iOS
      statuses = await [Permission.photos].request();
    }

    // 2. Verificar si alguno fue concedido
    bool isGranted = false;
    if (Platform.isAndroid) {
       // Si nos dieron permiso de videos O de almacenamiento, pasamos
       isGranted = statuses[Permission.videos]!.isGranted || 
                   statuses[Permission.storage]!.isGranted;
    } else {
       isGranted = statuses[Permission.photos]!.isGranted;
    }

    if (isGranted) {
      // 3. Si hay permiso, abrimos la galería
      try {
        final XFile? video = await ImagePicker().pickVideo(source: ImageSource.gallery);
        if (video != null) {
          setState(() {
            _selectedVideo = File(video.path);
            // Sugerir nombre si está vacío
            if (_filenameController.text.isEmpty) {
              _filenameController.text = "secret_video_${DateTime.now().millisecondsSinceEpoch}";
            }
          });
        }
      } catch (e) {
        _showSnack("Error al acceder a la galería: $e");
      }
    } else {
      // 4. Si denegaron el permiso, mostramos alerta para ir a Configuración
      _showPermissionDialog();
    }
  }

  // Diálogo para cuando el usuario niega permisos
  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.secondaryDark,
        title: const Text("Permiso Necesario", style: TextStyle(color: Colors.white)),
        content: const Text(
          "Para seleccionar un video, necesitamos acceso a tu galería. Por favor habilítalo en la configuración.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancelar", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings(); // Abre la configuración de la app
            },
            child: const Text("Ir a Configuración", style: TextStyle(color: AppTheme.accentGreen)),
          ),
        ],
      ),
    );
  }

  // --- PROCESAR Y GUARDAR ---
  Future<void> _processAndSave() async {
    if (_selectedVideo == null) {
      _showSnack("Seleccione un vídeo primero.");
      return;
    }
    if (_msgController.text.isEmpty || _passController.text.isEmpty || _filenameController.text.isEmpty) {
      _showSnack("Todos los campos son obligatorios (Mensaje, Contraseña, Nombre de archivo).");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Cifrar
      String encryptedPayload = _encryptText(_msgController.text, _passController.text);
      
      // 2. Leer bytes originales
      List<int> videoBytes = await _selectedVideo!.readAsBytes();
      
      // 3. Preparar payload (Separador + Data Cifrada)
      String finalData = "$_separator$encryptedPayload";
      List<int> appendBytes = utf8.encode(finalData);

      // 4. Crear archivo temporal
      final directory = await getTemporaryDirectory();
      String filename = _filenameController.text.trim();
      if (!filename.toLowerCase().endsWith('.mp4')) filename += ".mp4";
      
      final newPath = '${directory.path}/$filename';
      final newFile = File(newPath);

      // 5. Escribir (Video + Payload)
      await newFile.writeAsBytes([...videoBytes, ...appendBytes]);

      // 6. Guardar en Galería
      if (!await Gal.hasAccess()) await Gal.requestAccess();
      await Gal.putVideo(newPath);

      _showSuccessDialog(filename);
      _msgController.clear();

    } catch (e) {
      _showSnack("Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
  }

  void _showSuccessDialog(String filename) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text("Éxito!", style: TextStyle(color: AppTheme.accentGreen)),
      content: Text("Vídeo guardado como '$filename' en tu Galería.\n\nRecuerda compartirlo como un ARCHIVO/DOCUMENTO."),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ocultar Mensaje en Vídeo'), centerTitle: true),
      // CAMBIO: Eliminado el FloatingActionButton
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. ZONA DE SELECCIÓN DE VIDEO
            GestureDetector(
              onTap: _pickVideo,
              child: Container(
                height: 150,
                decoration: BoxDecoration(
                  color: AppTheme.secondaryDark,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _selectedVideo != null ? AppTheme.accentGreen : AppTheme.textGrey),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _selectedVideo != null ? Icons.check_circle : Icons.video_library,
                      size: 50,
                      color: _selectedVideo != null ? AppTheme.accentGreen : AppTheme.textGrey,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _selectedVideo != null ? "Vídeo seleccionado (Toca para cambiar)" : "Toca para seleccionar vídeo",
                      style: const TextStyle(color: AppTheme.textWhite),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 2. MENSAJE A OCULTAR (Cuadro grande)
            TextField(
              controller: _msgController,
              maxLines: 5,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Mensaje Secreto',
                hintText: 'Escribe lo que quieres ocultar...',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.message, color: AppTheme.textGrey),
              ),
            ),
            const SizedBox(height: 15),

            // 3. CLAVE (PASSWORD)
            TextField(
              controller: _passController,
              obscureText: _obscurePass,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Contraseña de Encriptación',
                prefixIcon: const Icon(Icons.lock, color: AppTheme.accentGreen),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePass ? Icons.visibility : Icons.visibility_off, color: AppTheme.textGrey),
                  onPressed: () => setState(() => _obscurePass = !_obscurePass),
                ),
              ),
            ),
            const SizedBox(height: 15),

            // 4. NOMBRE DEL ARCHIVO
            TextField(
              controller: _filenameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Guardar como (Nombre del archivo)',
                hintText: 'ej., mi_video_de_vacaciones',
                prefixIcon: Icon(Icons.save, color: AppTheme.textGrey),
                suffixText: ".mp4"
              ),
            ),
            const SizedBox(height: 30),

            // 5. BOTÓN DESCARGAR
            if (_isLoading)
              const Center(child: CircularProgressIndicator(color: AppTheme.accentGreen))
            else
              ElevatedButton.icon(
                onPressed: _processAndSave,
                icon: const Icon(Icons.download_rounded),
                label: const Text("ENCRIPTAR & DESCARGAR VÍDEO"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentGreen,
                  foregroundColor: Colors.black, // Texto negro para contraste
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}