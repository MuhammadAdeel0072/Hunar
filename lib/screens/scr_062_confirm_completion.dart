// GENERATED from the approved prototype: SCR-062 Confirm Completion
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr062ConfirmCompletion extends StatelessWidget {
  const Scr062ConfirmCompletion({super.key});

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
                          'Confirm completion',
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
            22,
            24,
            0,
            24
          ],
          child: Cl(
            [
              Ctr(
                Bx(
                  w: 84,
                  h: 84,
                  bg: 0xFFE8F5EE,
                  r: [
                    999
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="44" height="44" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"/></svg>''',
                          w: 44,
                          h: 44
                    ))],
                    gap: 0,
                    ax: 'center',
                    mx: 'center'
              ))),
              Bx(
                mar: [
                  12,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Is the job done?',
                  20,
                  700,
                  0xFF1F2937,
                  ta: 'center'
              )),
              Bx(
                mar: [
                  4,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Ali Raza marked this job complete at 6:10 pm',
                  13.5,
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
            12,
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
              Bx(
                w: 48,
                h: 48,
                bg: 0xFFE8F5EE,
                r: [
                  999
                ],
                child: Rw(
                  [
                    T(
                      'A',
                      17,
                      700,
                      0xFF0A5C35
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Rw(
                      [
                        T(
                          'Ali Raza',
                          15,
                          700,
                          0xFF1F2937
                        ),
                        Nf(
                          Sv(
                            r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="#0E7C46" stroke="#0E7C46" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 2l2.4 2.1 3.2-.2.9 3.1 2.7 1.8-1 3 1 3-2.7 1.8-.9 3.1-3.2-.2L12 22l-2.4-2.1-3.2.2-.9-3.1L2.8 15l1-3-1-3 2.7-1.8.9-3.1 3.2.2z"/><path d="M8.5 12l2.5 2.5 4.5-5" stroke="#fff"/></svg>''',
                            w: 16,
                            h: 16
                      ))],
                      gap: 5,
                      ax: 'center'
                    ),
                    Bx(
                      mar: [
                        2,
                        0,
                        0,
                        0
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="12" height="12" viewBox="0 0 24 24" fill="#F5A623" stroke="#F5A623" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l2.8 5.8 6.2.9-4.5 4.4 1 6.2L12 17.3 6.5 20.3l1-6.2L3 9.7l6.2-.9z"/></svg>''',
                              w: 12,
                              h: 12
                          )),
                          T(
                            '4.8 (126) • Electrician',
                            12,
                            400,
                            0xFF6B7280
                        )],
                        gap: 4,
                        ax: 'center'
            ))]))],
            gap: 12,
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
            12,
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
                  T(
                    'Mark as paid',
                    14,
                    700,
                    0xFF1F2937
                  ),
                  Bx(
                    w: 46,
                    h: 27,
                    bg: 0xFF0E7C46,
                    r: [
                      14
                    ],
                    child: St(
                      [
                        Ps(
                          Bx(
                            w: 21,
                            h: 21,
                            bg: 0xFFFFFFFF,
                            r: [
                              999
                          ]),
                          t: 3,
                          r: 3,
                          w: 21,
                          h: 21
                )]))],
                gap: 10,
                ax: 'center',
                mx: 'between'
              ),
              Bx(
                mar: [
                  2,
                  0,
                  0,
                  0
                ],
                child: Rt(
                  [
                    TextSpan(
                      text: 'You pay the worker directly. Agreed price: '
                    ),
                    TextSpan(
                      style: ts(
                        null,
                        700,
                        0xFF111827
                      ),
                      children: [
                        TextSpan(
                          text: 'Rs. 450'
                  )])],
                  12,
                  400,
                  0xFF6B7280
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
                      pad: [
                        9,
                        14,
                        9,
                        14
                      ],
                      bg: 0xFF0E7C46,
                      r: [
                        18
                      ],
                      child: T(
                        'Cash',
                        13,
                        600,
                        0xFFFFFFFF
                    )),
                    Bx(
                      pad: [
                        9,
                        14,
                        9,
                        14
                      ],
                      bg: 0xFFFFFFFF,
                      r: [
                        18
                      ],
                      bd: [
                        1,
                        0xFFD1D5DB
                      ],
                      child: T(
                        'EasyPaisa',
                        13,
                        600,
                        0xFF374151
                    )),
                    Bx(
                      pad: [
                        9,
                        14,
                        9,
                        14
                      ],
                      bg: 0xFFFFFFFF,
                      r: [
                        18
                      ],
                      bd: [
                        1,
                        0xFFD1D5DB
                      ],
                      child: T(
                        'JazzCash',
                        13,
                        600,
                        0xFF374151
                  ))],
                  gap: 8,
                  ax: 'center'
        ))])),
        Bx(
          mar: [
            10,
            16,
            0,
            16
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/></svg>''',
                  w: 16,
                  h: 16
              )),
              T(
                'If you do nothing, the job is confirmed after 24 hours.',
                12,
                400,
                0xFF6B7280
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
          bdT: [
            1,
            0xFFE5E7EB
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
                      'Confirm completion',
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
                child: T(
                  'Report a problem',
                  13.5,
                  600,
                  0xFFB3261E,
                  ta: 'center'
    ))]))]);
  }
}
