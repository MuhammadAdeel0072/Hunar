// Small layout kit used by the generated screens in lib/screens.
// It mirrors the prototype (flex rows/columns, cards, gradients, absolute stacks) with plain Flutter widgets.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

EdgeInsets _ei(List<double>? v) {
  if (v == null || v.isEmpty) return EdgeInsets.zero;
  switch (v.length) {
    case 1:
      return EdgeInsets.all(v[0]);
    case 2:
      return EdgeInsets.symmetric(vertical: v[0], horizontal: v[1]);
    case 3:
      return EdgeInsets.fromLTRB(v[1], v[0], v[1], v[2]);
    default:
      return EdgeInsets.fromLTRB(v[3], v[0], v[1], v[2]);
  }
}

BorderRadius _br(List<double> r) {
  if (r.length == 1) return BorderRadius.circular(r[0]);
  if (r.length == 2) {
    return BorderRadius.only(
        topLeft: Radius.circular(r[0]),
        bottomRight: Radius.circular(r[0]),
        topRight: Radius.circular(r[1]),
        bottomLeft: Radius.circular(r[1]));
  }
  return BorderRadius.only(
      topLeft: Radius.circular(r[0]),
      topRight: Radius.circular(r[1]),
      bottomRight: Radius.circular(r.length > 2 ? r[2] : r[0]),
      bottomLeft: Radius.circular(r.length > 3 ? r[3] : r[1]));
}

BorderSide _bs(List<dynamic>? b) => b == null
    ? BorderSide.none
    : BorderSide(width: (b[0] as num).toDouble(), color: Color(b[1] as int));

TextStyle ts(double? s, int? w, int? c,
        {double? h, double? ls, bool strike = false, bool italic = false}) =>
    TextStyle(
        fontSize: s,
        fontWeight:
            w == null ? null : FontWeight.values[(w ~/ 100 - 1).clamp(0, 8)],
        color: c == null ? null : Color(c),
        height: h,
        letterSpacing: ls,
        decoration: strike ? TextDecoration.lineThrough : null,
        fontStyle: italic ? FontStyle.italic : null);

TextAlign _ta(String a) => a == 'center'
    ? TextAlign.center
    : (a == 'right' ? TextAlign.right : TextAlign.left);

Widget T(String t, double s, int w, int c,
        {double? h,
        double? ls,
        bool strike = false,
        String ta = 'left',
        int? ml,
        bool rtl = false}) =>
    Text(t,
        style: ts(s, w, c, h: h, ls: ls, strike: strike),
        textAlign: _ta(ta),
        maxLines: ml,
        overflow: ml == null ? null : TextOverflow.ellipsis,
        textDirection: rtl ? TextDirection.rtl : null);

Widget Rt(List<InlineSpan> parts, double s, int w, int c,
        {double? h,
        double? ls,
        String ta = 'left',
        int? ml,
        bool rtl = false}) =>
    Text.rich(TextSpan(style: ts(s, w, c, h: h, ls: ls), children: parts),
        textAlign: _ta(ta),
        maxLines: ml,
        overflow: ml == null ? null : TextOverflow.ellipsis,
        textDirection: rtl ? TextDirection.rtl : null);

InlineSpan Ws(Widget w) =>
    WidgetSpan(child: w, alignment: PlaceholderAlignment.middle);

