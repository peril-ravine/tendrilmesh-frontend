library trellis_shared.presentation.components.canvas_engines.procedural_tree;

import 'dart:js_interop';
import 'dart:math' as math;
import 'package:web/web.dart';
import '../../../domain/value_objects/design_tokens.dart';
import 'canvas_engine.dart';

class ProceduralTreeEngine implements CanvasEngine {
  double? _startTime;
  int? _animationFrameId;
  bool _isDisposed = false;

  @override
  void initialize({
    required HTMLCanvasElement canvas,
    required Map<String, dynamic> config,
    required DesignTokens? designTokens,
    required String backgroundColor,
  }) {
    final context = canvas.getContext('2d') as CanvasRenderingContext2D;

    // Sourcing theme definitions safely
    String resolveColor(String ref, String fallback) {
      if (ref.startsWith('tokens.colors.')) {
        final key = ref.replaceFirst('tokens.colors.', '');
        if (designTokens != null && designTokens.colors != null) {
          return designTokens.colors[key] ?? fallback;
        }
      }
      return fallback;
    }

    final themeConfig = config['theme'] as Map? ?? {};
    final groundColor = resolveColor(themeConfig['groundStroke']?.toString() ?? '', '#2b9348');
    final trunkColor = resolveColor(themeConfig['trunkStroke']?.toString() ?? '', '#5c4033');
    final leafColor = resolveColor(themeConfig['leafFill']?.toString() ?? '', '#55a630');

    final globalConfig = config['global'] as Map? ?? {};
    final durationMs = (globalConfig['durationMs'] as num? ?? 4000).toDouble();

    final treeProps = config['treeProps'] as Map? ?? {};
    final double trunkHeightFactor = (treeProps['trunkHeightFactor'] as num? ?? 0.28).toDouble();
    final int maxDepth = (treeProps['maxDepth'] as num? ?? 2).toInt();
    final int branchesPerSplit = (treeProps['branchesPerSplit'] as num? ?? 4).toInt();
    final int leavesPerTerminal = (treeProps['leavesPerTerminal'] as num? ?? 4).toInt();
    final double baseLeafSize = (treeProps['leafSize'] as num? ?? 14.0).toDouble();

    List<double> calculateSpreadAngles(int count, double totalRangeRadians) {
      final List<double> angles = [];
      if (count == 1) return [0.0];
      for (int i = 0; i < count; i++) {
        angles.add(-totalRangeRadians / 2.0 + (totalRangeRadians / (count - 1)) * i);
      }
      return angles;
    }

    void growBranch(double sx, double sy, double length, double angle, int currentDepth, double currentProgress) {
      if (currentDepth > maxDepth) return;

      double depthSegmentSize = 1.0 / (maxDepth + 1);
      double segmentStart = currentDepth * depthSegmentSize;

      if (currentProgress < segmentStart) return;
      double segmentProgress = ((currentProgress - segmentStart) / depthSegmentSize).clamp(0.0, 1.0);

      double smoothProgress = 1.0 - math.pow(1.0 - segmentProgress, 2);
      double targetLength = length * smoothProgress;

      double ex = sx + targetLength * math.cos(angle);
      double ey = sy + targetLength * math.sin(angle);

      context.save();
      context.strokeStyle = trunkColor.toJS;
      context.lineWidth = (8.0 / (currentDepth + 1)).clamp(1.5, 8.0);
      context.lineCap = 'round';
      
      context.beginPath();
      context.moveTo(sx, sy);
      context.lineTo(ex, ey);
      context.stroke();
      context.restore();

      if (segmentProgress >= 1.0) {
        if (currentDepth < maxDepth) {
          final childAngles = calculateSpreadAngles(branchesPerSplit, math.pi / 2.2);
          for (final childAngleOffset in childAngles) {
            growBranch(ex, ey, length * 0.70, angle + childAngleOffset, currentDepth + 1, currentProgress);
          }
        } else {
          double leafBloomStart = segmentStart + depthSegmentSize;
          if (currentProgress >= leafBloomStart) {
            double leafProgress = ((currentProgress - leafBloomStart) / (1.0 - leafBloomStart)).clamp(0.0, 1.0);
            final individualLeafAngles = calculateSpreadAngles(leavesPerTerminal, math.pi * 1.1);
            
            for (final leafAngleOffset in individualLeafAngles) {
              _drawProceduralLeaf(context, ex, ey, baseLeafSize, angle + leafAngleOffset, leafProgress, leafColor);
            }
          }
        }
      }
    }

    void animate(double timestamp) {
      if (_isDisposed) return;
      if (_startTime == null) _startTime = timestamp;
      final elapsed = timestamp - _startTime!;
      double progress = elapsed / durationMs;

      if (progress > 1.0) {
        final holdTime = elapsed - durationMs;
        if (holdTime < 3500) {
          progress = 1.0;
        } else if (holdTime >= 3500 && holdTime < 4000) {
          final fadeProgress = (holdTime - 3500) / 500;
          context.fillStyle = 'rgba(${_hexToRgb(backgroundColor)}, $fadeProgress)'.toJS;
          context.fillRect(0, 0, canvas.width, canvas.height);
          _animationFrameId = window.requestAnimationFrame(animate.toJS);
          return;
        } else {
          _startTime = timestamp;
          progress = 0.0;
        }
      }

      context.clearRect(0, 0, canvas.width, canvas.height);

      // FIXED: Visual offsets tracking centered cleanly to middle ground layout 
      final double groundCenterX = canvas.width * 0.50; 
      final double groundCenterY = canvas.height * 0.82;
      final double groundWidth = (canvas.width * 0.45).clamp(280.0, 600.0);

      // Render Green Base Curve Hill Anchor
      context.save();
      context.strokeStyle = groundColor.toJS;
      context.lineWidth = 5.0;
      context.lineCap = 'round';
      context.beginPath();
      context.moveTo(groundCenterX - groundWidth / 2, groundCenterY + 12);
      context.quadraticCurveTo(groundCenterX, groundCenterY - 12, groundCenterX + groundWidth / 2, groundCenterY + 12);
      context.stroke();
      context.restore();

      double calculatedBaseTrunkLen = canvas.height * trunkHeightFactor;
      growBranch(groundCenterX, groundCenterY, calculatedBaseTrunkLen, -math.pi / 2.0, 0, progress);

      _animationFrameId = window.requestAnimationFrame(animate.toJS);
    }

    _animationFrameId = window.requestAnimationFrame(animate.toJS);
  }

