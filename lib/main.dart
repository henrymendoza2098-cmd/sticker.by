import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
//import 'package:whatsapp_stickers_plus/whatsapp_stickers_plus.dart';

void main() {
  runApp(const StickerApp());
}

class StickerApp extends StatelessWidget {
  const StickerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: Colors.deepPurpleAccent,
      ),
      home: const PackListScreen(), // Iniciamos en la lista de paquetes
    );
  }
}

// ==========================================
// MODELO DE DATOS PARA UN PAQUETE DE STICKERS
// ==========================================
class StickerPack {
  final String id;
  final String name;
  final String author;
  final List<Uint8List> stickersBytes;

  StickerPack({
    required this.id,
    required this.name,
    required this.author,
    required this.stickersBytes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'author': author,
      'stickers': stickersBytes.map((bytes) => base64Encode(bytes)).toList(),
    };
  }

  factory StickerPack.fromMap(Map<String, dynamic> map) {
    return StickerPack(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      author: map['author'] ?? '',
      stickersBytes: (map['stickers'] as List<dynamic>?)
              ?.map((item) => base64Decode(item as String))
              .toList() ?? [],
    );
  }
}

// ==========================================
// PANTALLA PRINCIPAL: LISTA DE PAQUETES
// ==========================================
class PackListScreen extends StatefulWidget {
  const PackListScreen({super.key});

  @override
  State<PackListScreen> createState() => _PackListScreenState();
}

