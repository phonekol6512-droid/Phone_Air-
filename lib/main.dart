import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const MethodChannel kIr = MethodChannel('com.qin.phoneair/ir');
final String kPhoneKolSite = 'https://' + 'phonekol' + '.' + 'onrender' + '.com';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
  runApp(const PhoneAirApp());
}

class PhoneAirApp extends StatelessWidget {
  const PhoneAirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Phone Air',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF04070D),
        focusColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        splashColor: const Color(0x1838BDF8),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF38BDF8),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: FocusTraversalGroup(
        policy: ReadingOrderTraversalPolicy(),
        child: const AcRemoteHome(),
      ),
    );
  }
}

class _GlowFocus extends StatefulWidget {
  final Widget child;
  final VoidCallback onActivate;
  final double radius;
  final Color glowColor;
  final EdgeInsetsGeometry? margin;

  const _GlowFocus({
    required this.child,
    required this.onActivate,
    this.radius = 16,
    this.glowColor = const Color(0xFF38BDF8),
    this.margin,
  });

  @override
  State<_GlowFocus> createState() => _GlowFocusState();
}

class _GlowFocusState extends State<_GlowFocus> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (f) {
        if (_focused != f) setState(() => _focused = f);
      },
      onKeyEvent: (node, ev) {
        if (ev is KeyDownEvent &&
            (ev.logicalKey == LogicalKeyboardKey.enter ||
                ev.logicalKey == LogicalKeyboardKey.numpadEnter ||
                ev.logicalKey == LogicalKeyboardKey.select ||
                ev.logicalKey == LogicalKeyboardKey.space)) {
          widget.onActivate();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Container(
        margin: widget.margin,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(
            color: _focused ? widget.glowColor : Colors.transparent,
            width: _focused ? 2.0 : 0,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(widget.radius),
          child: InkWell(
            focusColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            splashColor: widget.glowColor.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(widget.radius),
            onTap: widget.onActivate,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class AcUnitPainter extends CustomPainter {
  final bool power;
  final String mode;
  final int temp;
  final int fan;
  final bool swing;
  final bool turbo;
  final double phase;
  final Color accent;

  AcUnitPainter({
    required this.power,
    required this.mode,
    required this.temp,
    required this.fan,
    required this.swing,
    required this.turbo,
    required this.phase,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bodyRect = Rect.fromLTWH(w * 0.05, 8, w * 0.90, h * 0.44);
    final rrect = RRect.fromRectAndCorners(
      bodyRect,
      topLeft: const Radius.circular(22),
      topRight: const Radius.circular(22),
      bottomLeft: const Radius.circular(28),
      bottomRight: const Radius.circular(28),
    );

    if (power) {
      final glowPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: turbo ? 0.34 : 0.22),
            accent.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, bodyRect.bottom - 10, w, h * 0.56));
      final cone = Path()
        ..moveTo(bodyRect.left + 16, bodyRect.bottom - 4)
        ..lineTo(bodyRect.right - 16, bodyRect.bottom - 4)
        ..lineTo(w * 0.98, h)
        ..lineTo(w * 0.02, h)
        ..close();
      canvas.drawPath(cone, glowPaint);
    }

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFF1F5F9),
          Color(0xFFCBD5E1),
          Color(0xFF94A3B8),
        ],
      ).createShader(bodyRect);
    canvas.drawRRect(rrect, bodyPaint);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = power ? accent.withValues(alpha: 0.75) : const Color(0x55FFFFFF);
    canvas.drawRRect(rrect, borderPaint);

    canvas.drawLine(
      Offset(bodyRect.left + 14, bodyRect.top + 16),
      Offset(bodyRect.right - 14, bodyRect.top + 16),
      Paint()
        ..color = const Color(0x330F172A)
        ..strokeWidth = 1.4,
    );

    final displayRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, bodyRect.top + bodyRect.height * 0.48),
        width: 92,
        height: 36,
      ),
      const Radius.circular(11),
    );
    canvas.drawRRect(displayRect, Paint()..color = const Color(0xFF060B14));

    final tp = TextPainter(
      text: TextSpan(
        text: power ? '$temp°' : 'OFF',
        style: TextStyle(
          fontSize: power ? 20 : 14,
          fontWeight: FontWeight.w900,
          color: power ? accent : const Color(0xFF64748B),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        displayRect.center.dx - tp.width / 2,
        displayRect.center.dy - tp.height / 2,
      ),
    );

    canvas.drawCircle(
      Offset(bodyRect.right - 26, bodyRect.top + bodyRect.height * 0.48),
      4.5,
      Paint()..color = power ? accent : const Color(0xFF475569),
    );

    final mouthRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        bodyRect.left + 20,
        bodyRect.bottom - 16,
        bodyRect.width - 40,
        11,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(mouthRect, Paint()..color = const Color(0xFF0F172A));

    final flapOffset =
        power ? (swing ? (sin(phase * pi * 2) * 3.0 + 4.0) : 4.5) : 0.0;
    canvas.drawLine(
      Offset(mouthRect.left + 4, mouthRect.top + 4 + flapOffset),
      Offset(mouthRect.right - 4, mouthRect.top + 4 + flapOffset),
      Paint()
        ..color = const Color(0xFFE2E8F0)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    if (!power) return;

    final streamCount = turbo ? 7 : (3 + fan);
    final speedFactor = turbo ? 2.2 : (0.85 + fan * 0.35);
    final flowStartY = bodyRect.bottom + 4;
    final flowHeight = h - flowStartY - 4;
    final swayAmp = swing ? 16.0 : 5.0;

    for (var i = 0; i < streamCount; i++) {
      final frac = streamCount == 1 ? 0.5 : i / (streamCount - 1);
      final baseX = bodyRect.left + 32 + frac * (bodyRect.width - 64);
      final spread = (frac - 0.5) * 44.0;
      final path = Path();
      const steps = 14;
      for (var s = 0; s <= steps; s++) {
        final t = s / steps;
        final y = flowStartY + t * flowHeight;
        final wave = sin((t * 5.2) - (phase * pi * 2 * speedFactor) + i * 0.9);
        final x = baseX + spread * t + wave * swayAmp * t;
        if (s == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      final streamPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = turbo ? 3.2 : 2.3
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: turbo ? 0.90 : 0.72),
            accent.withValues(alpha: 0.32),
            accent.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, flowStartY, w, flowHeight));
      canvas.drawPath(path, streamPaint);
    }
  }

  @override
  bool shouldRepaint(covariant AcUnitPainter old) =>
      old.power != power ||
      old.mode != mode ||
      old.temp != temp ||
      old.fan != fan ||
      old.swing != swing ||
      old.turbo != turbo ||
      old.phase != phase ||
      old.accent != accent;
}
class AcRemoteHome extends StatefulWidget {
  const AcRemoteHome({super.key});

