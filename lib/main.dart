import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const MethodChannel kAir = MethodChannel('com.qin.phoneair/ir');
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
        child: const AirHomePage(),
      ),
    );
  }
}

class _GlowFocus extends StatefulWidget {
  final Widget child;
  final VoidCallback onActivate;
  final double radius;
  final EdgeInsetsGeometry? margin;

  const _GlowFocus({
    required this.child,
    required this.onActivate,
    this.radius = 16,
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
            color: _focused ? const Color(0xFF38BDF8) : Colors.transparent,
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
            splashColor: const Color(0x1838BDF8),
            borderRadius: BorderRadius.circular(widget.radius),
            onTap: widget.onActivate,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class PhoneKolAirBadge extends StatelessWidget {
  final double size;
  final bool powerOn;
  final Color accent;

  const PhoneKolAirBadge({
    super.key,
    required this.size,
    required this.powerOn,
    this.accent = const Color(0xFF38BDF8),
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: powerOn
                ? [
                    Color.lerp(accent, const Color(0xFF38BDF8), 0.45)!,
                    Color.lerp(accent, const Color(0xFF0F172A), 0.55)!,
                  ]
                : const [
                    Color(0xFF1E293B),
                    Color(0xFF0F172A),
                  ],
          ),
        ),
        padding: const EdgeInsets.all(2.6),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            color: const Color(0xFF060B16),
            child: CustomPaint(
              size: Size(size, size),
              painter: _PhoneKolAirLogoPainter(powerOn: powerOn),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhoneKolAirLogoPainter extends CustomPainter {
  final bool powerOn;
  _PhoneKolAirLogoPainter({required this.powerOn});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final s = size.width / 64.0;
    canvas.drawCircle(
      c,
      21 * s,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2 * s
        ..shader = const LinearGradient(
          colors: [Color(0xFF38BDF8), Color(0xFF818CF8)],
        ).createShader(Rect.fromCircle(center: c, radius: 21 * s)),
    );
    final p = Paint()
      ..strokeWidth = 2.6 * s
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: powerOn
            ? const [Color(0xFF818CF8), Color(0xFF38BDF8)]
            : const [Color(0xFF64748B), Color(0xFF475569)],
      ).createShader(Rect.fromCircle(center: c, radius: 16 * s));

    // פתית שלג מרכזי (3 צירים) + שני פסי גלי אוויר בצדדים כמו בלוגו Phone Play
    canvas.drawLine(
      Offset(c.dx, c.dy - 9.2 * s),
      Offset(c.dx, c.dy + 9.2 * s),
      p,
    );
    canvas.drawLine(
      Offset(c.dx - 8.0 * s, c.dy - 4.6 * s),
      Offset(c.dx + 8.0 * s, c.dy + 4.6 * s),
      p,
    );
    canvas.drawLine(
      Offset(c.dx - 8.0 * s, c.dy + 4.6 * s),
      Offset(c.dx + 8.0 * s, c.dy - 4.6 * s),
      p,
    );
    canvas.drawCircle(c, 2.5 * s, Paint()..color = const Color(0xFF38BDF8));

    final sidePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: powerOn
            ? const [Color(0xFF818CF8), Color(0xFF38BDF8)]
            : const [Color(0xFF64748B), Color(0xFF475569)],
      ).createShader(Rect.fromCircle(center: c, radius: 16 * s));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(c.dx - 12.2 * s, c.dy),
          width: 2.2 * s,
          height: 10.5 * s,
        ),
        Radius.circular(1.4 * s),
      ),
      sidePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(c.dx + 12.6 * s, c.dy),
          width: 2.2 * s,
          height: 8.8 * s,
        ),
        Radius.circular(1.4 * s),
      ),
      sidePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PhoneKolAirLogoPainter old) =>
      old.powerOn != powerOn;
}

class AirHomePage extends StatefulWidget {
  const AirHomePage({super.key});

