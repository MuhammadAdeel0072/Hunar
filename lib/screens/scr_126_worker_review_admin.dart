// GENERATED from the approved prototype: SCR-126 Worker Review (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr126WorkerReviewAdmin extends StatelessWidget {
  const Scr126WorkerReviewAdmin({super.key});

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
                        text: 'Review application'
                )])],
                14,
                400,
                0xFFFFFFFF
              ),
              T(
                'Operations • Session 22:05',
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
                          'Electrician • 8 years • Lahore',
                          12,
                          400,
                          0xFF6B7280
                )]))],
                gap: 10,
                ax: 'center'
              ),
              Bx(
                h: 110,
                bg: 0xFFDDEFE5,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'Base point and 10 km radius',
                      14,
                      400,
                      0xFF0A5C35
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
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
                child: Cl(
                  [
                    T(
                      'Skills: Wiring, Fan repair, Breaker repair',
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Base fee: Rs. 500',
                      12,
                      400,
                      0xFF6B7280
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
                          text: 'Fee: '
                        ),
                        TextSpan(
                          style: ts(
                            null,
                            700,
                            0xFF0A5C35
                          ),
                          children: [
                            TextSpan(
                              text: 'Verified'
                        )]),
                        TextSpan(
                          text: ' • ID: not submitted'
                      )],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Portfolio: 6 photos, 1 video',
                      12,
                      400,
                      0xFF6B7280
              )])),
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
                      'Internal note',
                      14,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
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
              Rw(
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
                          'Approve',
                          15,
                          600,
                          0xFFFFFFFF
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
                          'Reject',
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
              ),
              T(
                'Approve and reject need a TOTP code.',
                12,
                400,
                0xFF6B7280,
                ta: 'center'
            )],
            gap: 12
    ))]);
  }
}
