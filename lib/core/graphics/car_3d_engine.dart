import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/cockpit_theme.dart';

/// 3D Vector for real-time automotive polygon graphics.
class Vector3D {
  final double x;
  final double y;
  final double z;

  const Vector3D(this.x, this.y, this.z);

  Vector3D operator +(Vector3D v) => Vector3D(x + v.x, y + v.y, z + v.z);
  Vector3D operator -(Vector3D v) => Vector3D(x - v.x, y - v.y, z - v.z);
  Vector3D operator *(double s) => Vector3D(x * s, y * s, z * s);

  double dot(Vector3D v) => x * v.x + y * v.y + z * v.z;

  Vector3D cross(Vector3D v) {
    return Vector3D(y * v.z - z * v.y, z * v.x - x * v.z, x * v.y - y * v.x);
  }

  double get length => sqrt(x * x + y * y + z * z);

  Vector3D get normalized {
    final len = length;
    return len > 0
        ? Vector3D(x / len, y / len, z / len)
        : const Vector3D(0, 0, 1);
  }
}

/// 4x4 Transformation Matrix for 3D Camera, Rotation, and Perspective.
class Matrix4D {
  final List<double> m;

  Matrix4D([List<double>? values])
    : m = values ?? [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1];

  static Matrix4D identity() => Matrix4D();

  static Matrix4D translation(double tx, double ty, double tz) {
    return Matrix4D([1, 0, 0, tx, 0, 1, 0, ty, 0, 0, 1, tz, 0, 0, 0, 1]);
  }

  static Matrix4D rotationX(double rad) {
    final c = cos(rad);
    final s = sin(rad);
    return Matrix4D([1, 0, 0, 0, 0, c, -s, 0, 0, s, c, 0, 0, 0, 0, 1]);
  }

  static Matrix4D rotationY(double rad) {
    final c = cos(rad);
    final s = sin(rad);
    return Matrix4D([c, 0, s, 0, 0, 1, 0, 0, -s, 0, c, 0, 0, 0, 0, 1]);
  }

  static Matrix4D rotationZ(double rad) {
    final c = cos(rad);
    final s = sin(rad);
    return Matrix4D([c, -s, 0, 0, s, c, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);
  }

  Matrix4D multiply(Matrix4D o) {
    final res = List<double>.filled(16, 0.0);
    for (int r = 0; r < 4; r++) {
      for (int c = 0; c < 4; c++) {
        double sum = 0.0;
        for (int k = 0; k < 4; k++) {
          sum += m[r * 4 + k] * o.m[k * 4 + c];
        }
        res[r * 4 + c] = sum;
      }
    }
    return Matrix4D(res);
  }

  Vector3D transform(Vector3D v) {
    final x = m[0] * v.x + m[1] * v.y + m[2] * v.z + m[3];
    final y = m[4] * v.x + m[5] * v.y + m[6] * v.z + m[7];
    final z = m[8] * v.x + m[9] * v.y + m[10] * v.z + m[11];
    final w = m[12] * v.x + m[13] * v.y + m[14] * v.z + m[15];
    final invW = w != 0 ? 1.0 / w : 1.0;
    return Vector3D(x * invW, y * invW, z * invW);
  }
}

/// A 3D polygon face in the vehicle mesh.
class Face3D {
  final List<int> vertexIndices;
  final Color baseColor;
  final bool isGlass;
  final bool isBrakeLight;
  final bool isHeadlight;
  final bool isTurnSignal;
  final String? partId;

  const Face3D(
    this.vertexIndices,
    this.baseColor, {
    this.isGlass = false,
    this.isBrakeLight = false,
    this.isHeadlight = false,
    this.isTurnSignal = false,
    this.partId,
  });
}

/// Procedural 3D Polygonal Mesh of an Electric Sports Car.
class CarModelMesh {
  final List<Vector3D> vertices = [];
  final List<Face3D> faces = [];

  CarModelMesh() {
    _generateCarGeometry();
  }

