// GENERATED from the approved prototype: SCR-137 Payment Review (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr137PaymentReviewAdmin extends StatelessWidget {
  const Scr137PaymentReviewAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0A5C35,
      children: [
        Bx(
          pad: [
            18,
            16,
            14,
            16
          ],
          bg: 0xFF0A5C35,
          child: Cl(
            [
              Rw(
                [
                  Cl(
                    [
                      T(
                        'Payments',
                        20,
                        700,
                        0xFFFFFFFF
                      ),
                      Bx(
                        mar: [
                          2,
                          0,
                          0,
                          0
                        ],
                        child: T(
                          'Fee review queue',
                          12,
                          400,
                          0xFFCFE8D9
                  ))]),
                  Bx(
                    pad: [
                      6,
                      10,
                      6,
                      10
                    ],
                    bg: 0x24FFFFFF,
                    r: [
                      14
                    ],
                    child: Rw(
                      [
                        Nf(
                          Sv(
                            r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"></circle><path d="M12 7v5l3 2"></path></svg>''',
                            w: 14,
                            h: 14
                        )),
                        T(
                          '24:10',
                          12,
                          400,
                          0xFFFFFFFF
                      )],
                      gap: 6,
                      ax: 'center'
                ))],
                gap: 10,
                ax: 'center',
                mx: 'between'
              ),
              Bx(
                mar: [
                  10,
                  0,
                  0,
                  0
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#CFE8D9" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"></path><path d="M8.5 12l2.5 2.5 4.5-5"></path></svg>''',
                        w: 16,
                        h: 16
                    )),
                    T(
                      'Role: Payments Reviewer • Secure screen',
                      12,
                      400,
                      0xFFCFE8D9
                  )],
                  gap: 6,
                  ax: 'center'
        ))])),
        Bx(
          pad: [
            4,
            4,
            4,
            4
          ],
          mar: [
            12,
            16,
            0,
            16
          ],
          bg: 0xFFEEF1EF,
          r: [
            12
          ],
          child: Rw(
            [
              Fx(
                100,
                Bx(
                  pad: [
                    9,
                    0,
                    9,
                    0
                  ],
                  bg: 0xFFFFFFFF,
                  r: [
                    10
                  ],
                  child: T(
                    'Pending 4',
                    13,
                    600,
                    0xFF0A5C35,
                    ta: 'center'
              ))),
              Fx(
                100,
                Bx(
                  pad: [
                    9,
                    0,
                    9,
                    0
                  ],
                  r: [
                    10
                  ],
                  child: T(
                    'Verified 38',
                    13,
                    600,
                    0xFF6B7280,
                    ta: 'center'
              ))),
              Fx(
                100,
                Bx(
                  pad: [
                    9,
                    0,
                    9,
                    0
                  ],
                  r: [
                    10
                  ],
                  child: T(
                    'Rejected 6',
                    13,
                    600,
                    0xFF6B7280,
                    ta: 'center'
            )))],
            gap: 4,
            ax: 'stretch'
        )),
        Bx(
          mar: [
            10,
            16,
            0,
            16
          ],
          child: Rw(
            [
              Fx(
                100,
                Bx(
                  h: 44,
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
                      Nf(
                        Sv(
                          r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="11" cy="11" r="7"></circle><path d="M20 20l-4-4"></path></svg>''',
                          w: 18,
                          h: 18
                      )),
                      T(
                        'Search name or reference',
                        14,
                        400,
                        0xFF6B7280
                    )],
                    gap: 8,
                    ax: 'center'
              ))),
              Bx(
                w: 44,
                h: 44,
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
                      Sv(
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#374151" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 6h16M7 12h10M10 18h4"></path></svg>''',
                        w: 20,
                        h: 20
                  ))],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 10,
            ax: 'center'
        )),
        Fx(
          100,
          Cl(
            [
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
                        Bx(
                          w: 44,
                          h: 44,
                          bg: 0xFFE8F5EE,
                          r: [
                            999
                          ],
                          child: Rw(
                            [
                              T(
                                'AR',
                                14,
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
                                        text: 'Ali Raza'
                                )])],
                                14,
                                400,
                                0xFF1F2937
                              ),
                              T(
                                'Electrician • Lahore • 10 min ago',
                                12,
                                400,
                                0xFF6B7280
                        )])),
                        Cl(
                          [
                            T(
                              'Rs. 500',
                              18,
                              700,
                              0xFF0A5C35,
                              ta: 'right'
                            ),
                            Bx(
                              pad: [
                                3,
                                8,
                                3,
                                8
                              ],
                              bg: 0xFFE8F5EE,
                              r: [
                                10
                              ],
                              child: T(
                                'EasyPaisa',
                                11,
                                700,
                                0xFF0A5C35,
                                ta: 'right'
                      ))])],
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
                        12,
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
                          Fx(
                            100,
                            Cl(
                              [
                                T(
                                  'Transaction reference',
                                  12,
                                  400,
                                  0xFF6B7280
                                ),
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
                                          text: '12345678901'
                                  )])],
                                  14,
                                  400,
                                  0xFF1F2937
                          )])),
                          Nf(
                            Sv(
                              r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="9" width="11" height="11" rx="2"></rect><path d="M5 15V6a2 2 0 0 1 2-2h9"></path></svg>''',
                              w: 20,
                              h: 20
                        ))],
                        gap: 10,
                        ax: 'center'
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
                            w: 64,
                            h: 84,
                            grad: [
                              135,
                              0xFFDDE5E0,
                              0xFFC9D6CE
                            ],
                            r: [
                              10
                            ],
                            child: Cl(
                              [
                                Sv(
                                  r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#5F6368" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="5" y="11" width="14" height="10" rx="2"></rect><path d="M8 11V8a4 4 0 0 1 8 0v3"></path></svg>''',
                                  w: 18,
                                  h: 18
                                ),
                                T(
                                  'Receipt',
                                  10,
                                  400,
                                  0xFF5F6368
                              )],
                              gap: 4,
                              ax: 'center',
                              mx: 'center'
                          )),
                          Fx(
                            100,
                            Cl(
                              [
                                T(
                                  'Check against the merchant statement',
                                  12,
                                  400,
                                  0xFF6B7280
                                ),
                                Rw(
                                  [
                                    Bx(
                                      w: 20,
                                      h: 20,
                                      bg: 0xFF0E7C46,
                                      r: [
                                        6
                                      ],
                                      bd: [
                                        1.5,
                                        0xFF0E7C46
                                      ],
                                      child: Rw(
                                        [
                                          Nf(
                                            Sv(
                                              r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"></path></svg>''',
                                              w: 14,
                                              h: 14
                                        ))],
                                        gap: 0,
                                        ax: 'center',
                                        mx: 'center'
                                    )),
                                    T(
                                      'Amount matches',
                                      13,
                                      400,
                                      0xFF1F2937
                                  )],
                                  gap: 8,
                                  ax: 'center'
                                ),
                                Rw(
                                  [
                                    Bx(
                                      w: 20,
                                      h: 20,
                                      bg: 0xFF0E7C46,
                                      r: [
                                        6
                                      ],
                                      bd: [
                                        1.5,
                                        0xFF0E7C46
                                      ],
                                      child: Rw(
                                        [
                                          Nf(
                                            Sv(
                                              r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"></path></svg>''',
                                              w: 14,
                                              h: 14
                                        ))],
                                        gap: 0,
                                        ax: 'center',
                                        mx: 'center'
                                    )),
                                    T(
                                      'Reference found',
                                      13,
                                      400,
                                      0xFF1F2937
                                  )],
                                  gap: 8,
                                  ax: 'center'
                                ),
                                Rw(
                                  [
                                    Bx(
                                      w: 20,
                                      h: 20,
                                      bg: 0xFFFFFFFF,
                                      r: [
                                        6
                                      ],
                                      bd: [
                                        1.5,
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
                                      'Date matches',
                                      13,
                                      400,
                                      0xFF1F2937
                                  )],
                                  gap: 8,
                                  ax: 'center'
                              )],
                              gap: 8
                        ))],
                        gap: 12,
                        ax: 'center'
                    )),
                    Bx(
                      mar: [
                        14,
                        0,
                        0,
                        0
                      ],
                      child: Rw(
                        [
                          Fx(
                            100,
                            Bx(
                              h: 46,
                              bg: 0xFF0E7C46,
                              r: [
                                12
                              ],
                              child: Rw(
                                [
                                  Nf(
                                    Sv(
                                      r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"></path></svg>''',
                                      w: 18,
                                      h: 18
                                  )),
                                  T(
                                    'Verify',
                                    14,
                                    600,
                                    0xFFFFFFFF
                                )],
                                gap: 6,
                                ax: 'center',
                                mx: 'center'
                          ))),
                          Fx(
                            100,
                            Bx(
                              h: 46,
                              r: [
                                12
                              ],
                              bd: [
                                1.5,
                                0xFFD93025
                              ],
                              child: Rw(
                                [
                                  Nf(
                                    Sv(
                                      r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B3261E" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"></path></svg>''',
                                      w: 18,
                                      h: 18
                                  )),
                                  T(
                                    'Reject',
                                    14,
                                    600,
                                    0xFFB3261E
                                )],
                                gap: 6,
                                ax: 'center',
                                mx: 'center'
                        )))],
                        gap: 10,
                        ax: 'center'
                    )),
                    Bx(
                      mar: [
                        8,
                        0,
                        0,
                        0
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"></path><path d="M8.5 12l2.5 2.5 4.5-5"></path></svg>''',
                              w: 14,
                              h: 14
                          )),
                          T(
                            'A TOTP code is needed to confirm',
                            11,
                            400,
                            0xFF6B7280
                        )],
                        gap: 6,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Bx(
                pad: [
                  12,
                  12,
                  12,
                  12
                ],
                mar: [
                  10,
                  16,
                  0,
                  16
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
                      w: 40,
                      h: 40,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            'UT',
                            14,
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
                                    text: 'Usman Tariq'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'JazzCash • 1 hr ago',
                            12,
                            400,
                            0xFF6B7280
                    )])),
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
                                  text: 'Rs. 500'
                          )])],
                          14,
                          400,
                          0xFF1F2937,
                          ta: 'right'
                        ),
                        Bx(
                          mar: [
                            2,
                            0,
                            0,
                            0
                          ],
                          child: Cl(
                            [
                              Bx(
                                pad: [
                                  3,
                                  8,
                                  3,
                                  8
                                ],
                                bg: 0xFFFFF3D6,
                                r: [
                                  10
                                ],
                                child: T(
                                  'Pending',
                                  11,
                                  700,
                                  0xFF8A5200,
                                  ta: 'right'
                  ))]))])],
                  gap: 12,
                  ax: 'center'
        ))])),
        const Spacer(
        ),
        Bx(
          h: 68,
          bg: 0xFFFFFFFF,
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="3" width="7" height="7" rx="1.5"></rect><rect x="14" y="3" width="7" height="7" rx="1.5"></rect><rect x="3" y="14" width="7" height="7" rx="1.5"></rect><rect x="14" y="14" width="7" height="7" rx="1.5"></rect></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Dashboard',
                      11,
                      500,
                      0xFF6B7280
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="9" cy="8" r="4"></circle><path d="M2 20c0-4 3-6 7-6M15 16l2.5 2.5L22 13"></path></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Approvals',
                      11,
                      500,
                      0xFF6B7280
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="6" width="18" height="13" rx="2"></rect><path d="M3 10h18M7 15h4"></path></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Payments',
                      11,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"></circle><circle cx="12" cy="12" r="3.5"></circle><path d="M5.6 5.6l3.9 3.9M14.5 14.5l3.9 3.9M18.4 5.6l-3.9 3.9M9.5 14.5l-3.9 3.9"></path></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Support',
                      11,
                      500,
                      0xFF6B7280
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"></path></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'More',
                      11,
                      500,
                      0xFF6B7280
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 0,
            ax: 'stretch'
    ))]);
  }
}
