import 'dart:async';
import 'dart:typed_data'; // <-- Agregado para soportar Uint8List
import 'package:flutter/services.dart';

class WhatsAppStickersPlus {
  static const MethodChannel _channel = MethodChannel('whatsapp_stickers_plus');

  /// Envía el paquete completo
  Future<String?> addStickers({
    required String identifier,
    required String name,
  }) async {
    try {
      final Map<String, dynamic> args = <String, dynamic>{
        'identifier': identifier,
        'name': name,
      };
      final String? result = await _channel.invokeMethod('addStickers', args);
      return result;
    } on PlatformException catch (e) {
      return e.message;
    }
  }

  /// Actualizado: 'trayImagePng' ahora acepta Uint8List? para coincidir con tus bytes
  Future<void> addStickerPack({
    required String identifier,
    required String name,
    required String publisher,
    Uint8List? trayImagePng, // <-- Cambiado de String? a Uint8List?
    String? publisherWebsite,
    String? privacyPolicyWebsite,
    String? licenseAgreementWebsite,
    bool? animatedStickerPack,
  }) async {
    try {
      await _channel.invokeMethod('addStickerPack', {
        'identifier': identifier,
        'name': name,
        'publisher': publisher,
        'trayImagePng': trayImagePng,
        'publisherWebsite': publisherWebsite,
        'privacyPolicyWebsite': privacyPolicyWebsite,
        'licenseAgreementWebsite': licenseAgreementWebsite,
        'animatedStickerPack': animatedStickerPack ?? false,
      });
    } on PlatformException catch (e) {
      print("Error agregando paquete de stickers: ${e.message}");
    }
  }

  /// Actualizado: Cambiado 'imagePath' por 'stickerImageBytes' para recibir tus datos directamente
  Future<void> addSticker({
    Uint8List? stickerImageBytes, // <-- Cambiado para recibir los bytes de tu línea 363
    required List<String> emojis,
    String? stickerPackIdentifier,
  }) async {
    try {
      await _channel.invokeMethod('addSticker', {
        'stickerImageBytes': stickerImageBytes,
        'emojis': emojis,
        'stickerPackIdentifier': stickerPackIdentifier,
      });
    } on PlatformException catch (e) {
      print("Error agregando sticker individual: ${e.message}");
    }
  }

  /// Abre WhatsApp
  Future<void> launchWhatsApp() async {
    try {
      await _channel.invokeMethod('launchWhatsApp');
    } on PlatformException catch (e) {
      print("Error abriendo WhatsApp: ${e.message}");
    }
  }
}