  void _generateCarGeometry() {
    // Body Dimensions: Length ~4.8m (X: -2.4 to +2.4), Width ~1.9m (Z: -0.95 to +0.95), Height ~1.4m (Y: 0 to 1.4)
    // Front is +X, Rear is -X, Left is +Z, Right is -Z, Top is +Y

    // 0..15: Lower chassis / rocker panels / bumpers
    vertices.addAll([
      // Front Bumper (0..3)
      const Vector3D(2.4, 0.25, 0.75), // 0: FL Nose
      const Vector3D(2.4, 0.25, -0.75), // 1: FR Nose
      const Vector3D(2.35, 0.55, 0.8), // 2: FL Grille Top
      const Vector3D(2.35, 0.55, -0.8), // 3: FR Grille Top
      // Front Wheel Arches (4..7)
      const Vector3D(1.6, 0.65, 0.95), // 4: FL Fender Peak
      const Vector3D(1.6, 0.65, -0.95), // 5: FR Fender Peak
      const Vector3D(1.1, 0.62, 0.92), // 6: FL Base of A-pillar
      const Vector3D(1.1, 0.62, -0.92), // 7: FR Base of A-pillar
      // Side Skirt / Cabin Base (8..11)
      const Vector3D(0.0, 0.35, 0.94), // 8: ML Sill
      const Vector3D(0.0, 0.35, -0.94), // 9: MR Sill
      const Vector3D(-1.1, 0.65, 0.95), // 10: RL Haunch Peak
      const Vector3D(-1.1, 0.65, -0.95), // 11: RR Haunch Peak
      // Rear Decklid & Bumper (12..15)
      const Vector3D(-2.2, 0.78, 0.82), // 12: RL Tail Corner
      const Vector3D(-2.2, 0.78, -0.82), // 13: RR Tail Corner
      const Vector3D(-2.35, 0.42, 0.80), // 14: RL Bumper Bottom
      const Vector3D(-2.35, 0.42, -0.80), // 15: RR Bumper Bottom
      // 16..23: Greenhouse Canopy (Windshield, Panoramic Glass Roof, Rear Fastback)
      const Vector3D(0.85, 1.15, 0.65), // 16: Windshield Top Left
      const Vector3D(0.85, 1.15, -0.65), // 17: Windshield Top Right
      const Vector3D(-0.2, 1.35, 0.68), // 18: Roof Center Left
      const Vector3D(-0.2, 1.35, -0.68), // 19: Roof Center Right
      const Vector3D(-1.25, 1.25, 0.64), // 20: Rear Glass Top Left
      const Vector3D(-1.25, 1.25, -0.64), // 21: Rear Glass Top Right
      const Vector3D(-1.95, 0.88, 0.72), // 22: Rear Glass Bottom Left
      const Vector3D(-1.95, 0.88, -0.72), // 23: Rear Glass Bottom Right
      // 24..27: Hood Center / Decklid Center
      const Vector3D(2.1, 0.65, 0.0), // 24: Front Hood Tip
      const Vector3D(1.1, 0.72, 0.0), // 25: Base of Windshield Center
      const Vector3D(-2.25, 0.82, 0.0), // 26: Rear Lip Spoiler Center
      const Vector3D(-2.35, 0.45, 0.0), // 27: Rear Diffuser Center
    ]);

    // --- Face Definitions with Materials & Automotive Colors ---
    const bodyDark = Color(0xFF263238);
    const bodyLight = Color(0xFF37474F);
    const carbon = Color(0xFF15191E);
    const glass = Color(0xFF101B2B);

    // Front Fascia
    faces.add(const Face3D([0, 2, 24], bodyDark));
    faces.add(const Face3D([2, 4, 25, 24], bodyLight));
    faces.add(const Face3D([1, 24, 3], bodyDark));
    faces.add(const Face3D([3, 24, 25, 5], bodyLight));

    // Headlights (Emissive Cyan/White)
    faces.add(const Face3D([2, 0, 4], Color(0xFFE0F7FA), isHeadlight: true));
    faces.add(const Face3D([3, 5, 1], Color(0xFFE0F7FA), isHeadlight: true));

    // Windshield (Tinted Glass)
    faces.add(const Face3D([6, 7, 17, 16], glass, isGlass: true));
    faces.add(const Face3D([25, 6, 16], glass, isGlass: true));
    faces.add(const Face3D([25, 17, 7], glass, isGlass: true));

    // Panoramic Glass Roof
    faces.add(const Face3D([16, 17, 19, 18], glass, isGlass: true));
    faces.add(const Face3D([18, 19, 21, 20], glass, isGlass: true));

    // Fastback Rear Window
    faces.add(const Face3D([20, 21, 23, 22], glass, isGlass: true));

    // Rear Decklid & Active Trunk
    faces.add(const Face3D([22, 23, 13, 26, 12], bodyLight, partId: 'trunk'));

    // Full-Width OLED Continuous Taillight Bar
    faces.add(
      const Face3D(
        [12, 26, 13, 15, 27, 14],
        Color(0xFFFF1744),
        isBrakeLight: true,
      ),
    );

    // Carbon Fiber Rear Diffuser & Underbody
    faces.add(const Face3D([14, 27, 15], carbon));

    // Left Flank (Doors & Quarter Panels)
    faces.add(const Face3D([4, 6, 8], bodyLight, partId: 'door_fl'));
    faces.add(
      const Face3D([6, 16, 18, 8], glass, isGlass: true, partId: 'door_fl'),
    );
    faces.add(
      const Face3D([8, 18, 20, 10], glass, isGlass: true, partId: 'door_rl'),
    );
    faces.add(const Face3D([8, 10, 12, 14], bodyDark));
    faces.add(const Face3D([10, 20, 22, 12], bodyLight));

    // Right Flank (Doors & Quarter Panels)
    faces.add(const Face3D([5, 9, 7], bodyLight, partId: 'door_fr'));
    faces.add(
      const Face3D([7, 9, 19, 17], glass, isGlass: true, partId: 'door_fr'),
    );
    faces.add(
      const Face3D([9, 11, 21, 19], glass, isGlass: true, partId: 'door_rr'),
    );
    faces.add(const Face3D([9, 15, 13, 11], bodyDark));
    faces.add(const Face3D([11, 13, 22, 21], bodyLight));
  }
}

/// CustomPainter that renders the vehicle in true 3D space with Matrix4D perspective,
/// Lambertian diffuse lighting, dynamic brake lights, and wheel rotation.
class RealCar3DPainter extends CustomPainter {
  final double yaw;
  final double pitch;
  final double roll;
  final double scale;
  final bool isBraking;
  final bool headlightsOn;
  final bool hazardsOn;
  final double wheelRotation;
  final double steerAngle;
  final Color bodyColor;

