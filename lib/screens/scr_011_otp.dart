// GENERATED from the approved prototype: SCR-011 OTP
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr011Otp extends StatelessWidget {
  const Scr011Otp({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFFFFFFF,
      children: [
        Bx(
          pad: [
            16,
            16,
            4,
            16
          ],
          child: Rw(
            [
              Bx(
                w: 44,
                child: Cl(
                  [
                    Sv(
                      r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"></path></svg>''',
                      w: 24,
                      h: 24
              )])),
              Cl(
                [
                  Sv(
                    r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14.7 6.3a4 4 0 0 0-5 5L3 18l3 3 6.7-6.7a4 4 0 0 0 5-5l-2.5 2.5-2.2-.7-.7-2.2z"></path></svg>''',
                    w: 26,
                    h: 26
                  ),
                  T(
                    'Hunar Near Me',
                    13,
                    700,
                    0xFF0A5C35,
                    ta: 'center'
              )]),
              Bx(
                w: 70,
                child: Rw(
                  [
                    T(
                      'English',
                      13,
                      600,
                      0xFF0A5C35
                    ),
                    Nf(
                      Sv(
                        r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9l6 6 6-6"></path></svg>''',
                        w: 16,
                        h: 16
                  ))],
                  gap: 2,
                  ax: 'center',
                  mx: 'end'
            ))],
            gap: 10,
            ax: 'center',
            mx: 'between'
        )),
        Ctr(
          Bx(
            w: 104,
            h: 104,
            mar: [
              18,
              0,
              0,
              0
            ],
            bg: 0xFFE8F5EE,
            r: [
              999
            ],
            child: St(
              [
                Rw(
                  [
                    Bx(
                      w: 76,
                      h: 76,
                      bg: 0xFFCFE8D9,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="38" height="38" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="6" y="2" width="12" height="20" rx="3"></rect><path d="M10 18h4"></path></svg>''',
                              w: 38,
                              h: 38
                        ))],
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
                    w: 34,
                    h: 34,
                    bg: 0xFF0E7C46,
                    r: [
                      999
                    ],
                    bd: [
                      3,
                      0xFFFFFFFF
                    ],
                    child: Rw(
                      [
                        Nf(
                          Sv(
                            r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"></path><path d="M8.5 12l2.5 2.5 4.5-5"></path></svg>''',
                            w: 18,
                            h: 18
                      ))],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                  )),
                  r: 6,
                  b: 6,
                  w: 34,
                  h: 34
        )]))),
        Bx(
          pad: [
            14,
            24,
            0,
            24
          ],
          child: Cl(
            [
              T(
                'Verify your number',
                24,
                700,
                0xFF0A5C35,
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
                  'We sent a 6-digit code by SMS to',
                  14,
                  400,
                  0xFF6B7280,
                  ta: 'center'
              )),
              Bx(
                mar: [
                  4,
                  0,
                  0,
                  0
                ],
                child: Rt(
                  [
                    TextSpan(
                      text: '+92 300 *** 4567 '
                    ),
                    TextSpan(
                      style: ts(
                        13,
                        600,
                        0xFF0E7C46
                      ),
                      children: [
                        TextSpan(
                          text: 'Change'
                  )])],
                  16,
                  700,
                  0xFF1F2937,
                  ta: 'center'
        ))])),
        Bx(
          pad: [
            22,
            24,
            0,
            24
          ],
          child: Rw(
            [
              Bx(
                w: 48,
                h: 58,
                bg: 0xFFF9FAFB,
                r: [
                  14
                ],
                bd: [
                  1.5,
                  0xFFD1D5DB
                ],
                child: Rw(
                  [
                    T(
                      '4',
                      24,
                      700,
                      0xFF1F2937
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                w: 48,
                h: 58,
                bg: 0xFFF9FAFB,
                r: [
                  14
                ],
                bd: [
                  1.5,
                  0xFFD1D5DB
                ],
                child: Rw(
                  [
                    T(
                      '8',
                      24,
                      700,
                      0xFF1F2937
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                w: 48,
                h: 58,
                bg: 0xFFF9FAFB,
                r: [
                  14
                ],
                bd: [
                  1.5,
                  0xFFD1D5DB
                ],
                child: Rw(
                  [
                    T(
                      '2',
                      24,
                      700,
                      0xFF1F2937
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                w: 48,
                h: 58,
                bg: 0xFFFFFFFF,
                r: [
                  14
                ],
                bd: [
                  2,
                  0xFF0E7C46
                ],
                child: Rw(
                  [
                  ],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                w: 48,
                h: 58,
                bg: 0xFFF9FAFB,
                r: [
                  14
                ],
                bd: [
                  1.5,
                  0xFFD1D5DB
                ],
                child: Rw(
                  [
                  ],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                w: 48,
                h: 58,
                bg: 0xFFF9FAFB,
                r: [
                  14
                ],
                bd: [
                  1.5,
                  0xFFD1D5DB
                ],
                child: Rw(
                  [
                  ],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 0,
            ax: 'stretch',
            mx: 'between'
        )),
        Bx(
          mar: [
            16,
            0,
            0,
            0
          ],
          child: Cl(
            [
              Rw(
                [
                  Nf(
                    Sv(
                      r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"></circle><path d="M12 7v5l3 2"></path></svg>''',
                      w: 16,
                      h: 16
                  )),
                  T(
                    'Code expires in',
                    13,
                    400,
                    0xFF374151,
                    ta: 'center'
                  ),
                  T(
                    '04:32',
                    13,
                    700,
                    0xFF374151,
                    ta: 'center'
                )],
                gap: 6,
                ax: 'center',
                mx: 'center'
              ),
              Bx(
                mar: [
                  8,
                  0,
                  0,
                  0
                ],
                child: Rt(
                  [
                    TextSpan(
                      text: 'Did not get the code? '
                    ),
                    TextSpan(
                      style: ts(
                        null,
                        600,
                        0xFF9CA3AF
                      ),
                      children: [
                        TextSpan(
                          text: 'Resend in 00:41'
                  )])],
                  13,
                  400,
                  0xFF6B7280,
                  ta: 'center'
              )),
              Bx(
                mar: [
                  6,
                  0,
                  0,
                  0
                ],
                child: T(
                  '4 attempts left this hour',
                  12,
                  400,
                  0xFF6B7280,
                  ta: 'center'
        ))])),
        Bx(
          pad: [
            16,
            20,
            0,
            20
          ],
          child: Cl(
            [
              Bx(
                h: 54,
                bg: 0xFF9CA3AF,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'Verify',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
        ))])),
        const Spacer(
        ),
        Bx(
          pad: [
            6,
            8,
            14,
            8
          ],
          bg: 0xFFF3F4F6,
          child: Gd(
            3,
            [
              Bx(
                bg: 0xFFFFFFFF,
                r: [
                  10
                ],
                child: Cl(
                  [
                    Bx(
                      h: 52,
                      child: Cl(
                        [
                          T(
                            '1',
                            22,
                            500,
                            0xFF111827,
                            h: 1
                          ),
                          Bx(
                            mar: [
                              2,
                              0,
                              0,
                              0
                        ])],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Bx(
                bg: 0xFFFFFFFF,
                r: [
                  10
                ],
                child: Cl(
                  [
                    Bx(
                      h: 52,
                      child: Cl(
                        [
                          T(
                            '2',
                            22,
                            500,
                            0xFF111827,
                            h: 1
                          ),
                          Bx(
                            mar: [
                              2,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'ABC',
                              9,
                              500,
                              0xFF6B7280,
                              h: 1,
                              ls: 2
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Bx(
                bg: 0xFFFFFFFF,
                r: [
                  10
                ],
                child: Cl(
                  [
                    Bx(
                      h: 52,
                      child: Cl(
                        [
                          T(
                            '3',
                            22,
                            500,
                            0xFF111827,
                            h: 1
                          ),
                          Bx(
                            mar: [
                              2,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'DEF',
                              9,
                              500,
                              0xFF6B7280,
                              h: 1,
                              ls: 2
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Bx(
                bg: 0xFFFFFFFF,
                r: [
                  10
                ],
                child: Cl(
                  [
                    Bx(
                      h: 52,
                      child: Cl(
                        [
                          T(
                            '4',
                            22,
                            500,
                            0xFF111827,
                            h: 1
                          ),
                          Bx(
                            mar: [
                              2,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'GHI',
                              9,
                              500,
                              0xFF6B7280,
                              h: 1,
                              ls: 2
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Bx(
                bg: 0xFFFFFFFF,
                r: [
                  10
                ],
                child: Cl(
                  [
                    Bx(
                      h: 52,
                      child: Cl(
                        [
                          T(
                            '5',
                            22,
                            500,
                            0xFF111827,
                            h: 1
                          ),
                          Bx(
                            mar: [
                              2,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'JKL',
                              9,
                              500,
                              0xFF6B7280,
                              h: 1,
                              ls: 2
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Bx(
                bg: 0xFFFFFFFF,
                r: [
                  10
                ],
                child: Cl(
                  [
                    Bx(
                      h: 52,
                      child: Cl(
                        [
                          T(
                            '6',
                            22,
                            500,
                            0xFF111827,
                            h: 1
                          ),
                          Bx(
                            mar: [
                              2,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'MNO',
                              9,
                              500,
                              0xFF6B7280,
                              h: 1,
                              ls: 2
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Bx(
                bg: 0xFFFFFFFF,
                r: [
                  10
                ],
                child: Cl(
                  [
                    Bx(
                      h: 52,
                      child: Cl(
                        [
                          T(
                            '7',
                            22,
                            500,
                            0xFF111827,
                            h: 1
                          ),
                          Bx(
                            mar: [
                              2,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'PQRS',
                              9,
                              500,
                              0xFF6B7280,
                              h: 1,
                              ls: 2
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Bx(
                bg: 0xFFFFFFFF,
                r: [
                  10
                ],
                child: Cl(
                  [
                    Bx(
                      h: 52,
                      child: Cl(
                        [
                          T(
                            '8',
                            22,
                            500,
                            0xFF111827,
                            h: 1
                          ),
                          Bx(
                            mar: [
                              2,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'TUV',
                              9,
                              500,
                              0xFF6B7280,
                              h: 1,
                              ls: 2
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Bx(
                bg: 0xFFFFFFFF,
                r: [
                  10
                ],
                child: Cl(
                  [
                    Bx(
                      h: 52,
                      child: Cl(
                        [
                          T(
                            '9',
                            22,
                            500,
                            0xFF111827,
                            h: 1
                          ),
                          Bx(
                            mar: [
                              2,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'WXYZ',
                              9,
                              500,
                              0xFF6B7280,
                              h: 1,
                              ls: 2
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              const SizedBox.shrink(
              ),
              Bx(
                bg: 0xFFFFFFFF,
                r: [
                  10
                ],
                child: Cl(
                  [
                    Bx(
                      h: 52,
                      child: Cl(
                        [
                          T(
                            '0',
                            22,
                            500,
                            0xFF111827,
                            h: 1
                          ),
                          Bx(
                            mar: [
                              2,
                              0,
                              0,
                              0
                        ])],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Rw(
                [
                  Nf(
                    Sv(
                      r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#374151" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 5H9l-6 7 6 7h12z"></path><path d="M13 9.5l5 5M18 9.5l-5 5"></path></svg>''',
                      w: 26,
                      h: 26
                ))],
                gap: 0,
                ax: 'center',
                mx: 'center'
            )],
            gap: 4,
            rgap: 4
    ))]);
  }
}
