// GENERATED from the approved prototype: SCR-123 Admin Dashboard
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr123AdminDashboard extends StatelessWidget {
  const Scr123AdminDashboard({super.key});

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
            16,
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
                        'Admin mode',
                        12,
                        400,
                        0xFFCFE8D9
                      ),
                      Bx(
                        mar: [
                          2,
                          0,
                          0,
                          0
                        ],
                        child: T(
                          'Dashboard',
                          21,
                          700,
                          0xFFFFFFFF
                  ))]),
                  Rw(
                    [
                      Bx(
                        w: 40,
                        h: 40,
                        bg: 0x24FFFFFF,
                        r: [
                          999
                        ],
                        child: St(
                          [
                            Rw(
                              [
                                Nf(
                                  Sv(
                                    r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 17V11a6 6 0 0 1 12 0v6l2 2H4zM10 21h4"></path></svg>''',
                                    w: 20,
                                    h: 20
                              ))],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                            ),
                            Ps(
                              Bx(
                                w: 9,
                                h: 9,
                                bg: 0xFFF5A623,
                                r: [
                                  999
                                ],
                                bd: [
                                  2,
                                  0xFF0A5C35
                              ]),
                              t: 7,
                              r: 8,
                              w: 9,
                              h: 9
                    )]))],
                    gap: 10,
                    ax: 'center'
                )],
                gap: 10,
                ax: 'center',
                mx: 'between'
              ),
              Bx(
                mar: [
                  12,
                  0,
                  0,
                  0
                ],
                child: Rw(
                  [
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
                              r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"></path><path d="M8.5 12l2.5 2.5 4.5-5"></path></svg>''',
                              w: 14,
                              h: 14
                          )),
                          T(
                            'SuperAdmin',
                            12,
                            400,
                            0xFFFFFFFF
                        )],
                        gap: 6,
                        ax: 'center'
                    )),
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
                              r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"></circle><path d="M12 7v5l3 2"></path></svg>''',
                              w: 14,
                              h: 14
                          )),
                          T(
                            'Session 28:40',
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
        Fx(
          100,
          Cl(
            [
              Bx(
                pad: [
                  14,
                  16,
                  0,
                  16
                ],
                child: Gd(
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
                                w: 36,
                                h: 36,
                                bg: 0xFFE8F5EE,
                                r: [
                                  11
                                ],
                                child: Rw(
                                  [
                                    Nf(
                                      Sv(
                                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="9" cy="8" r="3.5"></circle><path d="M2 20c0-4 3-6 7-6s7 2 7 6M16 4.5a3.5 3.5 0 0 1 0 7M18 14c2.5.6 4 2.4 4 6"></path></svg>''',
                                        w: 20,
                                        h: 20
                                  ))],
                                  gap: 0,
                                  ax: 'center',
                                  mx: 'center'
                            ))],
                            gap: 10,
                            ax: 'center',
                            mx: 'between'
                          ),
                          Bx(
                            mar: [
                              8,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              '1,240',
                              22,
                              700,
                              0xFF1F2937,
                              h: 1
                          )),
                          Bx(
                            mar: [
                              4,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'Users',
                              12,
                              400,
                              0xFF6B7280
                          )),
                          Bx(
                            mar: [
                              4,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              '+38 this week',
                              11,
                              600,
                              0xFF0E7C46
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
                                w: 36,
                                h: 36,
                                bg: 0xFFE8F5EE,
                                r: [
                                  11
                                ],
                                child: Rw(
                                  [
                                    Nf(
                                      Sv(
                                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 17a8 8 0 0 1 16 0zM3 17h18v2H3zM12 9V5"></path></svg>''',
                                        w: 20,
                                        h: 20
                                  ))],
                                  gap: 0,
                                  ax: 'center',
                                  mx: 'center'
                            ))],
                            gap: 10,
                            ax: 'center',
                            mx: 'between'
                          ),
                          Bx(
                            mar: [
                              8,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              '312',
                              22,
                              700,
                              0xFF1F2937,
                              h: 1
                          )),
                          Bx(
                            mar: [
                              4,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'Workers',
                              12,
                              400,
                              0xFF6B7280
                          )),
                          Bx(
                            mar: [
                              4,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              '+9 this week',
                              11,
                              600,
                              0xFF0E7C46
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
                                w: 36,
                                h: 36,
                                bg: 0xFFE8F5EE,
                                r: [
                                  11
                                ],
                                child: Rw(
                                  [
                                    Nf(
                                      Sv(
                                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 13l3-8h12l3 8v6H3zM3 13h5l1 3h6l1-3h5"></path></svg>''',
                                        w: 20,
                                        h: 20
                                  ))],
                                  gap: 0,
                                  ax: 'center',
                                  mx: 'center'
                              )),
                              Nf(
                                Sv(
                                  r'''<svg width="70" height="28" viewBox="0 0 70 28" aria-hidden="true"><polyline points="0,20 14,17 28,19 42,12 56,14 70,6 84,2" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"></polyline></svg>''',
                                  w: 70,
                                  h: 28
                            ))],
                            gap: 10,
                            ax: 'center',
                            mx: 'between'
                          ),
                          Bx(
                            mar: [
                              8,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              '86',
                              22,
                              700,
                              0xFF1F2937,
                              h: 1
                          )),
                          Bx(
                            mar: [
                              4,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'Requests today',
                              12,
                              400,
                              0xFF6B7280
                          )),
                          Bx(
                            mar: [
                              4,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              '+14% vs yesterday',
                              11,
                              600,
                              0xFF0E7C46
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
                                w: 36,
                                h: 36,
                                bg: 0xFFFDE7E5,
                                r: [
                                  11
                                ],
                                child: Rw(
                                  [
                                    Nf(
                                      Sv(
                                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#D93025" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="3"></circle><path d="M6 6a8.5 8.5 0 0 0 0 12M18 6a8.5 8.5 0 0 1 0 12"></path></svg>''',
                                        w: 20,
                                        h: 20
                                  ))],
                                  gap: 0,
                                  ax: 'center',
                                  mx: 'center'
                            ))],
                            gap: 10,
                            ax: 'center',
                            mx: 'between'
                          ),
                          Bx(
                            mar: [
                              8,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              '24',
                              22,
                              700,
                              0xFF1F2937,
                              h: 1
                          )),
                          Bx(
                            mar: [
                              4,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'Active now',
                              12,
                              400,
                              0xFF6B7280
                          )),
                          Bx(
                            mar: [
                              4,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'Live',
                              11,
                              600,
                              0xFFD93025
                  ))]))],
                  gap: 10,
                  rgap: 10
              )),
              Bx(
                pad: [
                  6,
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
                    Bx(
                      pad: [
                        8,
                        0,
                        2,
                        0
                      ],
                      child: T(
                        'Needs attention',
                        15,
                        700,
                        0xFF1F2937
                    )),
                    Bx(
                      pad: [
                        11,
                        0,
                        11,
                        0
                      ],
                      bdB: [
                        1,
                        0xFFF0F1F3
                      ],
                      child: Rw(
                        [
                          Bx(
                            w: 34,
                            h: 34,
                            bg: 0xFFFFF3D6,
                            r: [
                              10
                            ],
                            child: Rw(
                              [
                                Nf(
                                  Sv(
                                    r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#8A5200" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 17a8 8 0 0 1 16 0zM3 17h18v2H3zM12 9V5"></path></svg>''',
                                    w: 18,
                                    h: 18
                              ))],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                          )),
                          Fx(
                            100,
                            T(
                              'Worker approvals',
                              14,
                              500,
                              0xFF1F2937
                          )),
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
                              '9',
                              12,
                              700,
                              0xFF8A5200,
                              ta: 'center'
                          )),
                          Nf(
                            Sv(
                              r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#9CA3AF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 5l7 7-7 7"></path></svg>''',
                              w: 16,
                              h: 16
                        ))],
                        gap: 12,
                        ax: 'center'
                    )),
                    Bx(
                      pad: [
                        11,
                        0,
                        11,
                        0
                      ],
                      bdB: [
                        1,
                        0xFFF0F1F3
                      ],
                      child: Rw(
                        [
                          Bx(
                            w: 34,
                            h: 34,
                            bg: 0xFFFFF3D6,
                            r: [
                              10
                            ],
                            child: Rw(
                              [
                                Nf(
                                  Sv(
                                    r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#8A5200" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="6" width="18" height="13" rx="2"></rect><path d="M3 10h18"></path></svg>''',
                                    w: 18,
                                    h: 18
                              ))],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                          )),
                          Fx(
                            100,
                            T(
                              'Fee payments to review',
                              14,
                              500,
                              0xFF1F2937
                          )),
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
                              '4',
                              12,
                              700,
                              0xFF8A5200,
                              ta: 'center'
                          )),
                          Nf(
                            Sv(
                              r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#9CA3AF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 5l7 7-7 7"></path></svg>''',
                              w: 16,
                              h: 16
                        ))],
                        gap: 12,
                        ax: 'center'
                    )),
                    Bx(
                      pad: [
                        11,
                        0,
                        11,
                        0
                      ],
                      bdB: [
                        1,
                        0xFFF0F1F3
                      ],
                      child: Rw(
                        [
                          Bx(
                            w: 34,
                            h: 34,
                            bg: 0xFFE8F5EE,
                            r: [
                              10
                            ],
                            child: Rw(
                              [
                                Nf(
                                  Sv(
                                    r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 6h16v4a2 2 0 0 0 0 4v4H4v-4a2 2 0 0 0 0-4z"></path><path d="M10 6v12" stroke-dasharray="2 2"></path></svg>''',
                                    w: 18,
                                    h: 18
                              ))],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                          )),
                          Fx(
                            100,
                            T(
                              'Open support tickets',
                              14,
                              500,
                              0xFF1F2937
                          )),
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
                              '6',
                              12,
                              700,
                              0xFF0A5C35,
                              ta: 'center'
                          )),
                          Nf(
                            Sv(
                              r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#9CA3AF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 5l7 7-7 7"></path></svg>''',
                              w: 16,
                              h: 16
                        ))],
                        gap: 12,
                        ax: 'center'
                    )),
                    Bx(
                      pad: [
                        11,
                        0,
                        11,
                        0
                      ],
                      child: Rw(
                        [
                          Bx(
                            w: 34,
                            h: 34,
                            bg: 0xFFFDE7E5,
                            r: [
                              10
                            ],
                            child: Rw(
                              [
                                Nf(
                                  Sv(
                                    r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B3261E" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 21V4M5 4h11l-2 4 2 4H5"></path></svg>''',
                                    w: 18,
                                    h: 18
                              ))],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                          )),
                          Fx(
                            100,
                            T(
                              'Flagged issues',
                              14,
                              500,
                              0xFF1F2937
                          )),
                          Bx(
                            pad: [
                              3,
                              8,
                              3,
                              8
                            ],
                            bg: 0xFFFDE7E5,
                            r: [
                              10
                            ],
                            child: T(
                              '2',
                              12,
                              700,
                              0xFFB3261E,
                              ta: 'center'
                          )),
                          Nf(
                            Sv(
                              r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#9CA3AF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 5l7 7-7 7"></path></svg>''',
                              w: 16,
                              h: 16
                        ))],
                        gap: 12,
                        ax: 'center'
              ))])),
              Bx(
                pad: [
                  10,
                  14,
                  4,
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
                        Rw(
                          [
                            T(
                              'Live request feed',
                              15,
                              700,
                              0xFF1F2937
                            ),
                            Bx(
                              w: 8,
                              h: 8,
                              bg: 0xFFD93025,
                              r: [
                                999
                          ])],
                          gap: 8,
                          ax: 'center'
                        ),
                        Rw(
                          [
                            Nf(
                              Sv(
                                r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 9v6h4l5 4V5L8 9z"></path><path d="M16 9a4 4 0 0 1 0 6"></path></svg>''',
                                w: 16,
                                h: 16
                            )),
                            T(
                              'Sound on',
                              12,
                              600,
                              0xFF0E7C46
                          )],
                          gap: 6,
                          ax: 'center'
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      mar: [
                        6,
                        0,
                        0,
                        0
                      ],
                      child: Cl(
                        [
                          Bx(
                            pad: [
                              9,
                              0,
                              9,
                              0
                            ],
                            bdT: [
                              1,
                              0xFFF0F1F3
                            ],
                            child: Rw(
                              [
                                Nf(
                                  Bx(
                                    w: 8,
                                    h: 8,
                                    bg: 0xFF0E7C46,
                                    r: [
                                      999
                                ])),
                                Fx(
                                  100,
                                  Cl(
                                    [
                                      Rt(
                                        [
                                          TextSpan(
                                            style: ts(
                                              13.5,
                                              700,
                                              null
                                            ),
                                            children: [
                                              TextSpan(
                                                text: 'Fan repair, Johar Town'
                                        )])],
                                        14,
                                        400,
                                        0xFF1F2937
                                      ),
                                      T(
                                        '4 workers alerted',
                                        12,
                                        400,
                                        0xFF6B7280
                                )])),
                                T(
                                  'now',
                                  12,
                                  400,
                                  0xFF6B7280
                              )],
                              gap: 10,
                              ax: 'center'
                          )),
                          Bx(
                            pad: [
                              9,
                              0,
                              9,
                              0
                            ],
                            bdT: [
                              1,
                              0xFFF0F1F3
                            ],
                            child: Rw(
                              [
                                Nf(
                                  Bx(
                                    w: 8,
                                    h: 8,
                                    bg: 0xFF0E7C46,
                                    r: [
                                      999
                                ])),
                                Fx(
                                  100,
                                  Cl(
                                    [
                                      Rt(
                                        [
                                          TextSpan(
                                            style: ts(
                                              13.5,
                                              700,
                                              null
                                            ),
                                            children: [
                                              TextSpan(
                                                text: 'AC service, DHA'
                                        )])],
                                        14,
                                        400,
                                        0xFF1F2937
                                      ),
                                      T(
                                        '6 workers alerted',
                                        12,
                                        400,
                                        0xFF6B7280
                                )])),
                                T(
                                  '2 min',
                                  12,
                                  400,
                                  0xFF6B7280
                              )],
                              gap: 10,
                              ax: 'center'
        ))]))]))])),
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
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="3" width="7" height="7" rx="1.5"></rect><rect x="14" y="3" width="7" height="7" rx="1.5"></rect><rect x="3" y="14" width="7" height="7" rx="1.5"></rect><rect x="14" y="14" width="7" height="7" rx="1.5"></rect></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Dashboard',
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
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="6" width="18" height="13" rx="2"></rect><path d="M3 10h18M7 15h4"></path></svg>''',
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
