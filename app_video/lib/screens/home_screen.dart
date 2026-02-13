import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'splash_screen.dart'; // Importante para poder volver a la portada

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // 1. Mostrar Warning al entrar por primera vez
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showWarningDialog();
    });
  }

  // Función para mostrar el diálogo
  Future<void> _showWarningDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.secondaryDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Column(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 40),
              SizedBox(height: 10),
              Text('Advertencia', textAlign: TextAlign.center),
              Divider(color: AppTheme.textGrey),
            ],
          ),
          content: const Text(
            'Compartir videos directamente a través de plataformas de redes sociales como WhatsApp puede provocar pérdida de datos. Compártelos como documento/archivo.',
            textAlign: TextAlign.center,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Ok', style: TextStyle(color: AppTheme.accentGreen, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // 2. FLECHA DE REGRESO -> Vuelve a la Portada (SplashScreen)
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textWhite),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const SplashScreen()),
            );
          },
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Fondo oscuro (heredado del Scaffold/Theme)
          
          // Decoración inferior
          Positioned(
            bottom: 0, left: 0, right: 0,
            height: size.height * 0.4,
            child: Container(
              decoration: const BoxDecoration(
                color: AppTheme.secondaryDark,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40), topRight: Radius.circular(40),
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: Center(
              child: Column(
                children: [
                  SizedBox(height: size.height * 0.1),
                  Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.secondaryDark,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, spreadRadius: 2)
                      ]
                    ),
                    child: const Icon(Icons.videocam_outlined, size: 80, color: AppTheme.accentGreen),
                  ),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: Text(
                      'Enviar mensajes secretos\nDentro de los vídeos',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppTheme.textWhite,
                        fontWeight: FontWeight.w300
                      ),
                    ),
                  ),
                  
                  const Spacer(),
                  
                  // BOTONES DE NAVEGACIÓN
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // BOTÓN HIDE
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentGrey,
                            foregroundColor: AppTheme.textWhite
                          ),
                          onPressed: () {
                            // 3. LOGICA: Navegar y mostrar alerta al volver
                            Navigator.pushNamed(context, '/hide').then((_) {
                              // Esto se ejecuta cuando regresas de la pantalla Hide
                              _showWarningDialog();
                            });
                          },
                          child: const Text('OCULTAR MENSAJE'),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // BOTÓN REVELAR
                        ElevatedButton(
                          onPressed: () {
                            // 3. LOGICA: Navegar y mostrar alerta al volver
                            Navigator.pushNamed(context, '/reveal').then((_) {
                              // Esto se ejecuta cuando regresas de la pantalla Reveal
                              _showWarningDialog();
                            });
                          },
                          child: const Text('REVELAR MENSAJE'),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}