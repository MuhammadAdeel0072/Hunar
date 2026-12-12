// GENERATED from the approved prototype: SCR-063 Cancel Booking
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr063CancelBooking extends StatelessWidget {
  const Scr063CancelBooking({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0E7C46,
      children: [
        Bx(
          pad: [
            16,
            16,
            16,
            16
          ],
          bg: 0xFF0E7C46,
          r: [
            0,
            0,
            22,
            22
          ],
          child: Cl(
            [
              Rw(
                [
                  Nf(
                    Sv(
                      r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg>''',
                      w: 26,
                      h: 26
                  )),
                  Fx(
                    100,
                    Cl(
                      [
                        T(
                          'Cancel booking',
                          18,
                          700,
                          0xFFFFFFFF
                        ),
                        T(
                          'Fan repair • No. 2231',
                          12,
                          400,
                          0xFFCFE8D9
                )]))],
                gap: 10,
                ax: 'center'
        )])),
        Bx(
          pad: [
            12,
            14,
            12,
            14
          ],
          mar: [
            16,
            16,
            0,
            16
          ],
          bg: 0xFFFFF3D6,
          r: [
            14
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#B26A00" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/></svg>''',
                  w: 20,
                  h: 20
              )),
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
                        text: 'Free cancellation'
                  )]),
                  TextSpan(
                    text: ' before the worker arrives. Ali Raza has not started travel yet.'
                )],
                13,
                400,
                0xFF7A5200,
                h: 1.4
            )],
            gap: 10,
            ax: 'stretch'
        )),
        Bx(
          mar: [
            18,
            16,
            10,
            16
          ],
          child: T(
            'Why are you cancelling?',
            14,
            700,
            0xFF1F2937
        )),
        Bx(
          pad: [
            0,
            16,
            0,
            16
          ],
          child: Cl(
            [
              Bx(
                pad: [
                  13,
                  14,
                  13,
                  14
                ],
                bg: 0xFFE8F5EE,
                r: [
                  14
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: Rw(
                  [
                    Bx(
                      w: 20,
                      h: 20,
                      r: [
                        999
                      ],
                      bd: [
                        2,
                        0xFF0E7C46
                      ],
                      child: Rw(
                        [
                          Bx(
                            w: 10,
                            h: 10,
                            bg: 0xFF0E7C46,
                            r: [
                              999
                        ])],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                    )),
                    T(
                      'I changed my plans',
                      14,
                      600,
                      0xFF1F2937
                  )],
                  gap: 12,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  13,
                  14,
                  13,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  14
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    Bx(
                      w: 20,
                      h: 20,
                      r: [
                        999
                      ],
                      bd: [
                        2,
                        0xFF9CA3AF
                      ],
                      child: Rw(
                        [
                        ],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                    )),
                    T(
                      'I found another worker',
                      14,
                      500,
                      0xFF1F2937
                  )],
                  gap: 12,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  13,
                  14,
                  13,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  14
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    Bx(
                      w: 20,
                      h: 20,
                      r: [
                        999
                      ],
                      bd: [
                        2,
                        0xFF9CA3AF
                      ],
                      child: Rw(
                        [
                        ],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                    )),
                    T(
                      'The worker asked me to cancel',
                      14,
                      500,
                      0xFF1F2937
                  )],
                  gap: 12,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  13,
                  14,
                  13,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  14
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    Bx(
                      w: 20,
                      h: 20,
                      r: [
                        999
                      ],
                      bd: [
                        2,
                        0xFF9CA3AF
                      ],
                      child: Rw(
                        [
                        ],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                    )),
                    T(
                      'Other',
                      14,
                      500,
                      0xFF1F2937
                  )],
                  gap: 12,
                  ax: 'center'
            ))],
            gap: 8
        )),
        Bx(
          h: 48,
          pad: [
            0,
            14,
            0,
            14
          ],
          mar: [
            12,
            16,
            0,
            16
          ],
          r: [
            14
          ],
          bd: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              T(
                'Add details (optional)',
                14,
                400,
                0xFF6B7280
            )],
            gap: 0,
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
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              Bx(
                h: 52,
                bg: 0xFFD93025,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'Confirm cancellation',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                h: 48,
                mar: [
                  10,
                  0,
                  0,
                  0
                ],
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
                      'Keep booking',
                      15,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
    ))]))]);
  }
}