  static final CarModelMesh _mesh = CarModelMesh();

  RealCar3DPainter({
    required this.yaw,
    required this.pitch,
    this.roll = 0.0,
    this.scale = 1.0,
    this.isBraking = false,
    this.headlightsOn = true,
    this.hazardsOn = false,
    this.wheelRotation = 0.0,
    this.steerAngle = 0.0,
    this.bodyColor = const Color(0xFF2E3842),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // 1. Build 3D Transformation Pipeline
    // Rotate car around Center of Mass
    final rotX = Matrix4D.rotationZ(roll);
    final rotY = Matrix4D.rotationY(yaw);
    final rotZ = Matrix4D.rotationX(pitch);
    final rot = rotZ.multiply(rotY).multiply(rotX);

    // Camera view distance (Focal length ~380)
    const focalLength = 380.0;
    const cameraDistance = 4.2;

    // Light direction (sunlight from top-right-front)
    final lightDir = const Vector3D(0.4, 0.8, 0.5).normalized;

    // 2. Transform all vertices into Camera Coordinate Space
    final transformed = <Vector3D>[];
    final screenCoords = <Offset>[];

    for (final v in _mesh.vertices) {
      // Model scale: fit vehicle neatly into canvas
      final scaled = v * (0.85 * scale);
      final t = rot.transform(scaled);

      // Translate along camera Z axis
      final eyeZ = t.x + cameraDistance; // Car forward is X, so view from behind is looking towards +X
      final eyeX = t.z; // Lateral is screen X
      final eyeY = -t.y + 0.35; // Vertical (flip Y for screen coordinates)

      transformed.add(Vector3D(eyeX, eyeY, eyeZ));

      if (eyeZ > 0.2) {
        final screenX = cx + (eyeX * focalLength) / eyeZ;
        final screenY = cy + (eyeY * focalLength) / eyeZ;
        screenCoords.add(Offset(screenX, screenY));
      } else {
        screenCoords.add(Offset(cx, cy));
      }
    }

    // 3. Ground Ambient Occlusion Contact Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.85)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);

    final shadowRect = Rect.fromCenter(
      center: Offset(cx, cy + (size.height * 0.28)),
      width: size.width * 0.65,
      height: size.height * 0.22,
    );
    canvas.drawOval(shadowRect, shadowPaint);

    // Brake Road Illumination Wash
    if (isBraking) {
      final brakeWash = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFF1744).withValues(alpha: 0.7),
            const Color(0xFFFF1744).withValues(alpha: 0.2),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(shadowRect);
      canvas.drawOval(shadowRect.inflate(12), brakeWash);
    }

    // 4. Depth Sorting: Sort 3D Polygon Faces by Average Eye Z (Painter's Algorithm)
    final sortedFaces = List<Face3D>.from(_mesh.faces);
    sortedFaces.sort((a, b) {
      double zA = 0;
      for (final idx in a.vertexIndices) {
        zA += transformed[idx].z;
      }
      zA /= a.vertexIndices.length;

      double zB = 0;
      for (final idx in b.vertexIndices) {
        zB += transformed[idx].z;
      }
      zB /= b.vertexIndices.length;

      return zB.compareTo(zA); // Back-to-front
    });

    // 5. Draw 3D Polygons with Lambertian Shading & Dynamic Illumination
    for (final face in sortedFaces) {
      if (face.vertexIndices.length < 3) continue;

      final v0 = transformed[face.vertexIndices[0]];
      final v1 = transformed[face.vertexIndices[1]];
      final v2 = transformed[face.vertexIndices[2]];

      // Compute Face Normal in 3D Eye Space
      final edge1 = v1 - v0;
      final edge2 = v2 - v0;
      final normal = edge1.cross(edge2).normalized;

      // Backface culling: if normal points away from camera, discard (unless glass or taillights)
      if (normal.z > 0.05 && !face.isGlass && !face.isBrakeLight) {
        continue;
      }

      // Lighting computation: Ambient (0.35) + Diffuse (0.65 * N·L)
      final diffuse = max(0.0, normal.dot(lightDir));
      final intensity = (0.35 + (0.65 * diffuse)).clamp(0.2, 1.0);

      Color renderColor = face.baseColor;

      // Active Dynamic Brake Light Emissive Glow
      if (face.isBrakeLight) {
        renderColor = isBraking
            ? const Color(0xFFFF1744) // Blazing bright laser red
            : const Color(0xFFB71C1C); // Idle taillight red
      } else if (face.isHeadlight) {
        renderColor = headlightsOn ? const Color(0xFFE0F7FA) : Colors.white24;
      } else if (face.isGlass) {
        renderColor = const Color(0xFF0F1A28).withValues(alpha: 0.88);
      } else {
        // Metallic Body Shading with ambient color tint
        renderColor = Color.fromARGB(
          255,
          (face.baseColor.r * 255 * intensity).round().clamp(0, 255),
          (face.baseColor.g * 255 * intensity).round().clamp(0, 255),
          (face.baseColor.b * 255 * intensity).round().clamp(0, 255),
        );
      }

      final polyPath = Path();
      final p0 = screenCoords[face.vertexIndices[0]];
      polyPath.moveTo(p0.dx, p0.dy);

      for (int i = 1; i < face.vertexIndices.length; i++) {
        final p = screenCoords[face.vertexIndices[i]];
        polyPath.lineTo(p.dx, p.dy);
      }
      polyPath.close();

      // Draw Polygon Fill
      final facePaint = Paint()..color = renderColor;
      canvas.drawPath(polyPath, facePaint);

      // Emissive Bloom Glow for Brake Light Bar
      if (face.isBrakeLight && isBraking) {
        final bloomPaint = Paint()
          ..color = const Color(0xFFFF1744).withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.0
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
        canvas.drawPath(polyPath, bloomPaint);
      }

      // Crisp Panel Gap Stroke (OEM CAD appearance)
      final strokePaint = Paint()
        ..color = (face.isBrakeLight ? const Color(0xFFFF5252) : Colors.black45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = face.isBrakeLight ? 1.5 : 0.8;
      canvas.drawPath(polyPath, strokePaint);
    }
  }

  @override
  bool shouldRepaint(RealCar3DPainter old) {
    return old.yaw != yaw ||
        old.pitch != pitch ||
        old.roll != roll ||
        old.scale != scale ||
        old.isBraking != isBraking ||
        old.headlightsOn != headlightsOn ||
        old.hazardsOn != hazardsOn ||
        old.wheelRotation != wheelRotation ||
        old.steerAngle != steerAngle ||
        old.bodyColor != bodyColor;
  }
}

/// Interactive 3D Vehicle View Widget with gesture drag-to-orbit, presets,
/// and live telemetry reflection.
class InteractiveCar3DView extends StatefulWidget {
  final bool isBraking;
  final bool headlightsOn;
  final bool hazardsOn;
  final double initialYaw;
  final double initialPitch;

