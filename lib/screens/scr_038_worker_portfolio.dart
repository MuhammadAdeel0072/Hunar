// GENERATED from the approved prototype: SCR-038 Worker Portfolio
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr038WorkerPortfolio extends StatelessWidget {
  const Scr038WorkerPortfolio({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0E7C46,
      children: [
        Bx(
          pad: [
            20,
            20,
            20,
            20
          ],
          bg: 0xFF0E7C46,
          child: Cl(
            [
              Ctr(
                Bx(
                  w: 72,
                  h: 72,
                  mar: [
                    0,
                    0,
                    8,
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
                        14,
                        700,
                        0xFF0E7C46,
                        ta: 'center'
                    )],
                    gap: 0,
                    ax: 'center',
                    mx: 'center'
              ))),
              Rt(
                [
                  TextSpan(
                    style: ts(
                      20,
                      700,
                      null
                    ),
                    children: [
                      TextSpan(
                        text: 'Ali Raza'
                )])],
                14,
                400,
                0xFFFFFFFF,
                ta: 'center'
              ),
              T(
                'Electrician • Verified • 4.8 stars (126)',
                12,
                400,
                0xFFFFFFFF,
                ta: 'center'
        )])),
        Bx(
          pad: [
            12,
            16,
            12,
            16
          ],
          bdB: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              T(
                'About',
                14,
                400,
                0xFF1F2937
              ),
              T(
                'Portfolio',
                14,
                700,
                0xFF0E7C46
              ),
              T(
                'Reviews',
                14,
                400,
                0xFF1F2937
              ),
              T(
                'Services',
                14,
                400,
                0xFF1F2937
            )],
            gap: 10,
            ax: 'center',
            mx: 'around'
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
              Gd(
                3,
                [
                  Bx(
                    h: 100,
                    bg: 0xFFDDEFE5,
                    r: [
                      8
                  ]),
                  Bx(
                    h: 100,
                    bg: 0xFFDDEFE5,
                    r: [
                      8
                  ]),
                  Bx(
                    h: 100,
                    bg: 0xFFDDEFE5,
                    r: [
                      8
                  ]),
                  Bx(
                    h: 100,
                    bg: 0xFFDDEFE5,
                    r: [
                      8
                  ]),
                  Bx(
                    h: 100,
                    bg: 0xFFDDEFE5,
                    r: [
                      8
                  ]),
                  Bx(
                    h: 100,
                    pad: [
                      40,
                      0,
                      0,
                      0
                    ],
                    bg: 0xFFCFE8D9,
                    r: [
                      8
                    ],
                    child: T(
                      'Video',
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
                ))],
                gap: 6,
                rgap: 6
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
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              Cl(
                [
                  T(
                    'Base fee',
                    12,
                    400,
                    0xFF6B7280
                  ),
                  Rt(
                    [
                      TextSpan(
                        style: ts(
                          null,
                          700,
                          null
                        ),
                        children: [
                          TextSpan(
                            text: 'Rs. 500'
                    )])],
                    14,
                    400,
                    0xFF1F2937
              )]),
              Fx(
                100,
                Bx(
                  h: 52,
                  bg: 0xFF0E7C46,
                  r: [
                    12
                  ],
                  child: Rw(
                    [
                      T(
                        'Request this worker',
                        15,
                        600,
                        0xFFFFFFFF
                    )],
                    gap: 0,
                    ax: 'center',
                    mx: 'center'
            )))],
            gap: 10,
            ax: 'center'
    ))]);
  }
}
