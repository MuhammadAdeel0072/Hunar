// GENERATED from the approved prototype: SCR-005 Customer Sign-up Done
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr005CustomerSignUpDone extends StatelessWidget {
  const Scr005CustomerSignUpDone({super.key});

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
                  64,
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
                      40,
                      700,
                      0xFF0E7C46,
                      ta: 'center'
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              T(
                'You are all set',
                20,
                700,
                0xFF1F2937,
                ta: 'center'
              ),
              T(
                'Your account is ready. Find trusted workers near you.',
                14,
                400,
                0xFF6B7280,
                ta: 'center'
            )],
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
                      'Start searching',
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
