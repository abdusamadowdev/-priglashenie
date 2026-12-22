import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'music.dart';
import 'open_link.dart';

// ───────── Маълумоти даъватнома ─────────
const String groom = 'Хамидулло';
const String bride = 'Хосият';
const String venue = 'Ресторан «Дидор»';
const String address = 'г. Душанбе, ул. Рахмона Набиева, 26';

/// Роҳ то тарабхона (Google Maps).
const String routeUrl =
    'https://www.google.com/maps/dir/?api=1&destination=38.5564425,68.7568261';
const String timeText = 'в 18:00';

/// Санаи тӯй. Масалан: DateTime(2027, 1, 20, 18, 0).
final DateTime weddingDate = DateTime(2026, 12, 28, 18, 0);

/// Мусиқа. Барои иваз: файлро ба assets/music/ гузоред ва номашро ин ҷо нависед.
const String musicAsset = 'assets/music/music.mp3';

/// Барномаи рӯз: вақт, ном, нишона.
const List<(String, String, IconData)> schedule = [
  ('17:50', 'Сбор гостей', Icons.groups_outlined),
  ('18:00', 'Начало мероприятия', Icons.restaurant),
  ('18:20', 'Фотосессия с невестой и гостями', Icons.photo_camera_outlined),
  ('18:30', 'Музыка и танцы', Icons.music_note),
  ('19:40', 'Поздравления близких', Icons.mic_none),
  ('20:20', 'Сладкий момент вечера — разрезание торта', Icons.cake_outlined),
  ('21:00', 'Завершение вечера', Icons.celebration_outlined),
];

// ───────── Рангҳо (мисли даъватномаи намуна) ─────────
const Color cBg = Color(0xFFF4E9EC);
const Color cCard = Color(0xFFFFFAF8);
const Color cInk = Color(0xFF3D2633);
const Color cSoft = Color(0xFF7D6070);
const Color cAccent = Color(0xFF724C63);
const Color cLine = Color(0xFFE2CDD6);
const Color cEnvelope = cAccent; // конверт

TextStyle serif(
  double size, {
  double weight = 500,
  Color color = cInk,
  bool italic = false,
}) => TextStyle(
  fontFamily: 'Cormorant',
  fontSize: size,
  color: color,
  height: 1.45,
  fontStyle: italic ? FontStyle.italic : FontStyle.normal,
  fontVariations: [FontVariation('wght', weight)],
  fontFeatures: const [FontFeature.liningFigures()],
);

TextStyle script(double size, {Color color = cAccent}) => TextStyle(
  fontFamily: 'GreatVibes',
  fontSize: size,
  color: color,
  height: 1.1,
);

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Приглашение — $groom и $bride',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      theme: ThemeData(
        scaffoldBackgroundColor: cCard,
        colorScheme: ColorScheme.fromSeed(seedColor: cEnvelope),
        fontFamily: 'Cormorant',
      ),
      home: const InvitePage(),
    );
  }
}

class InvitePage extends StatefulWidget {
  const InvitePage({super.key});

  @override
  State<InvitePage> createState() => _InvitePageState();
}

class _InvitePageState extends State<InvitePage> with TickerProviderStateMixin {
  late final AnimationController _flap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _opened = false;
  bool _playing = false;

  void _toggleMusic() {
    _playing ? pauseMusic() : playMusic(musicAsset);
    setState(() => _playing = !_playing);
  }

  Future<void> _open() async {
    if (_opened) return;
    playMusic(musicAsset);
    setState(() {
      _opened = true;
      _playing = true;
    });
    await _flap.forward();
    await _reveal.forward();
    if (mounted) setState(() {}); // конвертро аз экран мебарорем
  }

