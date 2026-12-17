import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'data.dart';
import 'models.dart';
import 'theme.dart';

String money(double v) =>
    '€${v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1)}M';

const starNames = ['YAMAL', 'MBAPPÉ', 'HAALAND', 'RAPHINHA', 'VINÍCIUS'];

// ======================= BACKGROUND =======================
class AppBackground extends StatelessWidget {
  final Widget child;
  final bool showPlayers;

  const AppBackground({
    super.key,
    required this.child,
    this.showPlayers = true,
  });

  Widget _orb(
    Color color,
    double size, {
    double? top,
    double? left,
    double? right,
    double? bottom,
    int seconds = 7,
    double dy = 22,
    double alpha = 0.20,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withValues(alpha: alpha),
                color.withValues(alpha: 0),
              ],
            ),
          ),
        )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .moveY(
              begin: -dy,
              end: dy,
              duration: Duration(seconds: seconds),
              curve: Curves.easeInOut,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white,
                Color(0xFFF3F8FF),
                Color(0xFFDCE9FF),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        _orb(AppColors.sky, 360, top: -120, left: -100),
        _orb(
          AppColors.blue,
          280,
          top: 300,
          right: -140,
          seconds: 9,
          alpha: 0.12,
        ),
        _orb(
          AppColors.sky,
          320,
          bottom: 60,
          left: -120,
          seconds: 8,
          alpha: 0.16,
        ),
        const IgnorePointer(
          child: CustomPaint(painter: _LinesPainter()),
        ),
        if (showPlayers)
          const IgnorePointer(child: _PlayersBackdrop()),
        child,
      ],
    );
  }
}

