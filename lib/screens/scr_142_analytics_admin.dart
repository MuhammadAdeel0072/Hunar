// GENERATED from the approved prototype: SCR-142 Analytics (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr142AnalyticsAdmin extends StatelessWidget {
  const Scr142AnalyticsAdmin({super.key});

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
                        text: 'Analytics'
                )])],
                14,
                400,
                0xFFFFFFFF
              ),
              T(
                'Admin accounts not counted',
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
                    bg: 0xFFFFFFFF,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: T(
                      'Today',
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
                    bg: 0xFF0E7C46,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: T(
                      '7 days',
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
                      '30 days',
                      14,
                      400,
                      0xFF1F2937
                ))],
                gap: 10,
                ax: 'center'
              ),
              Gd(
                2,
                [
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
                        T(
                          '86',
                          20,
                          700,
                          0xFF1F2937
                        ),
                        Rt(
                          [
                            TextSpan(
                              style: ts(
                                12,
                                null,
                                0xFF6B7280
                              ),
                              children: [
                                TextSpan(
                                  text: 'Active now'
                          )])],
                          14,
                          400,
                          0xFF1F2937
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
                        T(
                          '412',
                          20,
                          700,
                          0xFF1F2937
                        ),
                        Rt(
                          [
                            TextSpan(
                              style: ts(
                                12,
                                null,
                                0xFF6B7280
                              ),
                              children: [
                                TextSpan(
                                  text: 'Sign-ups'
                          )])],
                          14,
                          400,
                          0xFF1F2937
                )]))],
                gap: 10,
                rgap: 10
              ),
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
                              text: 'Active users'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    Bx(
                      h: 100,
                      mar: [
                        8,
                        0,
                        0,
                        0
                      ],
                      child: Rw(
                        [
                          Fx(
                            100,
                            Bx(
                              h: 30,
                              bg: 0xFF0E7C46,
                              r: [
                                4
                          ])),
                          Fx(
                            100,
                            Bx(
                              h: 48,
                              bg: 0xFF0E7C46,
                              r: [
                                4
                          ])),
                          Fx(
                            100,
                            Bx(
                              h: 44,
                              bg: 0xFF0E7C46,
                              r: [
                                4
                          ])),
                          Fx(
                            100,
                            Bx(
                              h: 70,
                              bg: 0xFF0E7C46,
                              r: [
                                4
                          ])),
                          Fx(
                            100,
                            Bx(
                              h: 90,
                              bg: 0xFF0E7C46,
                              r: [
                                4
                        ]))],
                        gap: 8,
                        ax: 'end'
              ))])),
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
                              text: 'Top searched'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Electrician 1,204 • Plumber 880 • AC Repair 645',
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
                      400,
                      0xFF6B7280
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