  @override
  void dispose() {
    pauseMusic();
    _flap.dispose();
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Даъватнома
          FadeTransition(
            opacity: _reveal,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, .04), end: Offset.zero)
                  .animate(
                    CurvedAnimation(parent: _reveal, curve: Curves.easeOut),
                  ),
              child: SafeArea(
                child: InviteCard(
                  playing: _playing,
                  onToggleMusic: _toggleMusic,
                ),
              ),
            ),
          ),
          // Конверт
          if (!_reveal.isCompleted)
            AnimatedBuilder(
              animation: _reveal,
              builder: (_, child) =>
                  Opacity(opacity: 1 - _reveal.value, child: child),
              child: Container(
                color: cBg,
                alignment: Alignment.center,
                child: GestureDetector(
                  onTap: _open,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Envelope(flap: _flap),
                      const SizedBox(height: 22),
                      Text(
                        'Нажмите, чтобы открыть',
                        style: serif(19, color: cSoft, italic: true),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ───────── Конверт ─────────
class Envelope extends StatelessWidget {
  const Envelope({super.key, required this.flap});
  final Animation<double> flap;

  @override
  Widget build(BuildContext context) {
    final w = math.min(320.0, MediaQuery.sizeOf(context).width * .82);
    final h = w / 1.45;
    return SizedBox(
      width: w,
      height: h,
      child: AnimatedBuilder(
        animation: flap,
        builder: (_, _) {
          final t = flap.value;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: cEnvelope,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x553C192D),
                      blurRadius: 40,
                      offset: Offset(0, 20),
                    ),
                  ],
                ),
                child: CustomPaint(painter: _EnvelopeLines(), size: Size(w, h)),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: h * .58,
                child: Transform(
                  alignment: Alignment.topCenter,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, .0015)
                    ..rotateX(math.pi * t),
                  child: ClipPath(
                    clipper: _FlapClipper(),
                    child: Container(
                      color: Color.lerp(cEnvelope, Colors.black, .15),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: w / 2 - 33,
                top: h * .58 - 33,
                child: Opacity(
                  opacity: (1 - t * 2).clamp(0.0, 1.0),
                  child: Container(
                    width: 66,
                    height: 66,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF1DDE6),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x40000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text('Х&Х', style: script(26, color: cEnvelope)),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FlapClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(0, 0)
    ..lineTo(s.width, 0)
    ..lineTo(s.width / 2, s.height)
    ..close();
  @override
  bool shouldReclip(_) => false;
}

class _EnvelopeLines extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: .14)
      ..strokeWidth = 1;
    c.drawLine(Offset(0, s.height), Offset(s.width / 2, s.height * .5), p);
    c.drawLine(
      Offset(s.width, s.height),
      Offset(s.width / 2, s.height * .5),
      p,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// ───────── Корти даъватнома ─────────
class InviteCard extends StatelessWidget {
  const InviteCard({
    super.key,
    required this.playing,
    required this.onToggleMusic,
  });
  final bool playing;
  final VoidCallback onToggleMusic;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 28, 16, 48),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                const Vine(),
                const SizedBox(height: 18),
                Text(
                  'Приглашение на свадьбу',
                  textAlign: TextAlign.center,
                  style: serif(20, color: cSoft, italic: true),
                ),
                const SizedBox(height: 10),
                FittedBox(child: Text(groom, style: script(68))),
                Text('&', style: script(34, color: cSoft)),
                FittedBox(child: Text(bride, style: script(68))),
                const SizedBox(height: 14),
                Text(
                  '${_formatDate(weddingDate)} г.',
                  style: serif(26, weight: 700, color: cAccent),
                ),
                Text(timeText, style: serif(22, weight: 600, color: cSoft)),
                const SizedBox(height: 24),
                Container(
                  width: 240,
                  height: 240,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: cAccent.withValues(alpha: .5)),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/rings.png',
                      fit: BoxFit.cover,
                      alignment: const Alignment(0.15, 0),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Text(
                    'Дорогие гости! С огромной радостью и искренним теплом приглашаем '
                    'вас разделить с нами один из самых счастливых дней нашей жизни. '
                    'Ваше присутствие будет для нас большой честью.',
                    textAlign: TextAlign.center,
                    style: serif(18),
                  ),
                ),
                const SizedBox(height: 40),
                const Schedule(),
                const SizedBox(height: 40),
                const VenueCard(),
                const SizedBox(height: 32),
                Text(
                  'Ждём вас!',
                  textAlign: TextAlign.center,
                  style: script(34),
                ),
                const SizedBox(height: 14),
                Transform.flip(flipY: true, child: const Vine()),
                if (musicSupported) ...[
                  const SizedBox(height: 12),
                  MusicBars(playing: playing, onTap: onToggleMusic),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _formatDate(DateTime d) {
    const months = [
      'января',
      'февраля',
      'марта',
      'апреля',
      'мая',
      'июня',
      'июля',
      'августа',
      'сентября',
      'октября',
      'ноября',
      'декабря',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

// ───────── Барномаи рӯз ─────────
class Schedule extends StatelessWidget {
  const Schedule({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Программа дня',
          textAlign: TextAlign.center,
          style: serif(34, weight: 600),
        ),
        const SizedBox(width: 180, child: Vine()),
        const SizedBox(height: 18),
        Stack(
          children: [
            const Positioned(
              left: 7,
              top: 12,
              bottom: 12,
              child: SizedBox(width: 1, child: ColoredBox(color: cLine)),
            ),
            Column(
              children: [
                for (final (time, title, icon) in schedule)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 15,
                          height: 15,
                          decoration: BoxDecoration(
                            color: cAccent,
                            shape: BoxShape.circle,
                            border: Border.all(color: cLine, width: 3),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: _item(time, title, icon)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _item(String time, String title, IconData icon) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: cBg,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: cLine),
    ),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: cCard,
            shape: BoxShape.circle,
            border: Border.all(color: cLine),
          ),
          child: Icon(icon, size: 21, color: cAccent),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: serif(18, weight: 700).copyWith(height: 1.2)),
              Text(time, style: serif(16, color: cSoft)),
            ],
          ),
        ),
      ],
    ),
  );
}

// ───────── Ҷои тӯй ─────────
class VenueCard extends StatelessWidget {
  const VenueCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cLine),
      ),
      decoration: BoxDecoration(
        color: cBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 26),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: cAccent,
                    size: 30,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    venue,
                    textAlign: TextAlign.center,
                    style: serif(25, weight: 700).copyWith(height: 1.2),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    address,
                    textAlign: TextAlign.center,
                    style: serif(17, color: cSoft),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: cAccent,
                      foregroundColor: cCard,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      if (openLink(routeUrl)) return;
                      Clipboard.setData(const ClipboardData(text: routeUrl));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: cEnvelope,
                          content: Text('Ссылка на карту скопирована'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.near_me_outlined, size: 20),
                    label: Text(
                      'Построить маршрут',
                      style: serif(18, weight: 600, color: cCard),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────── Мусиқа: сутунчаҳои ҷунбон ─────────
class MusicBars extends StatefulWidget {
  const MusicBars({super.key, required this.playing, required this.onTap});
  final bool playing;
  final VoidCallback onTap;

  @override
  State<MusicBars> createState() => _MusicBarsState();
}

class _MusicBarsState extends State<MusicBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void initState() {
    super.initState();
    if (widget.playing) _c.repeat();
  }

  @override
  void didUpdateWidget(MusicBars old) {
    super.didUpdateWidget(old);
    if (widget.playing != old.playing) widget.playing ? _c.repeat() : _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.playing ? 'Выключить музыку' : 'Включить музыку';
    return TextButton(
      style: TextButton.styleFrom(foregroundColor: cAccent),
      onPressed: widget.onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 32,
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) => Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < 9; i++)
                    Container(
                      width: 4,
                      height: widget.playing
                          ? 17 +
                                13 *
                                    math.sin(
                                      2 * math.pi * _c.value * (1 + i % 3) +
                                          i * 1.7,
                                    )
                          : 5,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: cAccent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: serif(15, color: cSoft)),
        ],
      ),
    );
  }
}

