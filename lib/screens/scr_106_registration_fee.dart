// GENERATED from the approved prototype: SCR-106 Registration Fee
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr106RegistrationFee extends StatelessWidget {
  const Scr106RegistrationFee({super.key});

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
                          'Registration fee',
                          18,
                          700,
                          0xFFFFFFFF
                        ),
                        T(
                          'Pay once to be reviewed and listed',
                          12,
                          400,
                          0xFFCFE8D9
                )]))],
                gap: 10,
                ax: 'center'
        )])),
        Bx(
          pad: [
            14,
            16,
            0,
            16
          ],
          child: Rw(
            [
              Fx(
                100,
                Cl(
                  [
                    Bx(
                      h: 5,
                      bg: 0xFF0E7C46,
                      r: [
                        3
                    ]),
                    Bx(
                      mar: [
                        4,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'Profile',
                        11,
                        400,
                        0xFF6B7280,
                        ta: 'center'
              ))])),
              Fx(
                100,
                Cl(
                  [
                    Bx(
                      h: 5,
                      bg: 0xFF0E7C46,
                      r: [
                        3
                    ]),
                    Bx(
                      mar: [
                        4,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'Fee',
                        11,
                        600,
                        0xFF0A5C35,
                        ta: 'center'
              ))])),
              Fx(
                100,
                Cl(
                  [
                    Bx(
                      h: 5,
                      bg: 0xFFE5E7EB,
                      r: [
                        3
                    ]),
                    Bx(
                      mar: [
                        4,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'Review',
                        11,
                        400,
                        0xFF6B7280,
                        ta: 'center'
            ))]))],
            gap: 6,
            ax: 'center'
        )),
        Bx(
          pad: [
            14,
            14,
            14,
            14
          ],
          mar: [
            14,
            16,
            0,
            16
          ],
          bg: 0xFFE8F5EE,
          r: [
            16
          ],
          child: Cl(
            [
              T(
                'One-time fee',
                12,
                400,
                0xFF6B7280,
                ta: 'center'
              ),
              T(
                'Rs. 500',
                36,
                700,
                0xFF0A5C35,
                ta: 'center'
        )])),
        Bx(
          mar: [
            16,
            16,
            0,
            16
          ],
          child: T(
            'Send the amount to one official number',
            13.5,
            700,
            0xFF1F2937
        )),
        Bx(
          pad: [
            12,
            14,
            12,
            14
          ],
          mar: [
            10,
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
          child: Cl(
            [
              Rw(
                [
                  Bx(
                    w: 44,
                    h: 44,
                    bg: 0xFFE8F5EE,
                    r: [
                      12
                    ],
                    child: Rw(
                      [
                        Nf(
                          Sv(
                            r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="6" width="18" height="13" rx="2"/><path d="M3 10h18M7 15h4"/></svg>''',
                            w: 22,
                            h: 22
                      ))],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                  )),
                  Fx(
                    100,
                    Cl(
                      [
                        Rt(
                          [
                            TextSpan(
                              style: ts(
                                15,
                                700,
                                null
                              ),
                              children: [
                                TextSpan(
                                  text: 'EasyPaisa'
                          )])],
                          14,
                          400,
                          0xFF1F2937
                        ),
                        T(
                          'Account title: Hunar Near Me',
                          12,
                          400,
                          0xFF6B7280
                )]))],
                gap: 12,
                ax: 'center'
              ),
              Bx(
                pad: [
                  10,
                  12,
                  10,
                  12
                ],
                mar: [
                  10,
                  0,
                  0,
                  0
                ],
                bg: 0xFFF4F7F5,
                r: [
                  10
                ],
                child: Rw(
                  [
                    T(
                      '0300-0000000',
                      16,
                      700,
                      0xFF1F2937,
                      ls: 0.5
                    ),
                    Rw(
                      [
                        Nf(
                          Sv(
                            r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="9" width="11" height="11" rx="2"/><path d="M5 15V6a2 2 0 0 1 2-2h9"/></svg>''',
                            w: 16,
                            h: 16
                        )),
                        T(
                          'Copy',
                          13,
                          600,
                          0xFF0E7C46
                      )],
                      gap: 4,
                      ax: 'center'
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
        ))])),
        Bx(
          pad: [
            12,
            14,
            12,
            14
          ],
          mar: [
            10,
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
          child: Cl(
            [
              Rw(
                [
                  Bx(
                    w: 44,
                    h: 44,
                    bg: 0xFFE8F5EE,
                    r: [
                      12
                    ],
                    child: Rw(
                      [
                        Nf(
                          Sv(
                            r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="6" width="18" height="13" rx="2"/><path d="M3 10h18M7 15h4"/></svg>''',
                            w: 22,
                            h: 22
                      ))],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                  )),
                  Fx(
                    100,
                    Cl(
                      [
                        Rt(
                          [
                            TextSpan(
                              style: ts(
                                15,
                                700,
                                null
                              ),
                              children: [
                                TextSpan(
                                  text: 'JazzCash'
                          )])],
                          14,
                          400,
                          0xFF1F2937
                        ),
                        T(
                          'Account title: Hunar Near Me',
                          12,
                          400,
                          0xFF6B7280
                )]))],
                gap: 12,
                ax: 'center'
              ),
              Bx(
                pad: [
                  10,
                  12,
                  10,
                  12
                ],
                mar: [
                  10,
                  0,
                  0,
                  0
                ],
                bg: 0xFFF4F7F5,
                r: [
                  10
                ],
                child: Rw(
                  [
                    T(
                      '0301-0000000',
                      16,
                      700,
                      0xFF1F2937,
                      ls: 0.5
                    ),
                    Rw(
                      [
                        Nf(
                          Sv(
                            r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="9" width="11" height="11" rx="2"/><path d="M5 15V6a2 2 0 0 1 2-2h9"/></svg>''',
                            w: 16,
                            h: 16
                        )),
                        T(
                          'Copy',
                          13,
                          600,
                          0xFF0E7C46
                      )],
                      gap: 4,
                      ax: 'center'
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
        ))])),
        Bx(
          pad: [
            10,
            12,
            10,
            12
          ],
          mar: [
            12,
            16,
            0,
            16
          ],
          bg: 0xFFFFF3D6,
          r: [
            12
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B26A00" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/></svg>''',
                  w: 18,
                  h: 18
              )),
              T(
                'Pay only to these official numbers. Never share your OTP or PIN with anyone.',
                12,
                400,
                0xFF7A5200,
                h: 1.4
            )],
            gap: 8,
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
                      'I have paid',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'center'
    ))]))]);
  }
}