/// Box: size, padding, margin, colour, gradient, radius, border, shadow.
class Bx extends StatelessWidget {
  const Bx(
      {super.key,
      this.w,
      this.h,
      this.wf,
      this.maxWf,
      this.minH,
      this.pad,
      this.mar,
      this.bg,
      this.grad,
      this.r,
      this.bd,
      this.bdT,
      this.bdR,
      this.bdB,
      this.bdL,
      this.dash = false,
      this.shadow,
      this.clip = false,
      this.child});
  final double? w, h, wf, maxWf, minH;
  final List<double>? pad, mar, r;
  final int? bg;
  final List<dynamic>? grad, bd, bdT, bdR, bdB, bdL, shadow;
  final bool dash, clip;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    Border? border;
    if (!dash && bd != null) {
      border = Border.all(
          width: (bd![0] as num).toDouble(), color: Color(bd![1] as int));
    } else if (bdT != null || bdR != null || bdB != null || bdL != null) {
      border = Border(
          top: _bs(bdT), right: _bs(bdR), bottom: _bs(bdB), left: _bs(bdL));
    }
    Gradient? g;
    if (grad != null) {
      final a = (grad![0] as num).toDouble();
      final cols = [for (final c in grad!.sublist(1)) Color(c as int)];
      final al = <double, List<Alignment>>{
            180: [Alignment.topCenter, Alignment.bottomCenter],
            135: [Alignment.topLeft, Alignment.bottomRight],
            90: [Alignment.centerLeft, Alignment.centerRight],
            0: [Alignment.bottomCenter, Alignment.topCenter]
          }[a] ??
          [Alignment.topLeft, Alignment.bottomRight];
      g = LinearGradient(begin: al[0], end: al[1], colors: cols);
    }
    final deco = BoxDecoration(
      color: bg == null ? null : Color(bg!),
      gradient: g,
      borderRadius: r == null ? null : _br(r!),
      border: border,
      boxShadow: shadow == null
          ? null
          : [
              BoxShadow(
                  offset: Offset((shadow![0] as num).toDouble(),
                      (shadow![1] as num).toDouble()),
                  blurRadius: (shadow![2] as num).toDouble(),
                  color: Color(shadow![3] as int),
                  spreadRadius:
                      shadow!.length > 4 ? (shadow![4] as num).toDouble() : 0)
            ],
    );
    Widget c = Container(
        width: w,
        height: h,
        constraints: minH == null ? null : BoxConstraints(minHeight: minH!),
        padding: _ei(pad),
        decoration: deco,
        clipBehavior: clip && r != null ? Clip.antiAlias : Clip.none,
        child: child);
    if (dash && bd != null) {
      c = CustomPaint(
          foregroundPainter: _Dash(Color(bd![1] as int),
              (bd![0] as num).toDouble(), r == null ? 0 : r![0]),
          child: c);
    }
    if (maxWf != null) {
      c = ConstrainedBox(
          constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * maxWf!),
          child: c);
    }
    if (wf != null) {
      c = Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(widthFactor: wf, child: c));
    }
    if (mar != null) {
      final margin = _ei(mar);
      c = Padding(
        padding: EdgeInsets.fromLTRB(
          margin.left < 0 ? 0 : margin.left,
          margin.top < 0 ? 0 : margin.top,
          margin.right < 0 ? 0 : margin.right,
          margin.bottom < 0 ? 0 : margin.bottom,
        ),
        child: c,
      );
      final dx = margin.left < 0 ? margin.left : 0.0;
      final dy = margin.top < 0 ? margin.top : 0.0;
      if (dx != 0 || dy != 0) {
        c = Transform.translate(offset: Offset(dx, dy), child: c);
      }
    }
    return c;
  }
}

class _Dash extends CustomPainter {
  _Dash(this.color, this.width, this.radius);
  final Color color;
  final double width, radius;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
          RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + 6, m.length)), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Markers read by Rw / Cl / St.
class Fx extends StatelessWidget {
  const Fx(this.flex, this.child, {super.key});
  final int flex;
  final Widget child;
  @override
  Widget build(BuildContext c) => child;
}

class Nf extends StatelessWidget {
  const Nf(this.child, {super.key});
  final Widget child;
  @override
  Widget build(BuildContext c) => child;
}

class Ps extends StatelessWidget {
  const Ps(this.child,
      {super.key, this.l, this.t, this.r, this.b, this.w, this.h});
  final Widget child;
  final double? l, t, r, b, w, h;
  @override
  Widget build(BuildContext c) => child;
}

MainAxisAlignment _mx(String m) =>
    {
      'center': MainAxisAlignment.center,
      'end': MainAxisAlignment.end,
      'between': MainAxisAlignment.spaceBetween,
      'around': MainAxisAlignment.spaceAround
    }[m] ??
    MainAxisAlignment.start;
CrossAxisAlignment _ax(String a) =>
    {
      'center': CrossAxisAlignment.center,
      'end': CrossAxisAlignment.end,
      'stretch': CrossAxisAlignment.stretch
    }[a] ??
    CrossAxisAlignment.start;

Widget _flex(Axis axis, List<Widget> kids, double gap, String ax, String mx) {
  final horiz = axis == Axis.horizontal;
  final items = <Widget>[];
  var hasFlex = false;
  for (var i = 0; i < kids.length; i++) {
    final k = kids[i];
    if (i > 0 && gap > 0) {
      items.add(SizedBox(width: horiz ? gap : 0, height: horiz ? 0 : gap));
    }
    if (k is Fx) {
      hasFlex = true;
      items.add(Expanded(flex: k.flex, child: k.child));
    } else if (k is Nf) {
      items.add(k.child);
    } else if (k is Spacer) {
      hasFlex = true;
      items.add(k);
    } else if (horiz) {
      items.add(Flexible(child: k));
    } else {
      items.add(k);
    }
  }
  if (horiz) {
    final row = Row(
        crossAxisAlignment: _ax(ax),
        mainAxisAlignment: _mx(mx),
        mainAxisSize:
            hasFlex || mx != 'start' ? MainAxisSize.max : MainAxisSize.min,
        children: items);
    return ax == 'stretch' ? IntrinsicHeight(child: row) : row;
  }
  return Column(
      crossAxisAlignment: _ax(ax),
      mainAxisAlignment: _mx(mx),
      mainAxisSize: hasFlex ? MainAxisSize.max : MainAxisSize.min,
      children: items);
}

Widget Rw(List<Widget> children,
        {double gap = 0, String ax = 'start', String mx = 'start'}) =>
    _flex(Axis.horizontal, children, gap, ax, mx);