// ───────── Нақши гулҳои печон ─────────
class Vine extends StatelessWidget {
  const Vine({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 340),
    child: const AspectRatio(
      aspectRatio: 340 / 60,
      child: CustomPaint(painter: _VinePainter()),
    ),
  );
}

class _VinePainter extends CustomPainter {
  const _VinePainter();

  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 340, s.height / 60);
    final stroke = Paint()
      ..color = cAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    final fillLight = Paint()..color = cAccent.withValues(alpha: .18);
    final fillMid = Paint()..color = cAccent.withValues(alpha: .3);
    final solid = Paint()..color = cAccent;

    // поя
    final stem = Path()
      ..moveTo(10, 40)
      ..cubicTo(50, 14, 80, 50, 120, 32)
      ..cubicTo(160, 14, 160, 8, 170, 8)
      ..cubicTo(180, 8, 180, 14, 220, 32)
      ..cubicTo(260, 50, 290, 14, 330, 40);
    c.drawPath(stem, stroke);

    // баргҳо
    void leaf(Offset base, double angle, double len) {
      c.save();
      c.translate(base.dx, base.dy);
      c.rotate(angle);
      final p = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(len * .5, -len * .45, len, 0)
        ..quadraticBezierTo(len * .5, len * .45, 0, 0);
      c.drawPath(p, fillLight);
      c.drawPath(p, stroke);
      c.restore();
    }

    leaf(const Offset(60, 26), -2.0, 18);
    leaf(const Offset(90, 34), -0.6, 18);
    leaf(const Offset(250, 34), math.pi + 0.6, 18);
    leaf(const Offset(280, 26), -1.14, 18);

    // гул дар марказ
    for (var i = 0; i < 4; i++) {
      leaf(const Offset(170, 22), i * math.pi / 2, 12);
    }
    c.drawCircle(const Offset(170, 22), 4, fillMid);
    c.drawCircle(const Offset(170, 22), 4, stroke);

    for (final o in const [Offset(132, 30), Offset(208, 30)]) {
      c.drawCircle(o, 3, solid);
    }
    for (final o in const [Offset(40, 34), Offset(300, 34)]) {
      c.drawCircle(o, 2.4, solid);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
