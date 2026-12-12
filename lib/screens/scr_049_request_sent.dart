// GENERATED from the approved prototype: SCR-049 Request Sent
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr049RequestSent extends StatelessWidget {
  const Scr049RequestSent({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFFFFFFF,
      children: [
        Ctr(
          Bx(
            w: 240,
            h: 240,
            mar: [
              28,
              0,
              0,
              0
            ],
            child: St(
              [
                Rw(
                  [
                    Bx(
                      w: 92,
                      h: 92,
                      bg: 0xFF0E7C46,
                      r: [
                        999
                      ],
                      child: Cl(
                        [
                          T(
                            '12:40',
                            22,
                            700,
                            0xFFFFFFFF
                          ),
                          T(
                            'left',
                            10,
                            400,
                            0xFFFFFFFF
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                  ))],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
                ),
                Ps(
                  Bx(
                    bg: 0x0F0E7C46,
                    r: [
                      999
                  ]),
                  l: 0,
                  t: 0,
                  r: 0,
                  b: 0
                ),
                Ps(
                  Bx(
                    bg: 0x1A0E7C46,
                    r: [
                      999
                  ]),
                  l: 28,
                  t: 28,
                  r: 28,
                  b: 28
                ),
                Ps(
                  Bx(
                    bg: 0x290E7C46,
                    r: [
                      999
                  ]),
                  l: 56,
                  t: 56,
                  r: 56,
                  b: 56
        )]))),
        Bx(
          pad: [
            12,
            24,
            0,
            24
          ],
          child: Cl(
            [
              T(
                'Looking for workers',
                22,
                700,
                0xFF1F2937,
                ta: 'center'
              ),
              Bx(
                mar: [
                  6,
                  0,
                  0,
                  0
                ],
                child: T(
                  '9 workers near you were notified. Offers appear here live.',
                  14,
                  400,
                  0xFF6B7280,
                  ta: 'center'
        ))])),
        Bx(
          pad: [
            12,
            14,
            12,
            14
          ],
          mar: [
            18,
            16,
            0,
            16
          ],
          bg: 0xFFFFFFFF,
          r: [
            16
          ],
          bd: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              Fx(
                100,
                Cl(
                  [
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
                              text: 'Fan repair'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Rs. 400 • Johar Town • Today, 5 pm',
                      12,
                      400,
                      0xFF6B7280
              )])),
              Bx(
                pad: [
                  6,
                  10,
                  6,
                  10
                ],
                bg: 0xFFE8F5EE,
                r: [
                  12
                ],
                child: T(
                  '2 offers',
                  12,
                  700,
                  0xFF0A5C35
            ))],
            gap: 12,
            ax: 'center'
        )),
        const Spacer(
        ),
        Bx(
          pad: [
            12,
            16,
            18,
            16
          ],
          bg: 0xFFFFFFFF,
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              Bx(
                h: 54,
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'View offers',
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
                  10,
                  0,
                  0,
                  0
                ],
                child: Rw(
                  [
                    Bx(
                      h: 46,
                      bg: 0xFFFFFFFF,
                      r: [
                        12
                      ],
                      bd: [
                        1.5,
                        0xFF0E7C46
                      ],
                      child: Rw(
                        [
                          T(
                            'Raise price',
                            15,
                            600,
                            0xFF0E7C46
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                    )),
                    Bx(
                      h: 46,
                      bg: 0xFFFFFFFF,
                      r: [
                        12
                      ],
                      bd: [
                        1.5,
                        0xFF0E7C46
                      ],
                      child: Rw(
                        [
                          T(
                            'Cancel',
                            15,
                            600,
                            0xFFB3261E
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                  ))],
                  gap: 10,
                  ax: 'center'
    ))]))]);
  }
}
