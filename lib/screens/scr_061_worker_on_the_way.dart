// GENERATED from the approved prototype: SCR-061 Worker On the Way
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr061WorkerOnTheWay extends StatelessWidget {
  const Scr061WorkerOnTheWay({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFDDEFE5,
      children: [
        Bx(
          h: 340,
          bg: 0xFFDDEFE5,
          child: St(
            [
              Ps(
                Rot(
                  -25,
                  Bx(
                    w: 130,
                    h: 4,
                    bg: 0xFF0E7C46
                )),
                l: 60,
                t: 220,
                w: 130,
                h: 4
              ),
              Ps(
                Bx(
                  w: 22,
                  h: 22,
                  bg: 0xFF0E7C46,
                  r: [
                    999
                  ],
                  bd: [
                    4,
                    0xFFFFFFFF
                ]),
                l: 180,
                t: 160,
                w: 22,
                h: 22
        )])),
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
                'Ali is on the way',
                20,
                700,
                0xFF1F2937
              ),
              T(
                'About 12 min • 1.8 km (approximate)',
                12,
                400,
                0xFF6B7280
              ),
              Bx(
                pad: [
                  12,
                  12,
                  12,
                  12
                ],
                bg: 0xFFE8F5EE,
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'Arriving soon alert at 500 m. Sharing stops when Ali arrives.',
                  14,
                  400,
                  0xFF1F2937
              )),
              Bx(
                pad: [
                  12,
                  12,
                  12,
                  12
                ],
                bg: 0xFFFFFFFF,
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    Nf(
                      Bx(
                        w: 44,
                        h: 44,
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
                              0xFF0E7C46
                          )],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                    ))),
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
                                    text: 'Ali Raza'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Fan repair • Rs. 450',
                            12,
                            400,
                            0xFF6B7280
                  )]))],
                  gap: 10,
                  ax: 'center'
            ))],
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
                      'Open live map',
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
                      h: 52,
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
                            'Call',
                            15,
                            600,
                            0xFF0E7C46
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                    )),
                    Bx(
                      h: 52,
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
                            'Chat',
                            15,
                            600,
                            0xFF0E7C46
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                  ))],
                  gap: 10,
                  ax: 'center'
            ))],
            gap: 12
    ))]);
  }
}
