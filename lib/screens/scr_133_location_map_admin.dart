// GENERATED from the approved prototype: SCR-133 Location Map (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr133LocationMapAdmin extends StatelessWidget {
  const Scr133LocationMapAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0A5C35,
      children: [
        Bx(
          pad: [
            20,
            20,
            20,
            20
          ],
          bg: 0xFF0A5C35,
          child: Cl(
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
                        text: 'Location map'
                )])],
                14,
                400,
                0xFFFFFFFF
              ),
              T(
                'Operations • Last 30 days',
                12,
                400,
                0xFFFFFFFF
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
              Rw(
                [
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFF0E7C46,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: T(
                      'Requests',
                      14,
                      400,
                      0xFFFFFFFF
                  )),
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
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
                    child: T(
                      'Workers',
                      14,
                      400,
                      0xFF1F2937
                  )),
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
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
                    child: T(
                      'No results',
                      14,
                      400,
                      0xFF1F2937
                ))],
                gap: 10,
                ax: 'center'
              ),
              Bx(
                h: 330,
                bg: 0xFFDDEFE5,
                r: [
                  12
                ],
                child: St(
                  [
                    Ps(
                      Bx(
                        w: 18,
                        h: 18,
                        bg: 0xFF0E7C46,
                        r: [
                          999
                        ],
                        bd: [
                          3,
                          0xFFFFFFFF
                      ]),
                      l: 60,
                      t: 80,
                      w: 18,
                      h: 18
                    ),
                    Ps(
                      Bx(
                        w: 18,
                        h: 18,
                        bg: 0xFF0E7C46,
                        r: [
                          999
                        ],
                        bd: [
                          3,
                          0xFFFFFFFF
                      ]),
                      l: 180,
                      t: 150,
                      w: 18,
                      h: 18
                    ),
                    Ps(
                      Bx(
                        w: 18,
                        h: 18,
                        bg: 0xFFB26A00,
                        r: [
                          999
                        ],
                        bd: [
                          3,
                          0xFFFFFFFF
                      ]),
                      l: 250,
                      t: 240,
                      w: 18,
                      h: 18
                    ),
                    Ps(
                      Bx(
                        w: 18,
                        h: 18,
                        bg: 0xFFB26A00,
                        r: [
                          999
                        ],
                        bd: [
                          3,
                          0xFFFFFFFF
                      ]),
                      l: 100,
                      t: 250,
                      w: 18,
                      h: 18
              )])),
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
                child: Cl(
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
                              text: 'Gujranwala'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      '18 searches with no worker. Recruit here.',
                      12,
                      400,
                      0xFF6B7280
            )]))],
            gap: 12
        )),
        const Spacer(
        ),
        Bx(
          h: 64,
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              Fx(
                100,
                Rw(
                  [
                    T(
                      'Dashboard',
                      12,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Rw(
                  [
                    T(
                      'Approvals',
                      12,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Rw(
                  [
                    T(
                      'Payments',
                      12,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Rw(
                  [
                    T(
                      'Support',
                      12,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Rw(
                  [
                    T(
                      'More',
                      12,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 0,
            ax: 'stretch'
    ))]);
  }
}