  @override
  State<AcRemoteHome> createState() => _AcRemoteHomeState();
}

class _AcRemoteHomeState extends State<AcRemoteHome>
    with SingleTickerProviderStateMixin {
  static const _profiles = <Map<String, String>>[
    {'id': 'gree', 'label': 'תדיראן (Gree)'},
    {'id': 'tornado', 'label': 'טורנדו (Gree / AUX)'},
    {'id': 'midea', 'label': 'אלקטרה (Midea)'},
    {'id': 'saga', 'label': 'סאגה / Family (Midea)'},
    {'id': 'electra_old', 'label': 'אלקטרה קלאסי'},
    {'id': 'lg', 'label': 'LG'},
    {'id': 'samsung', 'label': 'סמסונג (Samsung)'},
    {'id': 'daikin', 'label': 'דייקין (Daikin)'},
    {'id': 'mitsubishi', 'label': 'מיצובישי (Mitsubishi)'},
    {'id': 'panasonic', 'label': 'פנסוניק (Panasonic)'},
    {'id': 'hitachi', 'label': 'היטאצ׳י (Hitachi)'},
    {'id': 'fujitsu', 'label': 'פוג׳יטסו (Fujitsu)'},
    {'id': 'sharp', 'label': 'שארפ (Sharp)'},
    {'id': 'haier', 'label': 'האייר (Haier)'},
    {'id': 'hisense', 'label': 'הייסנס / קרייר'},
  ];

  static const _scanFreqs = [38000, 36000, 40000];

  static const _modes = <Map<String, dynamic>>[
    {'id': 'cool', 'label': 'קירור', 'icon': Icons.ac_unit_rounded},
    {
      'id': 'heat',
      'label': 'חימום',
      'icon': Icons.local_fire_department_rounded,
    },
    {'id': 'fan', 'label': 'אוורור', 'icon': Icons.air_rounded},
    {'id': 'dry', 'label': 'ייבוש', 'icon': Icons.water_drop_rounded},
    {'id': 'auto', 'label': 'אוטו׳', 'icon': Icons.autorenew_rounded},
  ];

  static const _fanLabels = ['אוטו׳', 'חלש', 'בינוני', 'חזק'];

  late final AnimationController _anim;
  SharedPreferences? _prefs;

  int _tab = 0;
  bool _hasIr = false;
  int _roomIdx = 0;
  List<Map<String, dynamic>> _rooms = [
    {
      'name': 'סלון',
      'protocol': 'gree',
      'freq': 38000,
      'power': true,
      'mode': 'cool',
      'temp': 23,
      'fan': 2,
      'swing': true,
      'turbo': false,
      'sleep': false,
      'light': true,
    },
    {
      'name': 'חדר שינה',
      'protocol': 'midea',
      'freq': 38000,
      'power': false,
      'mode': 'cool',
      'temp': 24,
      'fan': 1,
      'swing': false,
      'turbo': false,
      'sleep': true,
      'light': false,
    },
  ];

  int _sleepTimerMin = 0;
  Timer? _sleepTimer;

  bool _masterScanning = false;
  int _scanStep = 0;
  String _scanCurrentLabel = '';
  String _scanCurrentProto = 'gree';
  int _scanCurrentFreq = 38000;
  Timer? _scanTimer;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _boot();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _scanTimer?.cancel();
    _anim.dispose();
    super.dispose();
  }

  Map<String, dynamic> get _cur => _rooms[_roomIdx];
  bool get _power => _cur['power'] == true;
  String get _mode => (_cur['mode'] ?? 'cool').toString();
  int get _temp => ((_cur['temp'] as num?)?.toInt() ?? 23).clamp(16, 30);
  int get _fan => ((_cur['fan'] as num?)?.toInt() ?? 0).clamp(0, 3);
  bool get _swing => _cur['swing'] == true;
  bool get _turbo => _cur['turbo'] == true;
  bool get _sleep => _cur['sleep'] == true;
  bool get _light => _cur['light'] == true;
  String get _protocol => (_cur['protocol'] ?? 'gree').toString();
  int get _freq => ((_cur['freq'] as num?)?.toInt() ?? 38000);

  Color get _accent {
    if (!_power) return const Color(0xFF64748B);
    switch (_mode) {
      case 'heat':
        return const Color(0xFFFF5A36);
      case 'fan':
        return const Color(0xFF2DD4BF);
      case 'dry':
        return const Color(0xFFFBBF24);
      case 'auto':
        return const Color(0xFF818CF8);
      default:
        return const Color(0xFF38BDF8);
    }
  }

  Future<void> _boot() async {
    final p = await SharedPreferences.getInstance();
    _prefs = p;
    final saved = p.getString('pa_rooms');
    if (saved != null && saved.isNotEmpty) {
      try {
        final decoded = (jsonDecode(saved) as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        if (decoded.isNotEmpty) _rooms = decoded;
      } catch (_) {}
    }
    _roomIdx = (p.getInt('pa_room_idx') ?? 0).clamp(0, _rooms.length - 1);
    final irOk = await kIr.invokeMethod<bool>('hasIr') ?? false;
    if (mounted) {
      setState(() => _hasIr = irOk);
      if (!_power) _anim.stop();
    }
  }

  Future<void> _saveAndTransmit({bool toastSend = false}) async {
    await _prefs?.setString('pa_rooms', jsonEncode(_rooms));
    await _prefs?.setInt('pa_room_idx', _roomIdx);
    if (_power) {
      if (!_anim.isAnimating) _anim.repeat();
    } else {
      _anim.stop();
    }
    if (mounted) setState(() {});
    final sent = await kIr.invokeMethod<bool>('sendAcState', {
          'protocol': _protocol,
          'freq': _freq,
          'power': _power,
          'mode': _mode,
          'temp': _temp,
          'fan': _fan,
          'swing': _swing,
          'turbo': _turbo,
          'sleep': _sleep,
          'light': _light,
        }) ??
        false;
    if (toastSend) {
      _toast(sent ? 'האות שודר למזגן' : 'אין משדר IR פעיל במכשיר הזה');
    }
  }

  Future<void> _fireMasterStep() async {
    final total = _profiles.length * _scanFreqs.length;
    if (_scanStep >= total) {
      _stopMasterScan(saveMatch: false);
      _toast('הסריקה הסתיימה — נסו לקרב את המכשיר לעינית המזגן');
      return;
    }
    final p = _profiles[_scanStep % _profiles.length];
    final f = _scanFreqs[_scanStep ~/ _profiles.length];
    _scanCurrentProto = p['id']!;
    _scanCurrentFreq = f;
    _scanCurrentLabel = '${p['label']} • ${f ~/ 1000} kHz';
    _scanStep++;
    if (mounted) setState(() {});
    await kIr.invokeMethod<bool>('sendAcState', {
      'protocol': _scanCurrentProto,
      'freq': _scanCurrentFreq,
      'power': true,
      'mode': 'cool',
      'temp': 23,
      'fan': 2,
      'swing': false,
      'turbo': false,
      'sleep': false,
      'light': true,
    });
  }

  void _startMasterScan() {
    _scanTimer?.cancel();
    setState(() {
      _masterScanning = true;
      _scanStep = 0;
    });
    unawaited(_fireMasterStep());
    _scanTimer = Timer.periodic(
      const Duration(milliseconds: 1500),
      (_) => unawaited(_fireMasterStep()),
    );
  }

  void _stopMasterScan({required bool saveMatch}) {
    _scanTimer?.cancel();
    _scanTimer = null;
    if (saveMatch) {
      _cur['protocol'] = _scanCurrentProto;
      _cur['freq'] = _scanCurrentFreq;
      _cur['power'] = true;
      unawaited(_saveAndTransmit());
      _toast('נשמר לחדר ${_cur['name']}: $_scanCurrentLabel');
    }
    if (mounted) setState(() => _masterScanning = false);
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg, textDirection: TextDirection.rtl),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _addRoomDialog() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFF0D1424),
          title: const Text('הוספת חדר חדש'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(
              hintText: 'שם החדר (למשל: חדר ילדים, משרד)',
              filled: true,
              fillColor: Color(0xFF060A14),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('ביטול'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('הוסף'),
            ),
          ],
        ),
      ),
    );
    final name = ctrl.text.trim();
    ctrl.dispose();
    if (ok != true || name.isEmpty) return;
    _rooms.add({
      'name': name,
      'protocol': 'gree',
      'freq': 38000,
      'power': false,
      'mode': 'cool',
      'temp': 23,
      'fan': 0,
      'swing': false,
      'turbo': false,
      'sleep': false,
      'light': true,
    });
    _roomIdx = _rooms.length - 1;
    await _saveAndTransmit();
  }

  Widget _chip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = false,
  }) {
    final fg = active ? _accent : const Color(0xFFCBD5E1);
    return _GlowFocus(
      radius: 14,
      glowColor: _accent,
      onActivate: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color:
              active ? _accent.withValues(alpha: 0.22) : const Color(0xB8111827),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active
                ? _accent.withValues(alpha: 0.72)
                : const Color(0x22FFFFFF),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRemoteTab() {
    final profileLabel = _profiles.firstWhere(
      (p) => p['id'] == _protocol,
      orElse: () => _profiles.first,
    )['label']!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Phone Air • ${_cur['name']}',
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
            ),
            Icon(
              Icons.settings_remote_rounded,
              size: 16,
              color: _hasIr ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
            ),
            const SizedBox(width: 4),
            Text(
              _hasIr ? 'IR פעיל' : 'ללא IR',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color:
                    _hasIr ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 185,
          child: AnimatedBuilder(
            animation: _anim,
            builder: (_, __) => CustomPaint(
              painter: AcUnitPainter(
                power: _power,
                mode: _mode,
                temp: _temp,
                fan: _fan,
                swing: _swing,
                turbo: _turbo,
                phase: _anim.value,
                accent: _accent,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _GlowFocus(
              radius: 28,
              glowColor: _accent,
              onActivate: () {
                _cur['power'] = true;
                _cur['temp'] = max(16, _temp - 1);
                _saveAndTransmit();
              },
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xCC0D1321),
                  border: Border.all(color: _accent.withValues(alpha: 0.45)),
                ),
                child: const Icon(Icons.remove_rounded, size: 28),
              ),
            ),
            _GlowFocus(
              radius: 36,
              glowColor: _accent,
              onActivate: () {
                _cur['power'] = !_power;
                _saveAndTransmit(toastSend: true);
              },
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _power ? _accent : const Color(0xFF1E293B),
                ),
                child: Icon(
                  Icons.power_settings_new_rounded,
                  size: 34,
                  color: _power ? const Color(0xFF04070D) : Colors.white,
                ),
              ),
            ),
            _GlowFocus(
              radius: 28,
              glowColor: _accent,
              onActivate: () {
                _cur['power'] = true;
                _cur['temp'] = min(30, _temp + 1);
                _saveAndTransmit();
              },
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xCC0D1321),
                  border: Border.all(color: _accent.withValues(alpha: 0.45)),
                ),
                child: const Icon(Icons.add_rounded, size: 28),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: _modes
              .map((m) => _chip(
                    icon: m['icon'] as IconData,
                    label: m['label'] as String,
                    active: _power && _mode == m['id'],
                    onTap: () {
                      _cur['power'] = true;
                      _cur['mode'] = m['id'];
                      _saveAndTransmit();
                    },
                  ))
              .toList(),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            _chip(
              icon: Icons.toys_rounded,
              label: 'מאוורר: ${_fanLabels[_fan]}',
              active: _power && _fan > 0,
              onTap: () {
                _cur['power'] = true;
                _cur['fan'] = (_fan + 1) % _fanLabels.length;
                _saveAndTransmit();
              },
            ),
            _chip(
              icon: Icons.swap_vert_rounded,
              label: _swing ? 'תריס: נע' : 'תריס: קבוע',
              active: _power && _swing,
              onTap: () {
                _cur['power'] = true;
                _cur['swing'] = !_swing;
                _saveAndTransmit();
              },
            ),
            _chip(
              icon: Icons.bolt_rounded,
              label: 'טורבו',
              active: _power && _turbo,
              onTap: () {
                _cur['power'] = true;
                _cur['turbo'] = !_turbo;
                _saveAndTransmit();
              },
            ),
            _chip(
              icon: Icons.bedtime_rounded,
              label: 'שינה',
              active: _power && _sleep,
              onTap: () {
                _cur['power'] = true;
                _cur['sleep'] = !_sleep;
                _saveAndTransmit();
              },
            ),
            _chip(
              icon: Icons.lightbulb_outline_rounded,
              label: _light ? 'צג דלוק' : 'צג כבוי',
              active: _light,
              onTap: () {
                _cur['light'] = !_light;
                _saveAndTransmit();
              },
            ),
            _chip(
              icon: Icons.timer_outlined,
              label: _sleepTimerMin == 0
                  ? 'טיימר'
                  : 'כיבוי: $_sleepTimerMin דק׳',
              active: _sleepTimerMin > 0,
              onTap: () {
                const opts = [0, 30, 60, 120];
                final next =
                    opts[(opts.indexOf(_sleepTimerMin) + 1) % opts.length];
                _sleepTimer?.cancel();
                setState(() => _sleepTimerMin = next);
                if (next > 0) {
                  _sleepTimer = Timer(Duration(minutes: next), () {
                    _cur['power'] = false;
                    _saveAndTransmit();
                  });
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '$profileLabel • ${_freq ~/ 1000} kHz',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
        ),
      ],
    );
  }

  Widget _buildRoomsTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'חדרים ומזגנים',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
            _chip(
              icon: Icons.add_rounded,
              label: 'חדר חדש',
              active: true,
              onTap: _addRoomDialog,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ..._rooms.asMap().entries.map((e) {
          final i = e.key;
          final r = e.value;
          final active = i == _roomIdx;
          return _GlowFocus(
            margin: const EdgeInsets.only(bottom: 8),
            radius: 16,
            glowColor: _accent,
            onActivate: () {
              _roomIdx = i;
              _saveAndTransmit();
              setState(() => _tab = 0);
            },
            child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: active
                    ? _accent.withValues(alpha: 0.18)
                    : const Color(0xB80D1321),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: active ? _accent.withValues(alpha: 0.7) : const Color(0x22FFFFFF),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.meeting_room_rounded, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r['name'].toString(),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${r['temp']}° • ${r['protocol']} • ${((r['freq'] as num?)?.toInt() ?? 38000) ~/ 1000} kHz',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_rooms.length > 1)
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 19),
                      onPressed: () {
                        _rooms.removeAt(i);
                        _roomIdx = _roomIdx.clamp(0, _rooms.length - 1);
                        _saveAndTransmit();
                      },
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSetupTab() {
    final totalScan = _profiles.length * _scanFreqs.length;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF0C3559), Color(0xFF0B1222)],
            ),
            border: Border.all(color: _accent.withValues(alpha: 0.55)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'מאסטר אוטומטי למזגנים לא מוכרים',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                _masterScanning
                    ? 'משדר ($_scanStep/$totalScan): $_scanCurrentLabel'
                    : 'סורק אוטומטית את כל 15 החברות ב־38 / 36 / 40 kHz עד שהמזגן מצפצף.',
                style: const TextStyle(fontSize: 12, color: Color(0xFFCBD5E1)),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (!_masterScanning)
                    _chip(
                      icon: Icons.radar_rounded,
                      label: 'התחל סריקת מאסטר',
                      active: true,
                      onTap: _startMasterScan,
                    )
                  else ...[
                    _chip(
                      icon: Icons.check_rounded,
                      label: 'המזגן צפצף — שמור לחדר',
                      active: true,
                      onTap: () => _stopMasterScan(saveMatch: true),
                    ),
                    _chip(
                      icon: Icons.stop_rounded,
                      label: 'עצור',
                      onTap: () => _stopMasterScan(saveMatch: false),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'בחירה ידנית לפי חברה (15 מותגים)',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        ..._profiles.map((p) {
          final selected = _protocol == p['id'];
          return _GlowFocus(
            margin: const EdgeInsets.only(bottom: 7),
            radius: 14,
            glowColor: _accent,
            onActivate: () {
              _cur['protocol'] = p['id'];
              _cur['freq'] = 38000;
              _cur['power'] = true;
              _saveAndTransmit(toastSend: true);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: selected
                    ? _accent.withValues(alpha: 0.2)
                    : const Color(0xB80D1321),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? _accent : const Color(0x22FFFFFF),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.wifi_tethering_rounded,
                    size: 18,
                    color: selected ? _accent : const Color(0xFF94A3B8),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p['label']!,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xB80B1222),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x2838BDF8)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Phone Air • גרסה 1.0 • מבית פוֹן קוֹל',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip(
                    icon: Icons.public_rounded,
                    label: 'אתר פוֹן קוֹל',
                    active: true,
                    onTap: () =>
                        kIr.invokeMethod('openUrl', {'url': kPhoneKolSite}),
                  ),
                  _chip(
                    icon: Icons.call_rounded,
                    label: '077-301-6512',
                    active: true,
                    onTap: () =>
                        kIr.invokeMethod('openUrl', {'url': 'tel:0773016512'}),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildRemoteTab(),
      _buildRoomsTab(),
      _buildSetupTab(),
    ];
    const navItems = [
      {'icon': Icons.settings_remote_rounded, 'label': 'שלט', 'idx': 0},
      {'icon': Icons.meeting_room_rounded, 'label': 'חדרים', 'idx': 1},
      {'icon': Icons.tune_rounded, 'label': 'התאמה', 'idx': 2},
    ];

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 420),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.55, 1.0],
            colors: [
              _accent.withValues(alpha: _power ? 0.34 : 0.10),
              const Color(0xFF060B16),
              const Color(0xFF04070D),
            ],
          ),
        ),
        child: SafeArea(child: pages[_tab]),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(6, 4, 6, 6),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xE00B111E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x28FFFFFF)),
          ),
          child: Row(
            children: navItems.map((item) {
              final idx = item['idx'] as int;
              final active = _tab == idx;
              final fg = active ? _accent : const Color(0xFFCBD5E1);
              return Expanded(
                child: _GlowFocus(
                  radius: 12,
                  glowColor: _accent,
                  onActivate: () => setState(() => _tab = idx),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(
                      color: active
                          ? _accent.withValues(alpha: 0.18)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(item['icon'] as IconData, size: 18, color: fg),
                        const SizedBox(height: 2),
                        Text(
                          item['label'] as String,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: fg,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
