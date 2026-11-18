import 'package:flutter/material.dart';

import '../models/api_problem.dart';
import '../models/report.dart';

class ReportDialog extends StatefulWidget {
  final String targetType; // 'VIDEO' or 'COMMENT'
  final String targetId;
  final Future<Report> Function({
    required String targetType,
    required String targetId,
    required String reason,
    String? details,
  }) onSubmit;

  const ReportDialog({
    super.key,
    required this.targetType,
    required this.targetId,
    required this.onSubmit,
  });

  static Future<void> show({
    required BuildContext context,
    required String targetType,
    required String targetId,
    required Future<Report> Function({
      required String targetType,
      required String targetId,
      required String reason,
      String? details,
    }) onSubmit,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => ReportDialog(
        targetType: targetType,
        targetId: targetId,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  static const Map<String, String> _reasons = {
    'SPAM': 'Spam o engañoso',
    'HARASSMENT': 'Acoso o intimidación',
    'SEXUAL_CONTENT': 'Contenido sexual explícito',
    'VIOLENCE': 'Violencia o contenido gráfico',
    'COPYRIGHT': 'Infracción de derechos de autor',
    'OTHER': 'Otro motivo',
  };

  String _selectedReason = 'SPAM';
  final TextEditingController _detailsController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      await widget.onSubmit(
        targetType: widget.targetType,
        targetId: widget.targetId,
        reason: _selectedReason,
        details: _detailsController.text.trim(),
      );

      if (mounted) {
        navigator.pop();
        scaffoldMessenger.showSnackBar(
          const SnackBar(
            content: Text('Reporte enviado correctamente para revisión.'),
            backgroundColor: Color(0xFF2B2B2B),
          ),
        );
      }
    } on ApiProblem catch (e) {
      if (mounted) {
        navigator.pop();
        if (e.isConflict) {
          scaffoldMessenger.showSnackBar(
            const SnackBar(
              content: Text(
                'Ya tienes un reporte abierto para este contenido.',
              ),
              backgroundColor: Colors.orangeAccent,
            ),
          );
        } else {
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Text('Error al enviar el reporte: ${e.title}'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        navigator.pop();
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text('Error inesperado al reportar: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.targetType == 'VIDEO'
        ? 'Reportar video'
        : 'Reportar comentario';

    return AlertDialog(
      backgroundColor: const Color(0xFFF4EFE6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF1F1F1F),
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selecciona el motivo del reporte:',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6B6B6B),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFEAE4D9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD9D2C5)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedReason,
                  isExpanded: true,
                  dropdownColor: const Color(0xFFF4EFE6),
                  items: _reasons.entries.map((e) {
                    return DropdownMenuItem<String>(
                      value: e.key,
                      child: Text(
                        e.value,
                        style: const TextStyle(
                          color: Color(0xFF1F1F1F),
                          fontSize: 14,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: _isSubmitting
                      ? null
                      : (val) {
                          if (val != null) {
                            setState(() => _selectedReason = val);
                          }
                        },
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Detalles adicionales (opcional):',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6B6B6B),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _detailsController,
              enabled: !_isSubmitting,
              maxLines: 3,
              maxLength: 1000,
              decoration: const InputDecoration(
                hintText: 'Describe el problema con este contenido...',
                counterText: '',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2B2B2B),
            foregroundColor: Colors.white,
            minimumSize: const Size(100, 44),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Reportar'),
        ),
      ],
    );
  }
}