class _PackListScreenState extends State<PackListScreen> {
  List<StickerPack> _packs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPacks();
  }

  // Carga los paquetes desde el almacenamiento permanente
  Future<void> _loadPacks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? packsJson = prefs.getString('sticker_packs');
    if (packsJson != null) {
      final List<dynamic> decodedList = jsonDecode(packsJson);
      setState(() {
        _packs = decodedList.map((item) => StickerPack.fromMap(item)).toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  // Guarda la lista de paquetes en el almacenamiento permanente
  Future<void> _savePacks() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedList = jsonEncode(_packs.map((p) => p.toMap()).toList());
    await prefs.setString('sticker_packs', encodedList);
  }

  // Muestra el cuadro de diálogo para crear una nueva carpeta/paquete
  void _createNewPackDialog() {
    final nameController = TextEditingController();
    final authorController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Nuevo Paquete 📦', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del paquete',
                labelStyle: TextStyle(color: Colors.grey),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.deepPurpleAccent)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: authorController,
              decoration: const InputDecoration(
                labelText: 'Autor',
                labelStyle: TextStyle(color: Colors.grey),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.deepPurpleAccent)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurpleAccent),
            onPressed: () {
              if (nameController.text.trim().isEmpty || authorController.text.trim().isEmpty) return;
              
              setState(() {
                _packs.add(StickerPack(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text.trim(),
                  author: authorController.text.trim(),
                  stickersBytes: [],
                ));
              });
              _savePacks();
              Navigator.pop(context);
            },
            child: const Text('Crear', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Paquetes ⚡', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.deepPurpleAccent))
          : _packs.isEmpty
              ? const Center(
                  child: Text(
                    'No tienes paquetes creados.\n¡Toca el botón + para armar tu primera carpeta!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _packs.length,
                  itemBuilder: (context, index) {
                    final pack = _packs[index];
                    return Card(
                      color: const Color(0xFF1E1E1E),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.grey[800],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: pack.stickersBytes.isEmpty
                              ? const Icon(Icons.folder, color: Colors.deepPurpleAccent)
                              : Image.memory(pack.stickersBytes.first, fit: BoxFit.cover),
                        ),
                        title: Text(pack.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        subtitle: Text('Por: ${pack.author} • ${pack.stickersBytes.length} stickers', style: const TextStyle(color: Colors.grey)),
                        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
                        onTap: () async {
                          // Navegamos al detalle del paquete y esperamos a que regrese para refrescar la lista
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PackDetailScreen(pack: pack, onPackUpdated: _savePacks),
                            ),
                          );
                          setState(() {}); // Refresca contadores e iconos de la lista principal
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createNewPackDialog,
        backgroundColor: Colors.deepPurpleAccent,
        child: const Icon(Icons.create_new_folder, color: Colors.white),
      ),
    );
  }
}

// ==========================================
// PANTALLA DE DETALLE: GRID DE CADA PAQUETE
// ==========================================
class PackDetailScreen extends StatefulWidget {
  final StickerPack pack;
  final VoidCallback onPackUpdated;

  const PackDetailScreen({super.key, required this.pack, required this.onPackUpdated});

  @override
  State<PackDetailScreen> createState() => _PackDetailScreenState();

  
}

class _PackDetailScreenState extends State<PackDetailScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isProcessing = false;

  

  Future<void> _addStickerToPack() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    setState(() => _isProcessing = true);

    try {
      final CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Recortar Sticker ✂️',
            toolbarColor: const Color(0xFF1E1E1E),
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: Colors.deepPurpleAccent,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: false,
            aspectRatioPresets: [
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9,
              CropAspectRatioPreset.original,
            ],
          ),
          WebUiSettings(
            context: context,
            presentStyle: WebPresentStyle.dialog,
          ),
        ],
      );

      if (croppedFile == null) {
        setState(() => _isProcessing = false);
        return;
      }

      final Uint8List bytes = await croppedFile.readAsBytes();
      final img.Image? decodedImage = img.decodeImage(bytes);

      if (decodedImage != null) {
        final img.Image resizedImage = img.copyResize(
          decodedImage,
          width: 512,
          height: 512,
          maintainAspect: false,
        );

        final Uint8List webpBytes = img.encodeWebP(resizedImage);

        setState(() {
          widget.pack.stickersBytes.add(webpBytes);
        });

        widget.onPackUpdated(); // Avisa a la pantalla anterior que guarde los cambios en disco

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚡ ¡Sticker añadido a la carpeta con éxito!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al procesar: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _sendToWhatsApp() async {
  // WhatsApp exige mínimo 3 stickers para poder instalar un paquete
  if (widget.pack.stickersBytes.length < 3) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('❌ WhatsApp requiere al menos 3 stickers para añadir el paquete.'),
        backgroundColor: Colors.orange,
      ),
    );
    return;
  }

  try {
    // Inicializamos el puente con WhatsApp
    //final WhatsAppStickersPlus whatsappJson = WhatsAppStickersPlus();

    // Creamos la estructura del paquete temporal para el Intent
    /*await whatsappJson.addStickerPack(
      identifier: widget.pack.id,
      name: widget.pack.name,
      publisher: widget.pack.author,
      // Usamos el primer sticker como ícono de portada en el menú de WhatsApp
      trayImagePng: widget.pack.stickersBytes.first, 
      publisherWebsite: '',
      privacyPolicyWebsite: '',
      licenseAgreementWebsite: '',
      animatedStickerPack: false,
    );

    // Agregamos cada sticker del paquete al envío
    for (int i = 0; i < widget.pack.stickersBytes.length; i++) {
      await whatsappJson.addSticker(
        stickerPackIdentifier: widget.pack.id,
        // WhatsApp permite asociar emojis a cada sticker opcionalmente
        emojis: ['⚡'], 
        stickerImageBytes: widget.pack.stickersBytes[i],
      );
    }

    // Lanza la pantalla nativa de WhatsApp preguntando al usuario si desea agregar el pack
    await whatsappJson.launchWhatsApp();*/
    print("El botón de agregar stickers funciona, lógica pausada temporalmente.");
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error al enviar a WhatsApp: $e'), backgroundColor: Colors.red),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: AppBar(
  title: Text(widget.pack.name, style: const TextStyle(fontWeight: FontWeight.bold)),
  backgroundColor: const Color(0xFF1E1E1E),
  elevation: 0,
  actions: [
    if (widget.pack.stickersBytes.isNotEmpty)
      IconButton(
        icon: const Icon(Icons.add_to_home_screen, color: Colors.greenAccent),
        tooltip: 'Añadir a WhatsApp',
        onPressed: _sendToWhatsApp,
      ),
  ],
),
      body: _isProcessing
          ? const Center(child: CircularProgressIndicator(color: Colors.deepPurpleAccent))
          : widget.pack.stickersBytes.isEmpty
              ? const Center(
                  child: Text(
                    'Esta carpeta está vacía.\n¡Toca el botón para añadir stickers!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: widget.pack.stickersBytes.length,
                  itemBuilder: (context, index) {
                    return Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.withOpacity(0.2)),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Image.memory(widget.pack.stickersBytes[index]),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isProcessing ? null : _addStickerToPack,
        backgroundColor: Colors.deepPurpleAccent,
        child: const Icon(Icons.add_photo_alternate, color: Colors.white),
      ),
    );
  }
}