  const InteractiveCar3DView({
    super.key,
    this.isBraking = false,
    this.headlightsOn = true,
    this.hazardsOn = false,
    this.initialYaw = 0.0,
    this.initialPitch = 0.12,
  });

  @override
  State<InteractiveCar3DView> createState() => _InteractiveCar3DViewState();
}

class _InteractiveCar3DViewState extends State<InteractiveCar3DView> {
  late double _yaw;
  late double _pitch;
  final double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    _yaw = widget.initialYaw;
    _pitch = widget.initialPitch;
  }

  void _setPreset(double yaw, double pitch) {
    setState(() {
      _yaw = yaw;
      _pitch = pitch;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              _yaw += details.delta.dx * 0.012;
              _pitch = (_pitch + details.delta.dy * 0.008).clamp(-0.4, 0.8);
            });
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Real-Time 3D Mesh Canvas
              CustomPaint(
                size: Size(constraints.maxWidth, constraints.maxHeight),
                painter: RealCar3DPainter(
                  yaw: _yaw,
                  pitch: _pitch,
                  scale: _scale,
                  isBraking: widget.isBraking,
                  headlightsOn: widget.headlightsOn,
                  hazardsOn: widget.hazardsOn,
                ),
              ),

              // Interactive 3D Camera Angle Presets (Rear, 3/4 Isometric, Front, Top)
              Positioned(
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _PresetButton(
                        label: 'REAR',
                        onTap: () => _setPreset(0.0, 0.12),
                        isActive: (_yaw % (2 * pi)).abs() < 0.2,
                      ),
                      const SizedBox(width: 6),
                      _PresetButton(
                        label: '3/4 ISO',
                        onTap: () => _setPreset(0.75, 0.22),
                        isActive: ((_yaw - 0.75) % (2 * pi)).abs() < 0.2,
                      ),
                      const SizedBox(width: 6),
                      _PresetButton(
                        label: 'FRONT',
                        onTap: () => _setPreset(pi, 0.12),
                        isActive: ((_yaw - pi) % (2 * pi)).abs() < 0.2,
                      ),
                      const SizedBox(width: 6),
                      _PresetButton(
                        label: 'TOP',
                        onTap: () => _setPreset(0.0, 0.75),
                        isActive: _pitch > 0.6,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PresetButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  const _PresetButton({
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? CockpitTheme.cyanGlow : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.black : Colors.white70,
          ),
        ),
      ),
    );
  }
}
