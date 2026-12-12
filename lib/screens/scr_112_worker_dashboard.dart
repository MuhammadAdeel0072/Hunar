// GENERATED from the approved prototype: SCR-112 Worker Dashboard
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr112WorkerDashboard extends StatelessWidget {
  const Scr112WorkerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0E7C46,
      children: [
        Bx(
          pad: [
            18,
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
                  Bx(
                    w: 46,
                    h: 46,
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
                        T(
                          'Salam,',
                          12,
                          400,
                          0xFFCFE8D9
                        ),
                        T(
                          'Ali Raza',
                          19,
                          700,
                          0xFFFFFFFF
                  )])),
                  Bx(
                    w: 42,
                    h: 42,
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
                                r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 17V11a6 6 0 0 1 12 0v6l2 2H4zM10 21h4"></path></svg>''',
                                w: 22,
                                h: 22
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
                              0xFF0E7C46
                          ]),
                          t: 8,
                          r: 9,
                          w: 9,
                          h: 9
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
                  14,
                  0,
                  0,
                  0
                ],
                bg: 0x1FFFFFFF,
                r: [
                  14
                ],
                child: Rw(
                  [
                    Fx(
                      100,
                      Cl(
                        [
                          T(
                            'Available now',
                            14,
                            600,
                            0xFFFFFFFF
                          ),
                          T(
                            'Customers within 10 km can send requests',
                            12,
                            400,
                            0xFFCFE8D9
                    )])),
                    Bx(
                      w: 46,
                      h: 27,
                      bg: 0xFFFFFFFF,
                      r: [
                        14
                      ],
                      child: St(
                        [
                          Ps(
                            Bx(
                              w: 21,
                              h: 21,
                              bg: 0xFF0E7C46,
                              r: [
                                999
                            ]),
                            t: 3,
                            r: 3,
                            w: 21,
                            h: 21
                  )]))],
                  gap: 10,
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
                                w: 38,
                                h: 38,
                                bg: 0xFFFFF3D6,
                                r: [
                                  12
                                ],
                                child: Rw(
                                  [
                                    Nf(
                                      Sv(
                                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#B26A00" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 13l3-8h12l3 8v6H3zM3 13h5l1 3h6l1-3h5"></path></svg>''',
                                        w: 20,
                                        h: 20
                                  ))],
                                  gap: 0,
                                  ax: 'center',
                                  mx: 'center'
                              )),
                              Cl(
                                [
                                  T(
                                    '3',
                                    21,
                                    700,
                                    0xFF1F2937,
                                    h: 1
                                  ),
                                  Bx(
                                    mar: [
                                      3,
                                      0,
                                      0,
                                      0
                                    ],
                                    child: T(
                                      'New requests',
                                      12,
                                      400,
                                      0xFF6B7280
                            ))])],
                            gap: 10,
                            ax: 'center'
                          ),
                          Bx(
                            mar: [
                              8,
                              0,
                              0,
                              0
                            ],
                            child: Rw(
                              [
                                T(
                                  'Reply within 15 min',
                                  11,
                                  400,
                                  0xFFB26A00
                              )],
                              gap: 4,
                              ax: 'center'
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
                                w: 38,
                                h: 38,
                                bg: 0xFFE8F5EE,
                                r: [
                                  12
                                ],
                                child: Rw(
                                  [
                                    Nf(
                                      Sv(
                                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="7" width="18" height="13" rx="2"></rect><path d="M9 7V5h6v2M3 13h18"></path></svg>''',
                                        w: 20,
                                        h: 20
                                  ))],
                                  gap: 0,
                                  ax: 'center',
                                  mx: 'center'
                              )),
                              Cl(
                                [
                                  T(
                                    '1',
                                    21,
                                    700,
                                    0xFF1F2937,
                                    h: 1
                                  ),
                                  Bx(
                                    mar: [
                                      3,
                                      0,
                                      0,
                                      0
                                    ],
                                    child: T(
                                      'Active job',
                                      12,
                                      400,
                                      0xFF6B7280
                            ))])],
                            gap: 10,
                            ax: 'center'
                          ),
                          Bx(
                            mar: [
                              8,
                              0,
                              0,
                              0
                            ],
                            child: Rw(
                              [
                                T(
                                  'Today, 5:00 pm',
                                  11,
                                  400,
                                  0xFF0E7C46
                              )],
                              gap: 4,
                              ax: 'center'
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
                                w: 38,
                                h: 38,
                                bg: 0xFFFFF3D6,
                                r: [
                                  12
                                ],
                                child: Rw(
                                  [
                                    Nf(
                                      Sv(
                                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#B26A00" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l2.8 5.8 6.2.9-4.5 4.4 1 6.2L12 17.3 6.5 20.3l1-6.2L3 9.7l6.2-.9z"></path></svg>''',
                                        w: 20,
                                        h: 20
                                  ))],
                                  gap: 0,
                                  ax: 'center',
                                  mx: 'center'
                              )),
                              Cl(
                                [
                                  T(
                                    '4.8',
                                    21,
                                    700,
                                    0xFF1F2937,
                                    h: 1
                                  ),
                                  Bx(
                                    mar: [
                                      3,
                                      0,
                                      0,
                                      0
                                    ],
                                    child: T(
                                      '126 reviews',
                                      12,
                                      400,
                                      0xFF6B7280
                            ))])],
                            gap: 10,
                            ax: 'center'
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
                                w: 38,
                                h: 38,
                                bg: 0xFFE8F5EE,
                                r: [
                                  12
                                ],
                                child: Rw(
                                  [
                                    Nf(
                                      Sv(
                                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"></path><circle cx="12" cy="12" r="3"></circle></svg>''',
                                        w: 20,
                                        h: 20
                                  ))],
                                  gap: 0,
                                  ax: 'center',
                                  mx: 'center'
                              )),
                              Cl(
                                [
                                  T(
                                    '57',
                                    21,
                                    700,
                                    0xFF1F2937,
                                    h: 1
                                  ),
                                  Bx(
                                    mar: [
                                      3,
                                      0,
                                      0,
                                      0
                                    ],
                                    child: T(
                                      'Profile views',
                                      12,
                                      400,
                                      0xFF6B7280
                            ))])],
                            gap: 10,
                            ax: 'center'
                          ),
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
                                    r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 15l5-5 4 4 5-6M15 8h4v4"></path></svg>''',
                                    w: 14,
                                    h: 14
                                )),
                                T(
                                  '+12% this week',
                                  11,
                                  400,
                                  0xFF0E7C46
                              )],
                              gap: 4,
                              ax: 'center'
                  ))]))],
                  gap: 10,
                  rgap: 10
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
                bdL: [
                  4,
                  0xFFF5A623
                ],
                child: Cl(
                  [
                    Rw(
                      [
                        Rw(
                          [
                            T(
                              'New request',
                              15,
                              700,
                              0xFF1F2937
                            ),
                            Bx(
                              pad: [
                                2,
                                8,
                                2,
                                8
                              ],
                              bg: 0xFFFFF3D6,
                              r: [
                                10
                              ],
                              child: Cl(
                                [
                                  Sv(
                                    r'''<svg width="11" height="11" viewBox="0 0 24 24" fill="none" stroke="#8A5200" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"></circle><path d="M12 7v5l3 2"></path></svg>''',
                                    w: 11,
                                    h: 11
                                  ),
                                  T(
                                    '11 min left',
                                    11,
                                    700,
                                    0xFF8A5200
                          )]))],
                          gap: 8,
                          ax: 'center'
                        ),
                        T(
                          'Rs. 400',
                          17,
                          700,
                          0xFF0E7C46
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
                      child: T(
                        'Fan repair • fan makes noise and runs slowly',
                        14,
                        400,
                        0xFF1F2937
                    )),
                    Bx(
                      mar: [
                        6,
                        0,
                        0,
                        0
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 21s-7-6-7-11a7 7 0 0 1 14 0c0 5-7 11-7 11z"></path><circle cx="12" cy="10" r="2.5"></circle></svg>''',
                              w: 14,
                              h: 14
                          )),
                          T(
                            '1.2 km away (approximate)',
                            12,
                            400,
                            0xFF6B7280
                        )],
                        gap: 12,
                        ax: 'center'
                    )),
                    Bx(
                      mar: [
                        12,
                        0,
                        0,
                        0
                      ],
                      child: Rw(
                        [
                          Fx(
                            120,
                            Bx(
                              h: 42,
                              bg: 0xFF0E7C46,
                              r: [
                                12
                              ],
                              child: Rw(
                                [
                                  Nf(
                                    Sv(
                                      r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"></path></svg>''',
                                      w: 16,
                                      h: 16
                                  )),
                                  T(
                                    'Accept',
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
                              h: 42,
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
                                    'Counter',
                                    14,
                                    600,
                                    0xFF0E7C46
                                )],
                                gap: 0,
                                ax: 'center',
                                mx: 'center'
                          ))),
                          Bx(
                            w: 42,
                            h: 42,
                            r: [
                              12
                            ],
                            bd: [
                              1.5,
                              0xFFE5E7EB
                            ],
                            child: Rw(
                              [
                                T(
                                  '×',
                                  18,
                                  400,
                                  0xFF6B7280
                              )],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                        ))],
                        gap: 8,
                        ax: 'center'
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
                      w: 42,
                      h: 42,
                      bg: 0xFFE8F5EE,
                      r: [
                        12
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="7" width="18" height="13" rx="2"></rect><path d="M9 7V5h6v2M3 13h18"></path></svg>''',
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
                                  null,
                                  700,
                                  null
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Fan repair • Sana Malik'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Today, 5:00 pm • Rs. 450 • Confirmed',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    Bx(
                      pad: [
                        8,
                        12,
                        8,
                        12
                      ],
                      bg: 0xFF0E7C46,
                      r: [
                        10
                      ],
                      child: T(
                        'On the way',
                        12,
                        600,
                        0xFFFFFFFF
                  ))],
                  gap: 12,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  10,
                  14,
                  10,
                  14
                ],
                mar: [
                  12,
                  16,
                  0,
                  16
                ],
                bg: 0xFFF4F7F5,
                r: [
                  14
                ],
                child: Cl(
                  [
                    Rw(
                      [
                        T(
                          'Profile completeness',
                          12.5,
                          700,
                          0xFF1F2937
                        ),
                        T(
                          '80%',
                          12.5,
                          700,
                          0xFF0E7C46
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      h: 6,
                      mar: [
                        8,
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
                            wf: 0.8,
                            h: 6,
                            bg: 0xFF0E7C46,
                            r: [
                              3
                    ])])),
                    Bx(
                      mar: [
                        6,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'Add 4 more portfolio photos to reach 100%',
                        12,
                        400,
                        0xFF6B7280
        ))]))])),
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
                St(
                  [
                    Cl(
                      [
                        Sv(
                          r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 13l3-8h12l3 8v6H3zM3 13h5l1 3h6l1-3h5"></path></svg>''',
                          w: 22,
                          h: 22
                        ),
                        T(
                          'Requests',
                          11,
                          500,
                          0xFF6B7280
                      )],
                      gap: 3,
                      ax: 'center',
                      mx: 'center'
                    ),
                    Ps(
                      Bx(
                        h: 16,
                        pad: [
                          0,
                          4,
                          0,
                          4
                        ],
                        bg: 0xFFD93025,
                        r: [
                          8
                        ],
                        child: Rw(
                          [
                            T(
                              '3',
                              10,
                              700,
                              0xFFFFFFFF
                          )],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                      )),
                      t: 8,
                      h: 16
              )])),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="7" width="18" height="13" rx="2"></rect><path d="M9 7V5h6v2M3 13h18"></path></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Jobs',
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
                St(
                  [
                    Cl(
                      [
                        Sv(
                          r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 5h16v11H9l-5 4z"></path></svg>''',
                          w: 22,
                          h: 22
                        ),
                        T(
                          'Chats',
                          11,
                          500,
                          0xFF6B7280
                      )],
                      gap: 3,
                      ax: 'center',
                      mx: 'center'
                    ),
                    Ps(
                      Bx(
                        h: 16,
                        pad: [
                          0,
                          4,
                          0,
                          4
                        ],
                        bg: 0xFFD93025,
                        r: [
                          8
                        ],
                        child: Rw(
                          [
                            T(
                              '2',
                              10,
                              700,
                              0xFFFFFFFF
                          )],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                      )),
                      t: 8,
                      h: 16
              )])),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"></circle><path d="M4 21c0-4 3.5-7 8-7s8 3 8 7"></path></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Profile',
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
