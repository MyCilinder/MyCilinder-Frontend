import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/api_problem.dart';
import '../models/upload_models.dart';
import '../providers/my_videos_provider.dart';

class UploadVideoModal extends StatefulWidget {
  final MyVideosProvider provider;

  const UploadVideoModal({super.key, required this.provider});

  static void show(BuildContext context, MyVideosProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => UploadVideoModal(provider: provider),
    );
  }

  @override
  State<UploadVideoModal> createState() => _UploadVideoModalState();
}

class _UploadVideoModalState extends State<UploadVideoModal> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();

  String? _selectedFileName;
  String? _selectedContentType;
  int? _selectedSizeBytes;
  List<int>? _selectedFileBytes;
  String? _errorMessage;
  bool _isPreparingFile = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  String _formatBytes(int bytes) {
    if (bytes >= 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    } else if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '$bytes B';
  }

  String? _detectContentType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.mp4')) return 'video/mp4';
    if (lower.endsWith('.mov')) return 'video/quicktime';
    if (lower.endsWith('.webm')) return 'video/webm';
    return null;
  }

  Future<void> _pickVideoFile() async {
    setState(() {
      _errorMessage = null;
      _isPreparingFile = true;
    });

    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp4', 'mov', 'webm'],
      );

      if (files.isEmpty) {
        setState(() => _isPreparingFile = false);
        return;
      }

      final file = files.first;
      final fileName = file.name;
      final contentType = _detectContentType(fileName);

      if (contentType == null) {
        setState(() {
          _errorMessage =
              'Formato no compatible. Solo se permiten archivos MP4, MOV o WebM.';
          _isPreparingFile = false;
        });
        return;
      }

      final sizeBytes = (await file.length()) ?? file.lengthSync() ?? 0;
      const maxSizeBytes = 1073741824; // 1 GB (BR-LIM)

      if (sizeBytes > maxSizeBytes) {
        setState(() {
          _errorMessage =
              'El archivo excede el tamaño máximo permitido de 1 GB (pesa ${_formatBytes(sizeBytes)}).';
          _isPreparingFile = false;
        });
        return;
      }

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        setState(() {
          _errorMessage = 'El archivo seleccionado está vacío.';
          _isPreparingFile = false;
        });
        return;
      }

      setState(() {
        _selectedFileName = fileName;
        _selectedContentType = contentType;
        _selectedSizeBytes = sizeBytes;
        _selectedFileBytes = bytes;
        _isPreparingFile = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al seleccionar archivo: $e';
        _isPreparingFile = false;
      });
    }
  }

  Future<void> _submitUpload() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _errorMessage = 'El título del video es obligatorio.');
      return;
    }
    if (title.length > 100) {
      setState(() => _errorMessage = 'El título no puede exceder 100 caracteres.');
      return;
    }

    if (_selectedFileName == null ||
        _selectedContentType == null ||
        _selectedSizeBytes == null ||
        _selectedFileBytes == null) {
      setState(() => _errorMessage = 'Debes seleccionar un archivo de video.');
      return;
    }

    int? durationSeconds;
    if (_durationController.text.trim().isNotEmpty) {
      durationSeconds = int.tryParse(_durationController.text.trim());
      if (durationSeconds != null && (durationSeconds <= 0 || durationSeconds > 600)) {
        setState(() => _errorMessage = 'La duración debe ser entre 1 y 600 segundos (máx 10 min).');
        return;
      }
    }

    final request = CreateUploadRequest(
      title: title,
      description: _descriptionController.text.trim().isNotEmpty
          ? _descriptionController.text.trim()
          : null,
      fileName: _selectedFileName!,
      contentType: _selectedContentType!,
      sizeBytes: _selectedSizeBytes!,
      durationSeconds: durationSeconds,
    );

    final fileBytes = _selectedFileBytes!;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context); // Close modal so user sees progress card on screen

    try {
      await widget.provider.uploadVideo(
        request: request,
        fileBytes: fileBytes,
      );
      messenger.showSnackBar(
        const SnackBar(
          content: Text('¡Video subido con éxito! Está en procesamiento HLS.'),
          backgroundColor: Color(0xFF1E1E1E),
        ),
      );
    } on ApiProblem catch (e) {
      String msg;
      if (e.isQuotaExceeded) {
        msg = 'Cuota diaria de subidas alcanzada (máx 5 videos por día UTC).';
      } else if (e.isRateLimited) {
        msg = 'Límite de ritmo excedido. Espera 1 minuto antes de subir otro video.';
      } else if (e.isLimitExceeded) {
        msg = 'Límite excedido: ${e.detail ?? e.title}';
      } else {
        msg = '${e.title}: ${e.detail ?? 'Error al subir video.'}';
      }

      messenger.showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Error inesperado al subir: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF4EFE6),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9D2C5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              const Text(
                'Subir video',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E1E1E),
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 16),

              if (_errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.redAccent, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.red.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Campo Título
              const Text(
                'Título *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E1E1E),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                maxLength: 100,
                style: const TextStyle(color: Color(0xFF1E1E1E)),
                decoration: const InputDecoration(
                  hintText: 'Título del video (1-100 caracteres)',
                  counterText: '',
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 14),

              // Campo Descripción
              const Text(
                'Descripción (opcional)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E1E1E),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _descriptionController,
                maxLines: 3,
                maxLength: 5000,
                style: const TextStyle(color: Color(0xFF1E1E1E)),
                decoration: const InputDecoration(
                  hintText: 'Describe tu video...',
                  counterText: '',
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 14),

              // Campo Archivo
              const Text(
                'Archivo de video (MP4, MOV o WebM, máx 1 GB) *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E1E1E),
                ),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _isPreparingFile ? null : _pickVideoFile,
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAE4D9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD9D2C5)),
                  ),
                  child: _isPreparingFile
                      ? const Row(
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 12),
                            Text('Leyendo archivo...',
                                style: TextStyle(
                                    fontSize: 13, color: Color(0xFF7A746B))),
                          ],
                        )
                      : Row(
                          children: [
                            const Icon(Icons.upload_file_rounded,
                                color: Color(0xFF6B6B6B), size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedFileName ??
                                        'Seleccionar archivo...',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: _selectedFileName != null
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      color: _selectedFileName != null
                                          ? const Color(0xFF1E1E1E)
                                          : const Color(0xFF7A746B),
                                    ),
                                  ),
                                  if (_selectedSizeBytes != null &&
                                      _selectedContentType != null)
                                    Text(
                                      '${_formatBytes(_selectedSizeBytes!)} • $_selectedContentType',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF7A746B),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (_selectedFileName != null)
                              const Icon(Icons.check_circle,
                                  color: Colors.green, size: 20),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 14),

              // Duración opcional
              const Text(
                'Duración en segundos (opcional, máx 600s)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E1E1E),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _durationController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Color(0xFF1E1E1E)),
                decoration: const InputDecoration(
                  hintText: 'Ej. 95 (segundos)',
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 24),

              // Botón de subida
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: widget.provider.isUploading || _isPreparingFile
                      ? null
                      : _submitUpload,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E1E1E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.provider.isUploading
                        ? 'Subida en curso...'
                        : 'Subir video',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
