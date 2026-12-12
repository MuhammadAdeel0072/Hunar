// GENERATED from the approved prototype: SCR-067 Review Submitted
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr067ReviewSubmitted extends StatelessWidget {
  const Scr067ReviewSubmitted({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFFFFFFF,
      children: [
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
                w: 96,
                h: 96,
                mar: [
                  72,
                  0,
                  0,
                  0
                ],
                bg: 0xFFE8F5EE,
                r: [
                  999
                ],
                child: Rw(
                  [
                    T(
                      '✓',
                      44,
                      400,
                      0xFF0E7C46,
                      ta: 'center'
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              T(
                'Thank you',
                20,
                700,
                0xFF1F2937,
                ta: 'center'
              ),
              T(
                'Your review helps other customers choose trusted workers.',
                14,
                400,
                0xFF6B7280,
                ta: 'center'
              ),
              Bx(
                pad: [
                  12,
                  12,
                  12,
                  12
                ],
                bg: 0xFFF4F7F5,
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'You can review each booking only once.',
                  14,
                  400,
                  0xFF1F2937,
                  ta: 'center'
            ))],
            gap: 12,
            ax: 'center'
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
                      'Back to home',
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