  @override
  State<AirHomePage> createState() => _AirHomePageState();
}

class _AirHomePageState extends State<AirHomePage> {
  static const _brandLabels = <String, String>{
    'tadiran': 'תדיראן (Tadiran)',
    'electra': 'אלקטרה (Electra)',
    'tornado': 'טורנדו (Tornado)',
    'family': 'פמילי (Family)',
    'lg': 'LG',
    'samsung': 'Samsung',
    'mitsubishi': 'Mitsubishi',
    'gree': 'Gree / אוניברסלי',
  };

  static const _modeLabels = <String, String>{
    'cool': 'קירור',
    'heat': 'חימום',
    'dry': 'ייבוש לחות',
    'fan': 'אוורור בלבד',
    'auto': 'אוטומטי',
  };

  static const _fanLabels = <String, String>{
    'auto': 'אוטומטי',
    'low': 'נמוך',
    'med': 'בינוני',
    'high': 'גבוה',
    'quiet': 'שקט',
  };

  static const _swingLabels = <String, String>{
    'off': 'כבוי',
    'vertical': 'תריס אנכי',
    'horizontal': 'תריס אופקי',
    'both': 'שני הכיוונים',
  };

  static const _timerChoices = <int>[0, 30, 60, 120, 180, 240];
  static const _minTemp = 16;
  static const _maxTemp = 30;

  SharedPreferences? _prefs;
  int _tab = 0;
  bool _inAboutSubpage = false;
  bool _hasIr = true;

  String _roomName = 'סלון';
  String _brand = 'tadiran';
  bool _power = false;
  int _temp = 24;
  String _mode = 'cool';
  String _fan = 'auto';
  String _swing = 'off';
  bool _turbo = false;
  bool _eco = false;
  bool _displayLight = true;
  bool _clean = false;
  bool _iFeel = false;
  int _timerMinutes = 0;
  bool _externalLink = true;

  List<Map<String, dynamic>> _rooms = [];
  Timer? _offTimer;

  @override
  void initState() {
    super.initState();
    kAir.setMethodCallHandler((call) async {
      if (call.method == 'onRemoteCommand') {
        final raw = (call.arguments ?? '').toString();
        await _handleRemoteCommand(raw);
      }
    });
    _boot();
  }

  @override
  void dispose() {
    _offTimer?.cancel();
    super.dispose();
  }

