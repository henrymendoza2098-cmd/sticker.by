import 'dart:convert';
import 'dart:typed_data';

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

  // Convierte el paquete a un mapa JSON para poder guardarlo como texto en Shared Preferences
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'author': author,
      // Convertimos los bytes a texto Base64 para guardarlos en formato JSON fácilmente
      'stickers': stickersBytes.map((bytes) => base64Encode(bytes)).toList(),
    };
  }

  // Recupera el paquete desde un mapa JSON guardado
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