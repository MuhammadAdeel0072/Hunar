// GENERATED from the approved prototype: SCR-145 Funnel (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr145FunnelAdmin extends StatelessWidget {
  const Scr145FunnelAdmin({super.key});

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
                        text: 'Funnel'
                )])],
                14,
                400,
                0xFFFFFFFF
              ),
              T(
                'Last 30 days',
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
                    Rw(
                      [
                        T(
                          'Installs',
                          14,
                          400,
                          0xFF1F2937
                        ),
                        T(
                          '2,400',
                          14,
                          700,
                          0xFF1F2937
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      h: 6,
                      mar: [
                        6,
                        0,
                        0,
                        0
                      ],
                      bg: 0xFFE5E7EB,
                      r: [
                        3
                      ],
                      child: Cl(
                        [
                          Bx(
                            h: 6,
                            bg: 0xFF0E7C46,
                            r: [
                              3
              ])]))])),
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
                    Rw(
                      [
                        T(
                          'Sign-ups',
                          14,
                          400,
                          0xFF1F2937
                        ),
                        T(
                          '1,240',
                          14,
                          700,
                          0xFF1F2937
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      h: 6,
                      mar: [
                        6,
                        0,
                        0,
                        0
                      ],
                      bg: 0xFFE5E7EB,
                      r: [
                        3
                      ],
                      child: Cl(
                        [
                          Bx(
                            wf: 0.52,
                            h: 6,
                            bg: 0xFF0E7C46,
                            r: [
                              3
              ])]))])),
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
                    Rw(
                      [
                        T(
                          'Requests created',
                          14,
                          400,
                          0xFF1F2937
                        ),
                        T(
                          '610',
                          14,
                          700,
                          0xFF1F2937
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      h: 6,
                      mar: [
                        6,
                        0,
                        0,
                        0
                      ],
                      bg: 0xFFE5E7EB,
                      r: [
                        3
                      ],
                      child: Cl(
                        [
                          Bx(
                            wf: 0.25,
                            h: 6,
                            bg: 0xFF0E7C46,
                            r: [
                              3
              ])]))])),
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
                    Rw(
                      [
                        T(
                          'Bookings completed',
                          14,
                          400,
                          0xFF1F2937
                        ),
                        T(
                          '388',
                          14,
                          700,
                          0xFF1F2937
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      h: 6,
                      mar: [
                        6,
                        0,
                        0,
                        0
                      ],
                      bg: 0xFFE5E7EB,
                      r: [
                        3
                      ],
                      child: Cl(
                        [
                          Bx(
                            wf: 0.16,
                            h: 6,
                            bg: 0xFF0E7C46,
                            r: [
                              3
            ])]))]))],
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
