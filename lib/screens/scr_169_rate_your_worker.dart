// GENERATED from the approved prototype: SCR-169 Rate Your Worker
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr169RateYourWorker extends StatelessWidget {
  const Scr169RateYourWorker({super.key});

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
                w: 88,
                h: 88,
                mar: [
                  48,
                  0,
                  0,
                  0
                ],
                bg: 0xFFE8F5EE,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'A',
                      30,
                      700,
                      0xFF0E7C46,
                      ta: 'center'
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              T(
                'How was Ali Raza?',
                20,
                700,
                0xFF1F2937,
                ta: 'center'
              ),
              T(
                'Fan repair • Completed today',
                12,
                400,
                0xFF6B7280,
                ta: 'center'
              ),
              T(
                '★★★★☆',
                40,
                400,
                0xFFB26A00,
                ls: 8,
                ta: 'center'
              ),
              T(
                'Tap a star. You can write a review later from the booking.',
                12,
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
                      'Submit rating',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                mar: [
                  12,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Skip for now',
                  12,
                  400,
                  0xFF6B7280,
                  ta: 'center'
            ))],
            gap: 12
    ))]);
  }
}
