// GENERATED from the approved prototype: SCR-017 Splash
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr017Splash extends StatelessWidget {
  const Scr017Splash({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0E8A4E,
      children: [
        Fx(
          100,
          Bx(
            grad: [
              180,
              0xFF0E8A4E,
              0xFF0A5C35
            ],
            child: Cl(
              [
                Bx(
                  w: 96,
                  h: 96,
                  bg: 0xFFFFFFFF,
                  r: [
                    28
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="52" height="52" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14.7 6.3a4 4 0 0 0-5 5L3 18l3 3 6.7-6.7a4 4 0 0 0 5-5l-2.5 2.5-2.2-.7-.7-2.2z"/></svg>''',
                          w: 52,
                          h: 52
                    ))],
                    gap: 0,
                    ax: 'center',
                    mx: 'center'
                )),
                Bx(
                  mar: [
                    18,
                    0,
                    0,
                    0
                  ],
                  child: T(
                    'Hunar Near Me',
                    30,
                    700,
                    0xFFFFFFFF
                )),
                T(
                  'Trusted workers near you',
                  22,
                  400,
                  0xFFFFFFFF
                ),
                Bx(
                  mar: [
                    4,
                    0,
                    0,
                    0
                  ],
                  child: T(
                    'Find trusted skilled professionals near you',
                    13,
                    400,
                    0xFFCFE8D9
              ))],
              gap: 6,
              ax: 'center',
              mx: 'center'
        ))),
        Bx(
          pad: [
            0,
            0,
            26,
            0
          ],
          bg: 0xFF0A5C35,
          child: Cl(
            [
              Bx(
                pad: [
                  0,
                  0,
                  12,
                  0
                ],
                child: Rw(
                  [
                    Bx(
                      w: 8,
                      h: 8,
                      bg: 0xFFFFFFFF,
                      r: [
                        999
                    ]),
                    Bx(
                      w: 8,
                      h: 8,
                      bg: 0x80FFFFFF,
                      r: [
                        999
                    ]),
                    Bx(
                      w: 8,
                      h: 8,
                      bg: 0x40FFFFFF,
                      r: [
                        999
                  ])],
                  gap: 6,
                  ax: 'center',
                  mx: 'center'
              )),
              T(
                'Checking for updates • Version 1.1.0',
                12,
                400,
                0xFFCFE8D9,
                ta: 'center'
    )]))]);
  }
}
