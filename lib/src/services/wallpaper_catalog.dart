import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;

import '../models/wallpaper_source.dart';

class WallpaperCatalog {
  const WallpaperCatalog();

  static const List<(String assetPath, String title, String subtitle)>
  _bundledWallpapers = [
    ('wallpaper.html', 'Warm Fluid', 'Gradientes suaves e animação fluida, ideal como fundo padrão da área de trabalho.'),
    ('wallpaper2.html', 'Fluid Time', 'Estilo mais escuro, com painel de informações; ideal para papéis de parede animados experimentais.'),
    ('wallpaper3.html', 'Luz da Alvorada', 'Céu dinâmico que muda com o nascer e o pôr do sol, com ajuste de desempenho.'),
    ('wallpaper_time.html', 'Fluxo do Tempo', 'Muda o tom automaticamente conforme o horário, de forma sutil e sem atrapalhar o trabalho.'),
    ('wallpaper_window.html', 'Luz do Horizonte', 'Cenas do céu que mudam ao longo das 24 horas e com o clima; tranquilas e discretas, com suporte ao modo Canvas estático.'),
  ];

  /// 支持的图片扩展名
  static const List<String> imageExtensions = ['jpg', 'jpeg', 'png', 'webp'];
  
  /// 支持的动图扩展名
  static const List<String> gifExtensions = ['gif'];
  
  /// 支持的视频扩展名
  static const List<String> videoExtensions = ['mp4', 'webm'];
  
  /// 所有支持的媒体格式
  static List<String> get allSupportedExtensions => [
    'html', 'htm',
    ...imageExtensions,
    ...gifExtensions,
    ...videoExtensions,
  ];

  Future<List<WallpaperSource>> loadBundledWallpapers() async {
    final wallpapers = <WallpaperSource>[];
    for (final (assetPath, title, subtitle) in _bundledWallpapers) {
      final htmlContent = await rootBundle.loadString(assetPath);
      wallpapers.add(
        WallpaperSource(
          id: assetPath,
          title: title,
          subtitle: subtitle,
          htmlContent: htmlContent,
          originLabel: 'Recurso integrado',
          mediaType: WallpaperMediaType.html,
        ),
      );
    }
    return wallpapers;
  }

  /// 选择自定义壁纸文件（支持 HTML、图片、GIF、视频）
  Future<WallpaperSource?> pickCustomWallpaper() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: allSupportedExtensions,
      dialogTitle: 'Selecione o arquivo de papel de parede (HTML, imagem, GIF ou vídeo)',
    );
    final filePath = result?.files.singleOrNull?.path;
    if (filePath == null) {
      return null;
    }

    return loadWallpaperFromPath(filePath);
  }

  /// 从文件路径加载壁纸，自动识别类型
  Future<WallpaperSource?> loadWallpaperFromPath(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      return null;
    }

    final fileName = path.basename(filePath);
    final extension = path.extension(fileName).toLowerCase().replaceAll('.', '');
    
    // 根据文件扩展名判断媒体类型
    WallpaperMediaType mediaType;
    String? htmlContent;
    String subtitle;
    
    if (imageExtensions.contains(extension)) {
      mediaType = WallpaperMediaType.image;
      subtitle = 'Arquivo de imagem';
    } else if (gifExtensions.contains(extension)) {
      mediaType = WallpaperMediaType.gif;
      subtitle = 'GIF animado';
    } else if (videoExtensions.contains(extension)) {
      mediaType = WallpaperMediaType.video;
      subtitle = 'Arquivo de vídeo';
    } else if (['html', 'htm'].contains(extension)) {
      mediaType = WallpaperMediaType.html;
      htmlContent = utf8.decode(await file.readAsBytes(), allowMalformed: true);
      subtitle = 'Papel de parede HTML';
    } else {
      // 默认当作图片处理
      mediaType = WallpaperMediaType.image;
      subtitle = 'Arquivo de mídia';
    }

    return WallpaperSource(
      id: 'custom:$filePath',
      title: fileName,
      subtitle: subtitle,
      htmlContent: htmlContent,
      originLabel: filePath,
      filePath: filePath,
      mediaType: mediaType,
    );
  }
}