  Color get _modeTint {
    if (!_power) return const Color(0xFF0E2A47);
    switch (_mode) {
      case 'heat':
        return const Color(0xFF5C2818);
      case 'dry':
        return const Color(0xFF283A5E);
      case 'fan':
        return const Color(0xFF14424A);
      case 'auto':
        return const Color(0xFF2B285E);
      default:
        return const Color(0xFF0E3A5D);
    }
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

  Future<void> _boot() async {
    final p = await SharedPreferences.getInstance();
    _prefs = p;
    _roomName = p.getString('pa_room') ?? 'סלון';
    _brand = p.getString('pa_brand') ?? 'tadiran';
    _power = p.getBool('pa_power') ?? false;
    _temp = (p.getInt('pa_temp') ?? 24).clamp(_minTemp, _maxTemp);
    _mode = p.getString('pa_mode') ?? 'cool';
    _fan = p.getString('pa_fan') ?? 'auto';
    _swing = p.getString('pa_swing') ?? 'off';
    _turbo = p.getBool('pa_turbo') ?? false;
    _eco = p.getBool('pa_eco') ?? false;
    _displayLight = p.getBool('pa_light') ?? true;
    _clean = p.getBool('pa_clean') ?? false;
    _iFeel = p.getBool('pa_ifeel') ?? false;
    _timerMinutes = p.getInt('pa_timer') ?? 0;
    _externalLink = p.getBool('pa_ext_link') ?? true;

    final rawRooms = p.getString('pa_rooms');
    if (rawRooms != null && rawRooms.isNotEmpty) {
      try {
        for (final item in jsonDecode(rawRooms) as List) {
          _rooms.add(Map<String, dynamic>.from(item as Map));
        }
      } catch (_) {}
    }
    if (_rooms.isEmpty) {
      _rooms = [
        {
          'name': 'סלון',
          'brand': 'tadiran',
          'temp': 24,
          'mode': 'cool',
          'fan': 'auto',
        },
        {
          'name': 'חדר שינה',
          'brand': 'electra',
          'temp': 25,
          'mode': 'cool',
          'fan': 'quiet',
        },
      ];
      await p.setString('pa_rooms', jsonEncode(_rooms));
    }

    try {
      final has = await kAir.invokeMethod<bool>('hasIrEmitter');
      if (has != null) _hasIr = has;
    } catch (_) {}

    if (mounted) setState(() {});
    await _transmitAndExport(sendIr: false);
  }

  String _spokenStatus() {
    if (!_power) {
      return 'מזגן $_roomName כבוי, מוגדר על $_temp מעלות במצב ${_modeLabels[_mode] ?? _mode}';
    }
    final extras = <String>[
      if (_turbo) 'טורבו פעיל',
      if (_eco) 'מצב חיסכון פעיל',
      if (_swing != 'off') 'תריס ${_swingLabels[_swing]}',
      if (_iFeel) 'חיישן שלט פעיל',
      if (_timerMinutes > 0) 'כיבוי אוטומטי בעוד $_timerMinutes דקות',
    ];
    final tail = extras.isEmpty ? '' : ', ${extras.join(', ')}';
    return 'מזגן $_roomName דולק, $_temp מעלות, מצב ${_modeLabels[_mode]}, מאוורר ${_fanLabels[_fan]}$tail';
  }

  Future<void> _transmitAndExport({bool sendIr = true}) async {
    final p = _prefs;
    if (p != null) {
      await p.setString('pa_room', _roomName);
      await p.setString('pa_brand', _brand);
      await p.setBool('pa_power', _power);
      await p.setInt('pa_temp', _temp);
      await p.setString('pa_mode', _mode);
      await p.setString('pa_fan', _fan);
      await p.setString('pa_swing', _swing);
      await p.setBool('pa_turbo', _turbo);
      await p.setBool('pa_eco', _eco);
      await p.setBool('pa_light', _displayLight);
      await p.setBool('pa_clean', _clean);
      await p.setBool('pa_ifeel', _iFeel);
      await p.setInt('pa_timer', _timerMinutes);
      await p.setBool('pa_ext_link', _externalLink);
    }

    final payload = <String, dynamic>{
      'room': _roomName,
      'brand': _brand,
      'brandLabel': _brandLabels[_brand] ?? _brand,
      'power': _power,
      'temp': _temp,
      'mode': _mode,
      'modeLabel': _modeLabels[_mode] ?? _mode,
      'fan': _fan,
      'fanLabel': _fanLabels[_fan] ?? _fan,
      'swing': _swing,
      'swingLabel': _swingLabels[_swing] ?? _swing,
      'turbo': _turbo,
      'eco': _eco,
      'light': _displayLight,
      'clean': _clean,
      'iFeel': _iFeel,
      'timerMinutes': _timerMinutes,
      'externalLink': _externalLink,
      'spokenStatus': _spokenStatus(),
      'sendIr': sendIr,
    };

    try {
      await kAir.invokeMethod('applyAcState', payload);
    } catch (_) {}
  }

  Future<void> _handleRemoteCommand(String raw) async {
    if (!_externalLink) return;
    final cmd = raw.trim().toLowerCase();
    if (cmd.isEmpty) return;

    if (cmd == 'on' || cmd.contains('הדלק') || cmd.contains('תדליק')) {
      _power = true;
    } else if (cmd == 'off' || cmd.contains('כבה') || cmd.contains('תכבה')) {
      _power = false;
    } else if (cmd == 'toggle') {
      _power = !_power;
    } else if (cmd == 'temp_up' || cmd.contains('תעלה') || cmd.contains('חם יותר')) {
      _temp = (_temp + 1).clamp(_minTemp, _maxTemp);
    } else if (cmd == 'temp_down' || cmd.contains('תוריד') || cmd.contains('קר יותר')) {
      _temp = (_temp - 1).clamp(_minTemp, _maxTemp);
    } else if (cmd == 'cool' || cmd.contains('קירור')) {
      _power = true;
      _mode = 'cool';
    } else if (cmd == 'heat' || cmd.contains('חימום')) {
      _power = true;
      _mode = 'heat';
    } else if (cmd == 'dry' || cmd.contains('ייבוש')) {
      _power = true;
      _mode = 'dry';
    } else if (cmd == 'fan' || cmd.contains('אוורור')) {
      _power = true;
      _mode = 'fan';
    } else if (cmd == 'turbo' || cmd.contains('טורבו')) {
      _turbo = !_turbo;
      if (_turbo) _eco = false;
    } else if (cmd == 'eco' || cmd.contains('חיסכון')) {
      _eco = !_eco;
      if (_eco) _turbo = false;
    } else if (cmd == 'announce' || cmd.contains('מצב')) {
      await kAir.invokeMethod('announceStatus', {'text': _spokenStatus()});
      return;
    } else {
      final numMatch = RegExp(r'\b(1[6-9]|2[0-9]|30)\b').firstMatch(cmd);
      if (numMatch != null) {
        _power = true;
        _temp = int.parse(numMatch.group(1)!);
      }
    }

    if (mounted) setState(() {});
    await _transmitAndExport(sendIr: true);
  }

  void _setTimer(int minutes) {
    _offTimer?.cancel();
    setState(() => _timerMinutes = minutes);
    if (minutes > 0) {
      _offTimer = Timer(Duration(minutes: minutes), () async {
        _power = false;
        _timerMinutes = 0;
        if (mounted) setState(() {});
        await _transmitAndExport(sendIr: true);
      });
      _toast('המזגן יכובה בעוד $minutes דקות');
    } else {
      _toast('טיימר הכיבוי בוטל');
    }
    unawaited(_transmitAndExport(sendIr: true));
  }

  Future<void> _pickOptionSheet<T>({
    required String title,
    required String subtitle,
    required List<MapEntry<T, String>> options,
    required T currentValue,
    required FutureOr<void> Function(T value) onSelected,
  }) async {
    final picked = await showModalBottomSheet<T>(
      context: context,
      backgroundColor: const Color(0xFF0B1222),
      isScrollControlled: true,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style:
                      const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                ),
                const SizedBox(height: 10),
                ...options.map((entry) {
                  final selected = entry.key == currentValue;
                  return _GlowFocus(
                    margin: const EdgeInsets.only(bottom: 7),
                    radius: 14,
                    onActivate: () => Navigator.pop(ctx, entry.key),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0x2838BDF8)
                            : const Color(0xB8111827),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? const Color(0x8838BDF8)
                              : const Color(0x22FFFFFF),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.value,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: selected
                                    ? FontWeight.w900
                                    : FontWeight.w600,
                                color: selected
                                    ? const Color(0xFF38BDF8)
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                          ),
                          if (selected)
                            const Icon(Icons.check_rounded,
                                size: 18, color: Color(0xFF38BDF8)),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked != null) {
      await onSelected(picked);
      if (mounted) setState(() {});
    }
  }

  Widget _pill({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool active = false,
  }) {
    final color = active ? const Color(0xFF38BDF8) : const Color(0xFFCBD5E1);
    return _GlowFocus(
      radius: 14,
      onActivate: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: active ? const Color(0x2B38BDF8) : const Color(0xB8111827),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? const Color(0x8838BDF8) : const Color(0x22FFFFFF),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingSelectRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required String valueLabel,
    required VoidCallback onTap,
  }) {
    return _GlowFocus(
      margin: const EdgeInsets.only(bottom: 7),
      radius: 14,
      onActivate: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xB80D1321),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x22FFFFFF)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF38BDF8)),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    '$subtitle • $valueLabel',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7DD3FC),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }

  Widget _settingsCard(String header, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xB80B1222),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x22FFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            header,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF38BDF8),
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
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
          title: const Text('הוספת מזגן / חדר'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(
              hintText: 'שם החדר (למשל: חדר ילדים, מטבח)',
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
              child: const Text('שמור'),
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
      'brand': _brand,
      'temp': _temp,
      'mode': _mode,
      'fan': _fan,
    });
    await _prefs?.setString('pa_rooms', jsonEncode(_rooms));
    setState(() => _roomName = name);
    await _transmitAndExport(sendIr: false);
  }

  Widget _buildRemoteTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      children: [
        Center(
          child: PhoneKolAirBadge(
            size: 112,
            powerOn: _power,
            accent: _modeTint,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '$_roomName • ${_brandLabels[_brand] ?? _brand}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Color(0xFFDCE7F5)),
        ),
        const SizedBox(height: 4),
        Text(
          _power ? '$_temp°' : 'כבוי',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        Text(
          '${_modeLabels[_mode]} • מאוורר ${_fanLabels[_fan]}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12.5, color: Color(0xFF7DD3FC)),
        ),
        if (!_hasIr) ...[
          const SizedBox(height: 6),
          const Text(
            'במכשיר זה לא זוהה משדר IR מובנה — המצב נשמר ומסונכרן חי למסך הבית',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Color(0xFFFBBF24)),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _GlowFocus(
              radius: 26,
              onActivate: () async {
                setState(() => _temp = (_temp - 1).clamp(_minTemp, _maxTemp));
                await _transmitAndExport(sendIr: true);
              },
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xB8111827),
                  border: Border.all(color: const Color(0x33FFFFFF)),
                ),
                child: const Icon(Icons.remove_rounded,
                    size: 28, color: Colors.white),
              ),
            ),
            _GlowFocus(
              radius: 34,
              onActivate: () async {
                setState(() => _power = !_power);
                await _transmitAndExport(sendIr: true);
              },
              child: Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _power ? Colors.white : const Color(0xFF1E293B),
                ),
                child: Icon(
                  Icons.power_settings_new_rounded,
                  size: 34,
                  color: _power ? const Color(0xFF04070D) : Colors.white,
                ),
              ),
            ),
            _GlowFocus(
              radius: 26,
              onActivate: () async {
                setState(() => _temp = (_temp + 1).clamp(_minTemp, _maxTemp));
                await _transmitAndExport(sendIr: true);
              },
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xB8111827),
                  border: Border.all(color: const Color(0x33FFFFFF)),
                ),
                child:
                    const Icon(Icons.add_rounded, size: 28, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            _pill(
              icon: Icons.ac_unit_rounded,
              label: 'מצב: ${_modeLabels[_mode]}',
              active: _power,
              onTap: () => _pickOptionSheet<String>(
                title: 'מצב פעולה',
                subtitle: 'בחרו את פעולת המזגן',
                options: _modeLabels.entries.toList(),
                currentValue: _mode,
                onSelected: (v) async {
                  _mode = v;
                  _power = true;
                  await _transmitAndExport(sendIr: true);
                },
              ),
            ),
            _pill(
              icon: Icons.air_rounded,
              label: 'מאוורר: ${_fanLabels[_fan]}',
              active: _fan != 'auto',
              onTap: () => _pickOptionSheet<String>(
                title: 'עוצמת מאוורר',
                subtitle: 'בחרו את מהירות המפוח',
                options: _fanLabels.entries.toList(),
                currentValue: _fan,
                onSelected: (v) async {
                  _fan = v;
                  await _transmitAndExport(sendIr: true);
                },
              ),
            ),
            _pill(
              icon: Icons.swap_vert_rounded,
              label: 'תריס: ${_swingLabels[_swing]}',
              active: _swing != 'off',
              onTap: () => _pickOptionSheet<String>(
                title: 'כיוון תריסים',
                subtitle: 'בחרו תנועת תריסים',
                options: _swingLabels.entries.toList(),
                currentValue: _swing,
                onSelected: (v) async {
                  _swing = v;
                  await _transmitAndExport(sendIr: true);
                },
              ),
            ),
            _pill(
              icon: Icons.bolt_rounded,
              label: 'טורבו',
              active: _turbo,
              onTap: () async {
                setState(() {
                  _turbo = !_turbo;
                  if (_turbo) _eco = false;
                });
                await _transmitAndExport(sendIr: true);
              },
            ),
            _pill(
              icon: Icons.eco_rounded,
              label: 'חיסכון',
              active: _eco,
              onTap: () async {
                setState(() {
                  _eco = !_eco;
                  if (_eco) _turbo = false;
                });
                await _transmitAndExport(sendIr: true);
              },
            ),
            _pill(
              icon: Icons.thermostat_rounded,
              label: 'חיישן שלט',
              active: _iFeel,
              onTap: () async {
                setState(() => _iFeel = !_iFeel);
                await _transmitAndExport(sendIr: true);
              },
            ),
            _pill(
              icon: Icons.lightbulb_outline_rounded,
              label: _displayLight ? 'תצוגה: דולקת' : 'תצוגה: כבויה',
              active: !_displayLight,
              onTap: () async {
                setState(() => _displayLight = !_displayLight);
                await _transmitAndExport(sendIr: true);
              },
            ),
            _pill(
              icon: Icons.cleaning_services_rounded,
              label: 'ניקוי עצמי',
              active: _clean,
              onTap: () async {
                setState(() => _clean = !_clean);
                await _transmitAndExport(sendIr: true);
              },
            ),
            _pill(
              icon: Icons.bedtime_rounded,
              label: _timerMinutes == 0 ? 'טיימר' : 'טיימר: $_timerMinutes דק׳',
              active: _timerMinutes > 0,
              onTap: () => _pickOptionSheet<int>(
                title: 'טיימר כיבוי',
                subtitle: 'כיבוי אוטומטי למזגן',
                options: _timerChoices
                    .map((m) =>
                        MapEntry<int, String>(m, m == 0 ? 'כבוי' : '$m דקות'))
                    .toList(),
                currentValue: _timerMinutes,
                onSelected: (m) => _setTimer(m),
              ),
            ),
            _pill(
              icon: Icons.record_voice_over_rounded,
              label: 'פירוט מצב',
              onTap: () =>
                  kAir.invokeMethod('announceStatus', {'text': _spokenStatus()}),
            ),
          ],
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
                'חדרים ומזגנים שמורים',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
            ),
            _pill(
              icon: Icons.add_rounded,
              label: 'חדר חדש',
              active: true,
              onTap: _addRoomDialog,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ..._rooms.asMap().entries.map((entry) {
          final i = entry.key;
          final r = entry.value;
          final name = (r['name'] ?? 'חדר').toString();
          final brand = (r['brand'] ?? 'tadiran').toString();
          final active = name == _roomName;
          return _GlowFocus(
            margin: const EdgeInsets.only(bottom: 8),
            radius: 16,
            onActivate: () async {
              setState(() {
                _roomName = name;
                _brand = brand;
                _temp = ((r['temp'] as num?)?.toInt() ?? 24)
                    .clamp(_minTemp, _maxTemp);
                _mode = (r['mode'] ?? 'cool').toString();
                _fan = (r['fan'] ?? 'auto').toString();
                _tab = 0;
              });
              await _transmitAndExport(sendIr: false);
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: active
                    ? const Color(0x2438BDF8)
                    : const Color(0xB80D1321),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: active
                      ? const Color(0x8838BDF8)
                      : const Color(0x22FFFFFF),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.meeting_room_rounded,
                      color: Color(0xFF38BDF8)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                              fontSize: 14.5, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${_brandLabels[brand] ?? brand} • ${r['temp'] ?? 24}°',
                          style: const TextStyle(
                              fontSize: 11.2, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                  if (_rooms.length > 1)
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 19),
                      onPressed: () async {
                        _rooms.removeAt(i);
                        await _prefs?.setString('pa_rooms', jsonEncode(_rooms));
                        setState(() {});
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

  Widget _buildAboutSubpage() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: _pill(
            icon: Icons.arrow_forward_rounded,
            label: 'חזרה להגדרות',
            onTap: () => setState(() => _inAboutSubpage = false),
          ),
        ),
        const SizedBox(height: 12),
        _settingsCard('אודות • פוֹן קוֹל', [
          const Text(
            'Phone Air • גרסה 1.0 • מבית פוֹן קוֹל',
            style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Text(
            'האפליקציה פותחה על ידי פוֹן קוֹל — כל מה שצריך לפלאפון הכשר במקום אחד. תמיכה: phonekol6512@gmail.com',
            style: TextStyle(
                fontSize: 12.8, color: Color(0xFFCBD5E1), height: 1.5),
          ),
          const SizedBox(height: 10),
          const Text(
            'מבית פוֹן קוֹל מחכות לכם עוד מגוון רחב של אפליקציות וכלים חכמים למכשיר הכשר וחצי הטאץ׳ — כולם מתעדכנים ומתרחבים כל הזמן באתר שלנו.',
            style: TextStyle(
                fontSize: 12.3, color: Color(0xFFE2E8F0), height: 1.55),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0x1E38BDF8),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x5538BDF8)),
            ),
            child: const Text(
              'המלצה: הגדירו את Phone Home כמסך הבית הראשי במכשיר — כך מצב המזגן והטמפרטורה מוצגים חי, והעוזר הקולי מפעיל הכול ממקום אחד בצורה הטובה ביותר.',
              style: TextStyle(
                  fontSize: 12, color: Color(0xFFBAE6FD), height: 1.45),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _pill(
                icon: Icons.public_rounded,
                label: 'אתר פוֹן קוֹל',
                active: true,
                onTap: () =>
                    kAir.invokeMethod('openUrl', {'url': kPhoneKolSite}),
              ),
              _pill(
                icon: Icons.call_rounded,
                label: '077-301-6512',
                active: true,
                onTap: () =>
                    kAir.invokeMethod('openUrl', {'url': 'tel:0773016512'}),
              ),
            ],
          ),
        ]),
      ],
    );
  }

  Widget _buildSettingsTab() {
    if (_inAboutSubpage) return _buildAboutSubpage();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text(
          'הגדרות',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        _settingsCard('מותג ופרוטוקול IR', [
          _settingSelectRow(
            icon: Icons.settings_remote_rounded,
            title: 'מותג המזגן הפעיל',
            subtitle: 'קובע את קוד השידור האינפרא-אדום',
            valueLabel: _brandLabels[_brand] ?? _brand,
            onTap: () => _pickOptionSheet<String>(
              title: 'בחירת מותג מזגן',
              subtitle: 'בחרו את היצרן התואם למזגן בחדר',
              options: _brandLabels.entries.toList(),
              currentValue: _brand,
              onSelected: (v) async {
                _brand = v;
                await _transmitAndExport(sendIr: true);
              },
            ),
          ),
          _settingSelectRow(
            icon: Icons.ac_unit_rounded,
            title: 'מצב פעולה ברירת מחדל',
            subtitle: 'קירור, חימום, ייבוש או אוורור',
            valueLabel: _modeLabels[_mode] ?? _mode,
            onTap: () => _pickOptionSheet<String>(
              title: 'מצב פעולה',
              subtitle: 'בחרו מצב עבודה מתוך הרשימה',
              options: _modeLabels.entries.toList(),
              currentValue: _mode,
              onSelected: (v) async {
                _mode = v;
                await _transmitAndExport(sendIr: true);
              },
            ),
          ),
          _settingSelectRow(
            icon: Icons.air_rounded,
            title: 'עוצמת מאוורר',
            subtitle: 'מהירות זרימת האוויר',
            valueLabel: _fanLabels[_fan] ?? _fan,
            onTap: () => _pickOptionSheet<String>(
              title: 'עוצמת מאוורר',
              subtitle: 'בחרו עוצמה מתוך הרשימה',
              options: _fanLabels.entries.toList(),
              currentValue: _fan,
              onSelected: (v) async {
                _fan = v;
                await _transmitAndExport(sendIr: true);
              },
            ),
          ),
          _settingSelectRow(
            icon: Icons.swap_vert_rounded,
            title: 'כיוון תריסים',
            subtitle: 'שליטה בתנועת התריס האנכי והאופקי',
            valueLabel: _swingLabels[_swing] ?? _swing,
            onTap: () => _pickOptionSheet<String>(
              title: 'כיוון תריסים',
              subtitle: 'בחרו מצב תריס',
              options: _swingLabels.entries.toList(),
              currentValue: _swing,
              onSelected: (v) async {
                _swing = v;
                await _transmitAndExport(sendIr: true);
              },
            ),
          ),
        ]),
        _settingsCard('חיבור למסך הבית ואודות', [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'קבלת פקודות ממסך הבית',
              style: TextStyle(fontSize: 13),
            ),
            subtitle: const Text(
              'מאפשר ל-Phone Home להדליק, לכבות ולשנות טמפרטורה ומצב חי.',
              style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
            ),
            value: _externalLink,
            onChanged: (v) async {
              _externalLink = v;
              await _transmitAndExport(sendIr: false);
              setState(() {});
            },
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: _pill(
              icon: Icons.info_outline_rounded,
              label: 'אודות • פוֹן קוֹל',
              onTap: () => setState(() => _inAboutSubpage = true),
            ),
          ),
        ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _buildRemoteTab(),
      _buildRoomsTab(),
      _buildSettingsTab(),
    ];
    final safeTab = _tab.clamp(0, pages.length - 1);

    const navItems = <Map<String, dynamic>>[
      {'icon': Icons.settings_remote_rounded, 'label': 'שלט', 'idx': 0},
      {'icon': Icons.meeting_room_rounded, 'label': 'חדרים', 'idx': 1},
      {'icon': Icons.settings_rounded, 'label': 'הגדרות', 'idx': 2},
    ];

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 450),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.52, 1.0],
            colors: [
              _modeTint,
              Color.lerp(_modeTint, const Color(0xFF04070D), 0.72)!,
              const Color(0xFF04070D),
            ],
          ),
        ),
        child: SafeArea(child: pages[safeTab]),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(6, 4, 6, 6),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xE00B111E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x28FFFFFF)),
          ),
          child: Row(
            children: navItems.map((item) {
              final idx = item['idx'] as int;
              final active = safeTab == idx;
              final color =
                  active ? const Color(0xFF38BDF8) : const Color(0xFFCBD5E1);
              return Expanded(
                child: _GlowFocus(
                  radius: 12,
                  onActivate: () => setState(() {
                    _inAboutSubpage = false;
                    _tab = idx;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(
                      color: active
                          ? const Color(0x2838BDF8)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(item['icon'] as IconData, size: 18, color: color),
                        const SizedBox(height: 2),
                        Text(
                          item['label'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: color,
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
