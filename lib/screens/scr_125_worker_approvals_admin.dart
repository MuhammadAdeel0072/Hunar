// GENERATED from the approved prototype: SCR-125 Worker Approvals (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr125WorkerApprovalsAdmin extends StatelessWidget {
  const Scr125WorkerApprovalsAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0A5C35,
      children: [
        Bx(
          pad: [
            16,
            16,
            14,
            16
          ],
          bg: 0xFF0A5C35,
          child: Cl(
            [
              T(
                'Worker approvals',
                21,
                700,
                0xFFFFFFFF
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
                    Bx(
                      pad: [
                        5,
                        10,
                        5,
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
                              r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M8.5 12l2.5 2.5 4.5-5"/></svg>''',
                              w: 14,
                              h: 14
                          )),
                          T(
                            'Operations',
                            12,
                            400,
                            0xFFFFFFFF
                        )],
                        gap: 6,
                        ax: 'center'
                    )),
                    Bx(
                      pad: [
                        5,
                        10,
                        5,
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
                              r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>''',
                              w: 14,
                              h: 14
                          )),
                          T(
                            '28:40',
                            12,
                            400,
                            0xFFFFFFFF
                        )],
                        gap: 6,
                        ax: 'center'
                  ))],
                  gap: 8,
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
                    'Under review 9',
                    12.5,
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
                    'Fee pending',
                    12.5,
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
                    'Approved',
                    12.5,
                    600,
                    0xFF6B7280,
                    ta: 'center'
            )))],
            gap: 4,
            ax: 'stretch'
        )),
        Bx(
          mar: [
            12,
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
                    12,
                    0,
                    12
                  ],
                  r: [
                    12
                  ],
                  bd: [
                    1,
                    0xFFD1D5DB
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/></svg>''',
                          w: 18,
                          h: 18
                      )),
                      T(
                        'Search name, trade or city',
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
                  0xFFD1D5DB
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#374151" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 6h16M7 12h10M10 18h4"/></svg>''',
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
        Bx(
          mar: [
            8,
            0,
            0,
            0
          ],
          child: Cl(
            [
              Bx(
                pad: [
                  12,
                  16,
                  12,
                  16
                ],
                bg: 0xFFF4FAF6,
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Nf(
                      Bx(
                        w: 22,
                        h: 22,
                        bg: 0xFF0E7C46,
                        r: [
                          6
                        ],
                        child: Rw(
                          [
                            Nf(
                              Sv(
                                r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"/></svg>''',
                                w: 14,
                                h: 14
                          ))],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                    ))),
                    Nf(
                      Cl(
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
                                  'A',
                                  14,
                                  700,
                                  0xFF0A5C35
                              )],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                    ))])),
                    Fx(
                      100,
                      Cl(
                        [
                          Rt(
                            [
                              TextSpan(
                                style: ts(
                                  14.5,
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
                            'Electrician • Lahore',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    Bx(
                      pad: [
                        3,
                        9,
                        3,
                        9
                      ],
                      bg: 0xFFE8F5EE,
                      r: [
                        10
                      ],
                      child: T(
                        'Ready',
                        11,
                        700,
                        0xFF0A5C35
                  ))],
                  gap: 12,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  12,
                  16,
                  12,
                  16
                ],
                bg: 0xFFF4FAF6,
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Nf(
                      Bx(
                        w: 22,
                        h: 22,
                        bg: 0xFF0E7C46,
                        r: [
                          6
                        ],
                        child: Rw(
                          [
                            Nf(
                              Sv(
                                r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"/></svg>''',
                                w: 14,
                                h: 14
                          ))],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                    ))),
                    Nf(
                      Cl(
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
                                  'S',
                                  14,
                                  700,
                                  0xFF0A5C35
                              )],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                    ))])),
                    Fx(
                      100,
                      Cl(
                        [
                          Rt(
                            [
                              TextSpan(
                                style: ts(
                                  14.5,
                                  700,
                                  null
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Saima Noor'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Tutor • Islamabad',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    Bx(
                      pad: [
                        3,
                        9,
                        3,
                        9
                      ],
                      bg: 0xFFE8F5EE,
                      r: [
                        10
                      ],
                      child: T(
                        'Ready',
                        11,
                        700,
                        0xFF0A5C35
                  ))],
                  gap: 12,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  12,
                  16,
                  12,
                  16
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Nf(
                      Bx(
                        w: 22,
                        h: 22,
                        r: [
                          6
                        ],
                        bd: [
                          2,
                          0xFFD1D5DB
                        ],
                        child: Rw(
                          [
                          ],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                    ))),
                    Nf(
                      Cl(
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
                                  'U',
                                  14,
                                  700,
                                  0xFF0A5C35
                              )],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                    ))])),
                    Fx(
                      100,
                      Cl(
                        [
                          Rt(
                            [
                              TextSpan(
                                style: ts(
                                  14.5,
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
                            'Plumber • Lahore',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    Bx(
                      pad: [
                        3,
                        9,
                        3,
                        9
                      ],
                      bg: 0xFFFFF3D6,
                      r: [
                        10
                      ],
                      child: T(
                        'Fee pending',
                        11,
                        700,
                        0xFF8A5200
                  ))],
                  gap: 12,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  12,
                  16,
                  12,
                  16
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Nf(
                      Bx(
                        w: 22,
                        h: 22,
                        r: [
                          6
                        ],
                        bd: [
                          2,
                          0xFFD1D5DB
                        ],
                        child: Rw(
                          [
                          ],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                    ))),
                    Nf(
                      Cl(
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
                                  'K',
                                  14,
                                  700,
                                  0xFF0A5C35
                              )],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                    ))])),
                    Fx(
                      100,
                      Cl(
                        [
                          Rt(
                            [
                              TextSpan(
                                style: ts(
                                  14.5,
                                  700,
                                  null
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Kamran Shah'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'AC Repair • Karachi',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    Bx(
                      pad: [
                        3,
                        9,
                        3,
                        9
                      ],
                      bg: 0xFFE8F5EE,
                      r: [
                        10
                      ],
                      child: T(
                        'Ready',
                        11,
                        700,
                        0xFF0A5C35
                  ))],
                  gap: 12,
                  ax: 'center'
        ))])),
        const Spacer(
        ),
        Bx(
          pad: [
            12,
            14,
            12,
            14
          ],
          mar: [
            0,
            16,
            12,
            16
          ],
          bg: 0xFF0A5C35,
          r: [
            16
          ],
          child: Rw(
            [
              Fx(
                100,
                T(
                  '2 selected',
                  14,
                  700,
                  0xFFFFFFFF
              )),
              Bx(
                pad: [
                  9,
                  16,
                  9,
                  16
                ],
                bg: 0xFFFFFFFF,
                r: [
                  12
                ],
                child: T(
                  'Approve',
                  14,
                  700,
                  0xFF0A5C35
            ))],
            gap: 10,
            ax: 'center'
        )),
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
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 11l9-8 9 8M5 10v10h14V10"/></svg>''',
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
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.5-7 8-7s8 3 8 7"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Approvals',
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
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Payments',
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
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/></svg>''',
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
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 5l7 7-7 7"/></svg>''',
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
