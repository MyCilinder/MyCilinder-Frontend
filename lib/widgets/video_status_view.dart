import 'package:flutter/material.dart';

import '../models/api_problem.dart';
import '../models/video_detail.dart';

class VideoStatusView extends StatelessWidget {
  final ApiProblem? error;
  final VideoDetail? videoDetail;
  final VoidCallback onRetry;

  const VideoStatusView({
    super.key,
    required this.error,
    this.videoDetail,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (error?.isNotFound == true) {
      return _buildNotFound(context);
    }

    if (error?.isConflict == true || videoDetail?.isReady == false) {
      return _buildConflictOrProcessing(context);
    }

    if (error?.isRateLimited == true) {
      return _buildRateLimited(context);
    }

    return _buildGenericError(context);
  }

  Widget _buildNotFound(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.videocam_off_outlined,
              size: 64,
              color: Color(0xFF7A746B),
            ),
            const SizedBox(height: 16),
            const Text(
              'Video no disponible',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Este video no existe, fue eliminado o no tienes permisos para verlo.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF7A746B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Volver atrás'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConflictOrProcessing(BuildContext context) {
    final status = videoDetail?.status ?? 'PROCESSING';
    final failureReason = videoDetail?.failureReason;
    final isFailed = status == 'FAILED';

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Container(
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: isFailed ? Colors.red.shade50 : const Color(0xFFEAE4D9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isFailed ? Colors.red.shade200 : const Color(0xFFD9D2C5),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isFailed ? Icons.error_outline : Icons.sync_rounded,
                size: 52,
                color: isFailed ? Colors.redAccent : const Color(0xFF1F1F1F),
              ),
              const SizedBox(height: 14),
              Text(
                isFailed ? 'Error en el procesamiento' : 'Video en preparación',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isFailed ? Colors.red.shade900 : const Color(0xFF1F1F1F),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isFailed
                      ? Colors.redAccent.withValues(alpha: 0.15)
                      : Colors.orangeAccent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Estado: $status',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isFailed ? Colors.red.shade800 : Colors.brown.shade800,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isFailed
                    ? (failureReason != null && failureReason.isNotEmpty
                        ? 'Motivo del fallo: $failureReason'
                        : 'El video no se pudo transcodificar correctamente.')
                    : 'Tu video se está procesando en la nube (HLS). Estará disponible en cuanto finalice.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF1F1F1F),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Comprobar estado'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRateLimited(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.timer_outlined,
              size: 56,
              color: Colors.orangeAccent,
            ),
            const SizedBox(height: 16),
            const Text(
              'Límite de solicitudes alcanzado',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Has realizado demasiadas peticiones. Por favor espera unos momentos antes de reintentar.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF7A746B),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenericError(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: Color(0xFF7A746B),
            ),
            const SizedBox(height: 16),
            Text(
              error?.title ?? 'Error de conexión',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error?.detail ??
                  'No se pudo conectar con el servidor. Verifica tu conexión.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF7A746B),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

