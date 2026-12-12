// GENERATED from the approved prototype: SCR-004 Customer Sign-up Location
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr004CustomerSignUpLocation extends StatelessWidget {
  const Scr004CustomerSignUpLocation({super.key});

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
            0,
            16
          ],
          child: Cl(
            [
              T(
                'Step 2 of 3: Location',
                12,
                400,
                0xFF6B7280
              ),
              Bx(
                h: 6,
                bg: 0xFFE5E7EB,
                r: [
                  3
                ],
                child: Cl(
                  [
                    Bx(
                      wf: 0.66,
                      h: 6,
                      bg: 0xFF0E7C46,
                      r: [
                        3
              ])])),
              T(
                'Where do you need services?',
                20,
                700,
                0xFF1F2937
              ),
              Bx(
                h: 52,
                pad: [
                  0,
                  14,
                  0,
                  14
                ],
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    T(
                      'Search any place in Pakistan',
                      14,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center'
            ))],
            gap: 12
        )),
        Fx(
          100,
          Bx(
            mar: [
              12,
              16,
              12,
              16
            ],
            bg: 0xFFDDEFE5,
            r: [
              16
            ],
            child: St(
              [
                Ps(
                  Rot(
                    -45,
                    Bx(
                      w: 36,
                      h: 36,
                      bg: 0xFF0E7C46,
                      r: [
                        999
                  ])),
                  l: 150,
                  t: 110,
                  w: 36,
                  h: 36
        )]))),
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
                      'Continue',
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
                  14,
                  600,
                  0xFF0E7C46,
                  ta: 'center'
            ))],
            gap: 12
    ))]);
  }
}
