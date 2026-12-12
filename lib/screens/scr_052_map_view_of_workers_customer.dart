// GENERATED from the approved prototype: SCR-052 Map View of Workers (Customer)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr052MapViewOfWorkersCustomer extends StatelessWidget {
  const Scr052MapViewOfWorkersCustomer({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFDDEFE5,
      children: [
        Fx(
          100,
          Bx(
            bg: 0xFFDDEFE5,
            child: St(
              [
                Ps(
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
                              '9 workers in range',
                              12,
                              400,
                              0xFF6B7280
                        )]),
                        T(
                          'Back to offers',
                          12,
                          600,
                          0xFF0E7C46
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                  )),
                  l: 16,
                  t: 16,
                  r: 16
                ),
                Ps(
                  Bx(
                    w: 250,
                    h: 250,
                    r: [
                      999
                    ],
                    bd: [
                      2,
                      0xFF0E7C46
                    ],
                    dash: true
                  ),
                  l: 70,
                  t: 150,
                  w: 250,
                  h: 250
                ),
                Ps(
                  Bx(
                    w: 20,
                    h: 20,
                    bg: 0xFFD93025,
                    r: [
                      999
                    ],
                    bd: [
                      3,
                      0xFFFFFFFF
                  ]),
                  l: 177,
                  t: 260,
                  w: 20,
                  h: 20
                ),
                Ps(
                  Bx(
                    w: 30,
                    h: 30,
                    bg: 0xFF0E7C46,
                    r: [
                      999
                    ],
                    bd: [
                      3,
                      0xFFFFFFFF
                    ],
                    child: T(
                      '4',
                      14,
                      400,
                      0xFFFFFFFF,
                      h: 1.71,
                      ta: 'center'
                  )),
                  l: 110,
                  t: 200,
                  w: 30,
                  h: 30
                ),
                Ps(
                  Bx(
                    w: 30,
                    h: 30,
                    bg: 0xFF0E7C46,
                    r: [
                      999
                    ],
                    bd: [
                      3,
                      0xFFFFFFFF
                    ],
                    child: T(
                      '3',
                      14,
                      400,
                      0xFFFFFFFF,
                      h: 1.71,
                      ta: 'center'
                  )),
                  l: 250,
                  t: 300,
                  w: 30,
                  h: 30
        )]))),
        Bx(
          pad: [
            12,
            12,
            12,
            12
          ],
          mar: [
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
          child: Cl(
            [
              Rw(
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
                          'Offer Rs. 400 • ~1.2 km • 4.8 stars',
                          12,
                          400,
                          0xFF6B7280
                )]))],
                gap: 10,
                ax: 'center'
    )]))]);
  }
}