class _LinesPainter extends CustomPainter {
  const _LinesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.blue.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.45),
      size.width * 0.28,
      p,
    );

    canvas.drawLine(
      Offset(0, size.height * 0.45),
      Offset(size.width, size.height * 0.45),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PlayersBackdrop extends StatelessWidget {
  const _PlayersBackdrop();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth / 5).clamp(60.0, 190.0).toDouble();

        return Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (int i = 0; i < starNames.length; i++)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PlayerFigure(
                        width: w,
                        pose: i,
                        color: AppColors.blue.withValues(alpha: 0.10),
                      ),
                      Text(
                        starNames[i],
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                          color: AppColors.blue.withValues(alpha: 0.18),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ======================= PLAYER SILHOUETTE =======================
class _Pose {
  final Offset head, sh, hip, le, lh, re, rh, lk, lf, rk, rf;
  final Offset? ball;

  const _Pose(
    this.head,
    this.sh,
    this.hip,
    this.le,
    this.lh,
    this.re,
    this.rh,
    this.lk,
    this.lf,
    this.rk,
    this.rf, [
    this.ball,
  ]);
}

const _poses = <_Pose>[
  // kicking
  _Pose(
    Offset(0.45, 0.10),
    Offset(0.47, 0.22),
    Offset(0.45, 0.52),
    Offset(0.30, 0.30),
    Offset(0.20, 0.40),
    Offset(0.62, 0.30),
    Offset(0.72, 0.22),
    Offset(0.42, 0.70),
    Offset(0.36, 0.92),
    Offset(0.62, 0.62),
    Offset(0.82, 0.72),
    Offset(0.92, 0.74),
  ),

  // running
  _Pose(
    Offset(0.50, 0.10),
    Offset(0.50, 0.22),
    Offset(0.48, 0.52),
    Offset(0.35, 0.35),
    Offset(0.30, 0.48),
    Offset(0.65, 0.32),
    Offset(0.72, 0.22),
    Offset(0.38, 0.68),
    Offset(0.25, 0.90),
    Offset(0.62, 0.70),
    Offset(0.70, 0.92),
    Offset(0.88, 0.93),
  ),

  // celebrating
  _Pose(
    Offset(0.50, 0.12),
    Offset(0.50, 0.24),
    Offset(0.50, 0.55),
    Offset(0.32, 0.16),
    Offset(0.24, 0.04),
    Offset(0.68, 0.16),
    Offset(0.76, 0.04),
    Offset(0.42, 0.74),
    Offset(0.40, 0.95),
    Offset(0.58, 0.74),
    Offset(0.60, 0.95),
  ),

  // dribbling
  _Pose(
    Offset(0.55, 0.12),
    Offset(0.53, 0.24),
    Offset(0.47, 0.53),
    Offset(0.38, 0.32),
    Offset(0.28, 0.40),
    Offset(0.66, 0.34),
    Offset(0.74, 0.45),
    Offset(0.35, 0.72),
    Offset(0.30, 0.94),
    Offset(0.58, 0.68),
    Offset(0.70, 0.86),
    Offset(0.82, 0.92),
  ),

  // volley
  _Pose(
    Offset(0.40, 0.12),
    Offset(0.43, 0.24),
    Offset(0.46, 0.54),
    Offset(0.28, 0.20),
    Offset(0.18, 0.12),
    Offset(0.60, 0.38),
    Offset(0.70, 0.46),
    Offset(0.42, 0.74),
    Offset(0.40, 0.96),
    Offset(0.66, 0.50),
    Offset(0.86, 0.36),
    Offset(0.94, 0.30),
  ),
];

class PlayerFigure extends StatelessWidget {
  final double width;
  final int pose;
  final Color color;

  const PlayerFigure({
    super.key,
    required this.width,
    required this.pose,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 1.5,
      child: CustomPaint(
        painter: _SilhouettePainter(pose, color),
      ),
    );
  }
}

class _SilhouettePainter extends CustomPainter {
  final int index;
  final Color color;

  const _SilhouettePainter(this.index, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final pose = _poses[index % _poses.length];

    Offset s(Offset o) =>
        Offset(o.dx * size.width, o.dy * size.height);

    final limb = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.width * 0.085;

    final torso = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width * 0.17;

    final fill = Paint()..color = color;

    void chain(List<Offset> pts) {
      final path = Path()
        ..moveTo(s(pts[0]).dx, s(pts[0]).dy);

      for (int i = 1; i < pts.length; i++) {
        path.lineTo(s(pts[i]).dx, s(pts[i]).dy);
      }

      canvas.drawPath(path, limb);
    }

    chain([pose.sh, pose.le, pose.lh]);
    chain([pose.sh, pose.re, pose.rh]);
    chain([pose.hip, pose.lk, pose.lf]);
    chain([pose.hip, pose.rk, pose.rf]);

    canvas.drawLine(s(pose.sh), s(pose.hip), torso);
    canvas.drawCircle(s(pose.head), size.width * 0.085, fill);

    if (pose.ball != null) {
      canvas.drawCircle(
        s(pose.ball!),
        size.width * 0.055,
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SilhouettePainter old) =>
      old.index != index || old.color != color;
}

// ======================= CHAMPIONS LEAGUE EMBLEM =======================
Path _starPath(Offset c, double outer) {
  final inner = outer * 0.42;
  final path = Path();

  for (int i = 0; i < 10; i++) {
    final rad = i.isEven ? outer : inner;
    final a = -math.pi / 2 + i * math.pi / 5;

    final p = Offset(
      c.dx + rad * math.cos(a),
      c.dy + rad * math.sin(a),
    );

    if (i == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }

  path.close();
  return path;
}

class UclLogo extends StatelessWidget {
  final double size;

  const UclLogo({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _UclPainter()),
    );
  }
}

class _UclPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    canvas.drawCircle(c, r, Paint()..color = AppColors.navy);
    canvas.drawCircle(c, r * 0.90, Paint()..color = Colors.white);

    final navy = Paint()..color = AppColors.navy;

    final pent = Path();

    for (int i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;

      final p = Offset(
        c.dx + r * 0.30 * math.cos(a),
        c.dy + r * 0.30 * math.sin(a),
      );

      if (i == 0) {
        pent.moveTo(p.dx, p.dy);
      } else {
        pent.lineTo(p.dx, p.dy);
      }
    }

    pent.close();
    canvas.drawPath(pent, navy);

    final line = Paint()
      ..color = AppColors.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.05;

    for (int i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;

      final inner = Offset(
        c.dx + r * 0.30 * math.cos(a),
        c.dy + r * 0.30 * math.sin(a),
      );

      final outer = Offset(
        c.dx + r * 0.62 * math.cos(a),
        c.dy + r * 0.62 * math.sin(a),
      );

      canvas.drawLine(inner, outer, line);
      canvas.drawPath(_starPath(outer, r * 0.19), navy);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
// ======================= CARDS =======================
class AppCard extends StatelessWidget {
  final Widget child;
  final double padding;
  final Gradient? gradient;
  final Color? color;
  final VoidCallback? onTap;
  final double radius;

  const AppCard({
    super.key,
    required this.child,
    this.padding = 12,
    this.gradient,
    this.color,
    this.onTap,
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: gradient == null
            ? (color ?? Colors.white.withValues(alpha: 0.92))
            : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: child,
          ),
        ),
      ),
    );
  }
}

class PlayerCard extends StatelessWidget {
  final Player player;
  final bool mine;
  final int pose;

  const PlayerCard({
    super.key,
    required this.player,
    required this.mine,
    this.pose = 0,
  });

  @override
  Widget build(BuildContext context) {
    final shadow = mine ? AppColors.blue : AppColors.red;

    return Container(
      height: 190,
      decoration: BoxDecoration(
        gradient: mine
            ? AppColors.blueGradient
            : AppColors.redGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: shadow.withValues(alpha: 0.30),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned(
              right: -6,
              bottom: -4,
              child: PlayerFigure(
                width: 92,
                pose: pose,
                color: Colors.white.withValues(alpha: 0.26),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${player.rating}',
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    player.position.label,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    player.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      ClubCrest(player.club, size: 18),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          player.club,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================= CLUB CREST =======================
class ClubCrest extends StatelessWidget {
  final String club;
  final double size;

  const ClubCrest(
    this.club, {
    super.key,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    final i = infoOf(club);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: i.bg,
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.12),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        i.short,
        style: TextStyle(
          color: i.fg,
          fontWeight: FontWeight.w900,
          fontSize: size * 0.3,
        ),
      ),
    );
  }
}

// ======================= PITCH (green) =======================
class PitchToken {
  final Player player;
  final VoidCallback? onTap;
  final bool offPos;

  const PitchToken(
    this.player, {
    this.onTap,
    this.offPos = false,
  });
}

class PitchView extends StatelessWidget {
  final List<List<PitchToken>> rows;
  final double height;

  const PitchView({
    super.key,
    required this.rows,
    this.height = 440,
  });

  Widget _token(PitchToken t) {
    final p = t.player;

    return GestureDetector(
      onTap: t.onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.navy,
                  border: Border.all(
                    color: p.position.color,
                    width: 2.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  '${p.rating}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
              ),
              if (t.offPos)
                Positioned(
                  right: -3,
                  top: -3,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF9F43),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.priority_high_rounded,
                      size: 9,
                      color: Colors.black,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Container(
            constraints: const BoxConstraints(maxWidth: 56),
            padding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 1,
            ),
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              p.lastName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF14943F),
              Color(0xFF0B6B2E),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(
                painter: PitchPainter(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 18,
                horizontal: 4,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final row in rows)
                    Row(
                      children: [
                        for (final t in row)
                          Expanded(
                            child: Center(
                              child: _token(t),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PitchPainter extends CustomPainter {
  const PitchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stripe = Paint()
      ..color = Colors.white.withValues(alpha: 0.05);

    final h = size.height / 10;

    for (int i = 0; i < 10; i += 2) {
      canvas.drawRect(
        Rect.fromLTWH(0, i * h, size.width, h),
        stripe,
      );
    }

    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final r = Rect.fromLTWH(
      10,
      10,
      size.width - 20,
      size.height - 20,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        r,
        const Radius.circular(6),
      ),
      line,
    );

    canvas.drawLine(
      Offset(r.left, size.height / 2),
      Offset(r.right, size.height / 2),
      line,
    );

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      36,
      line,
    );

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      2.5,
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );

    final bw = size.width * 0.5;

    canvas.drawRect(
      Rect.fromLTWH(
        (size.width - bw) / 2,
        r.top,
        bw,
        58,
      ),
      line,
    );

    canvas.drawRect(
      Rect.fromLTWH(
        (size.width - bw) / 2,
        r.bottom - 58,
        bw,
        58,
      ),
      line,
    );

    final sw = size.width * 0.25;

    canvas.drawRect(
      Rect.fromLTWH(
        (size.width - sw) / 2,
        r.top,
        sw,
        22,
      ),
      line,
    );

    canvas.drawRect(
      Rect.fromLTWH(
        (size.width - sw) / 2,
        r.bottom - 22,
        sw,
        22,
      ),
      line,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
// ======================= SIDE NAV (left, vertical) =======================

class NavItem {
  final IconData icon;
  final String label;

  const NavItem(this.icon, this.label);
}

class SideNav extends StatelessWidget {
  final String club; // ADDED: fixed missing club parameter
  final int index;
  final ValueChanged<int> onTap;
  final List<NavItem> items;

  const SideNav({
    super.key,
    required this.club,
    required this.index,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 0, 8),
      child: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 54,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.blue.withValues(alpha: 0.14),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClubCrest(club, size: 32),
                const SizedBox(height: 8),

                for (int i = 0; i < items.length; i++)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: AnimatedContainer(
                      duration: 250.ms,
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        gradient: i == index
                            ? AppColors.blueGradient
                            : null,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            items[i].icon,
                            size: 19,
                            color: i == index
                                ? Colors.white
                                : AppColors.textDim,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            items[i].label,
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                              color: i == index
                                  ? Colors.white
                                  : AppColors.textDim,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ======================= OTHER WIDGETS =======================

void showSnack(
  BuildContext context,
  String msg, {
  bool error = false,
}) {
  final m = ScaffoldMessenger.of(context);

  m.hideCurrentSnackBar();

  m.showSnackBar(
    SnackBar(
      content: Text(
        msg,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: Colors.white,
        ),
      ),
      backgroundColor: error ? AppColors.red : AppColors.navy,
      margin: const EdgeInsets.fromLTRB(70, 0, 12, 16),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 14,
            decoration: BoxDecoration(
              gradient: AppColors.blueGradient,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const StatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: 10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 15),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textDim,
              fontSize: 9.5,
            ),
          ),
        ],
      ),
    );
  }
}

class RatingBadge extends StatelessWidget {
  final int rating;
  final double size;

  const RatingBadge(
    this.rating, {
    super.key,
    this.size = 38,
  });

  Color get _color {
    if (rating >= 88) return const Color(0xFFB7791F);
    if (rating >= 84) return AppColors.green;
    if (rating >= 80) return AppColors.blue;
    return const Color(0xFFEA580C);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(
          color: _color.withValues(alpha: 0.7),
          width: 1.4,
        ),
      ),
      child: Text(
        '$rating',
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w800,
          fontSize: size * 0.4,
          color: _color,
        ),
      ),
    );
  }
}

class PositionTag extends StatelessWidget {
  final Position position;

  const PositionTag(this.position, {super.key});

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(position.color);

    final dark = hsl
        .withLightness(
          (hsl.lightness * 0.62).clamp(0.0, 1.0).toDouble(),
        )
        .toColor();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: position.color.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        position.short,
        style: TextStyle(
          color: dark,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class FormChip extends StatelessWidget {
  final String letter;

  const FormChip(this.letter, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = letter == 'W'
        ? AppColors.green
        : (letter == 'D' ? AppColors.gold : AppColors.red);

    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: 0.8),
        ),
      ),
      child: Text(
        letter,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
      ),
    );
  }
}