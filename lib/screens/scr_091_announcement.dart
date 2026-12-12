// GENERATED from the approved prototype: SCR-091 Announcement
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr091Announcement extends StatelessWidget {
  const Scr091Announcement({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0E7C46,
      children: [
        Bx(
          h: 200,
          bg: 0xFF0E7C46,
          child: Rw(
            [
              T(
                'Announcement banner',
                20,
                700,
                0xFFFFFFFF
            )],
            gap: 0,
            ax: 'center',
            mx: 'center'
        )),
        Bx(
          pad: [
            16,
            16,
            16,
            16
          ],
          child: Cl(
            [
              T(
                'Rs. 0 registration fee extended',
                20,
                700,
                0xFF1F2937
              ),
              T(
                '08 Dec 2026',
                12,
                400,
                0xFF6B7280
              ),
              T(
                'Workers in Lahore can still register free until 31 January 2027. Complete your profile to get approved faster.',
                14,
                400,
                0xFF1F2937
            )],
            gap: 12
        )),
        const Spacer(
        ),
        Bx(
          pad: [
            16,
            16,
            16,
            16
          ],
          child: Cl(
            [
              Bx(
                h: 52,
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'Learn more',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 12
    ))]);
  }
}