  void _drawProceduralLeaf(CanvasRenderingContext2D context, double x, double y, double targetSize, double angle, double progress, String color) {
    double size = targetSize * _easeOutBack(progress);
    if (size <= 0) return;

    context.save();
    context.translate(x, y);
    context.rotate(angle);
    context.fillStyle = color.toJS;
    context.beginPath();
    context.moveTo(0, 0);
    context.quadraticCurveTo(size * 0.45, -size * 0.50, size, 0);
    context.quadraticCurveTo(size * 0.45, size * 0.50, 0, 0);
    context.fill();
    context.restore();
  }

  double _easeOutBack(double x) {
    const c1 = 1.3;
    const c3 = c1 + 1;
    return 1 + c3 * math.pow(x - 1, 3) + c1 * math.pow(x - 1, 2);
  }

  String _hexToRgb(String hex) {
    String cleanHex = hex.replaceAll('#', '');
    if (cleanHex.length == 3) cleanHex = cleanHex.split('').map((c) => '$c$c').join();
    if (cleanHex.length != 6) return '255, 255, 255';
    int numVal = int.parse(cleanHex, radix: 16);
    return '${(numVal >> 16) & 0xFF}, ${(numVal >> 8) & 0xFF}, ${numVal & 0xFF}';
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (_animationFrameId != null) {
      window.cancelAnimationFrame(_animationFrameId!);
    }
  }
}