Widget Cl(List<Widget> children,
        {double gap = 0, String ax = 'stretch', String mx = 'start'}) =>
    _flex(Axis.vertical, children, gap, ax, mx);

Widget Wp(List<Widget> children,
        {double gap = 0,
        double rgap = 0,
        String ax = 'center',
        String mx = 'start'}) =>
    Wrap(
        spacing: gap,
        runSpacing: rgap,
        crossAxisAlignment: ax == 'center'
            ? WrapCrossAlignment.center
            : WrapCrossAlignment.start,
        alignment: {
              'center': WrapAlignment.center,
              'between': WrapAlignment.spaceBetween,
              'end': WrapAlignment.end
            }[mx] ??
            WrapAlignment.start,
        children: [
          for (final c in children) c is Fx ? c.child : (c is Nf ? c.child : c)
        ]);

Widget Gd(int cols, List<Widget> children, {double gap = 0, double rgap = 0}) {
  final rows = <Widget>[];
  for (var i = 0; i < children.length; i += cols) {
    final cells = <Widget>[];
    for (var j = 0; j < cols; j++) {
      if (j > 0) cells.add(SizedBox(width: gap));
      cells.add(Expanded(
          child: i + j < children.length ? children[i + j] : const SizedBox()));
    }
    if (rows.isNotEmpty) rows.add(SizedBox(height: rgap));
    rows.add(IntrinsicHeight(
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch, children: cells)));
  }
  return Column(mainAxisSize: MainAxisSize.min, children: rows);
}

Widget St(List<Widget> children, {bool clip = false}) =>
    Stack(clipBehavior: clip ? Clip.hardEdge : Clip.none, children: [
      for (final c in children)
        c is Ps
            ? Positioned(
                left: c.l,
                top: c.t,
                right: c.r,
                bottom: c.b,
                width: c.w,
                height: c.h,
                child: c.child)
            : c,
    ]);

Widget Rot(double deg, Widget child) =>
    Transform.rotate(angle: deg * math.pi / 180, child: child);
Widget Ctr(Widget child) => Center(heightFactor: 1, child: child);
Widget Al(String a, Widget child) => Align(
    alignment: a == 'end'
        ? Alignment.centerRight
        : (a == 'center' ? Alignment.center : Alignment.centerLeft),
    child: child);

/// SVG icon / illustration. w/h null = fill the parent (used for map backgrounds).
Widget Sv(String svg, {double? w, double? h}) => (w == null || h == null)
    ? SizedBox.expand(child: SvgPicture.string(svg, fit: BoxFit.cover))
    : SvgPicture.string(svg, width: w, height: h);

Widget Img(String asset,
        {double? w, double? h, String fit = 'cover', double ay = 0}) =>
    Image.asset(asset,
        width: w,
        height: h,
        fit: fit == 'cover'
            ? BoxFit.cover
            : (fit == 'w' ? BoxFit.fitWidth : BoxFit.contain),
        alignment: Alignment(0, ay));

Widget Sw(bool on) => Container(
    width: 44,
    height: 26,
    decoration: BoxDecoration(
        color: on ? const Color(0xFF0E7C46) : const Color(0xFFD1D5DB),
        borderRadius: BorderRadius.circular(13)),
    alignment: on ? Alignment.centerRight : Alignment.centerLeft,
    padding: const EdgeInsets.all(3),
    child: Container(
        width: 20,
        height: 20,
        decoration:
            const BoxDecoration(color: Colors.white, shape: BoxShape.circle)));

class Ring extends StatelessWidget {
  const Ring(this.pct, this.size, this.color, this.child, {super.key});
  final double pct, size;
  final int color;
  final Widget child;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
          painter: _RingPainter(pct, Color(color)),
          child: Center(child: child)));
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.pct, this.color);
  final double pct;
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromLTWH(0, 0, s.width, s.height).deflate(8);
    c.drawArc(
        r,
        0,
        math.pi * 2,
        false,
        Paint()
          ..color = const Color(0xFFE5E7EB)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14);
    c.drawArc(
        r,
        -math.pi / 2,
        math.pi * 2 * pct / 100,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Page scaffold: scrolls when the content is taller than the phone, otherwise fills the screen
/// (so bottom buttons stay at the bottom, like the prototype).
class Screen extends StatelessWidget {
  const Screen(
      {super.key,
      required this.children,
      this.topBg = 0xFFFFFFFF,
      this.bg = 0xFFFFFFFF});
  final List<Widget> children;
  final int topBg, bg;
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Color(bg),
        body: DefaultTextStyle.merge(
          style: ts(14, 400, 0xFF1F2937),
          child: Column(children: [
            Container(
                height: MediaQuery.of(context).padding.top,
                color: Color(topBg)),
            Expanded(
              child: LayoutBuilder(
                builder: (context, cs) => SingleChildScrollView(
                  child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: cs.maxHeight),
                      child: IntrinsicHeight(
                          child: _flex(
                              Axis.vertical, children, 0, 'stretch', 'start'))),
                ),
              ),
            ),
          ]),
        ),
      );
}
