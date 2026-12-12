// GENERATED from the approved prototype: SCR-129 Categories (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr129CategoriesAdmin extends StatelessWidget {
  const Scr129CategoriesAdmin({super.key});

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
                'Categories',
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
                        'Search category',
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
                  10,
                  16,
                  10,
                  16
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Nf(
                      Img(
                        'assets/images/cat_electrician.png',
                        w: 44,
                        h: 44,
                        fit: 'contain'
                    )),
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
                                    text: 'Electrician'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            '5 sub-services • Negotiable',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    Nf(
                      Bx(
                        w: 44,
                        h: 26,
                        bg: 0xFF0E7C46,
                        r: [
                          13
                        ],
                        child: St(
                          [
                            Ps(
                              Bx(
                                w: 20,
                                h: 20,
                                bg: 0xFFFFFFFF,
                                r: [
                                  999
                              ]),
                              t: 3,
                              r: 3,
                              w: 20,
                              h: 20
                  )])))],
                  gap: 12,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  10,
                  16,
                  10,
                  16
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Nf(
                      Img(
                        'assets/images/cat_plumber.png',
                        w: 44,
                        h: 44,
                        fit: 'contain'
                    )),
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
                                    text: 'Plumber'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            '4 sub-services • Negotiable',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    Nf(
                      Bx(
                        w: 44,
                        h: 26,
                        bg: 0xFF0E7C46,
                        r: [
                          13
                        ],
                        child: St(
                          [
                            Ps(
                              Bx(
                                w: 20,
                                h: 20,
                                bg: 0xFFFFFFFF,
                                r: [
                                  999
                              ]),
                              t: 3,
                              r: 3,
                              w: 20,
                              h: 20
                  )])))],
                  gap: 12,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  10,
                  16,
                  10,
                  16
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Nf(
                      Img(
                        'assets/images/cat_acrepair.png',
                        w: 44,
                        h: 44,
                        fit: 'contain'
                    )),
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
                                    text: 'AC Repair'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            '3 sub-services • Quotation',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    Nf(
                      Bx(
                        w: 44,
                        h: 26,
                        bg: 0xFF0E7C46,
                        r: [
                          13
                        ],
                        child: St(
                          [
                            Ps(
                              Bx(
                                w: 20,
                                h: 20,
                                bg: 0xFFFFFFFF,
                                r: [
                                  999
                              ]),
                              t: 3,
                              r: 3,
                              w: 20,
                              h: 20
                  )])))],
                  gap: 12,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  10,
                  16,
                  10,
                  16
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Nf(
                      Img(
                        'assets/images/cat_tutor.png',
                        w: 44,
                        h: 44,
                        fit: 'contain'
                    )),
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
                                    text: 'Tutor'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            '4 sub-services • Fixed',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    Nf(
                      Bx(
                        w: 44,
                        h: 26,
                        bg: 0xFF0E7C46,
                        r: [
                          13
                        ],
                        child: St(
                          [
                            Ps(
                              Bx(
                                w: 20,
                                h: 20,
                                bg: 0xFFFFFFFF,
                                r: [
                                  999
                              ]),
                              t: 3,
                              r: 3,
                              w: 20,
                              h: 20
                  )])))],
                  gap: 12,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  10,
                  16,
                  10,
                  16
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Nf(
                      Img(
                        'assets/images/cat_gardener.png',
                        w: 44,
                        h: 44,
                        fit: 'contain'
                    )),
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
                                    text: 'Gardener'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            '2 sub-services • Negotiable',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    Nf(
                      Bx(
                        w: 44,
                        h: 26,
                        bg: 0xFFD1D5DB,
                        r: [
                          13
                        ],
                        child: St(
                          [
                            Ps(
                              Bx(
                                w: 20,
                                h: 20,
                                bg: 0xFFFFFFFF,
                                r: [
                                  999
                              ]),
                              l: 3,
                              t: 3,
                              w: 20,
                              h: 20
                  )])))],
                  gap: 12,
                  ax: 'center'
        ))])),
        const Spacer(
        ),
        Bx(
          mar: [
            0,
            16,
            12,
            16
          ],
          child: Cl(
            [
              Bx(
                h: 50,
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>''',
                        w: 20,
                        h: 20
                    )),
                    T(
                      'Add category',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 8,
                  ax: 'center',
                  mx: 'center'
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
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.5-7 8-7s8 3 8 7"/></svg>''',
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
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 5l7 7-7 7"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'More',
                      11,
                      600,
                      0xFF0E7C46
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
