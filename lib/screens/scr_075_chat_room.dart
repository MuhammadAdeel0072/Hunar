// GENERATED from the approved prototype: SCR-075 Chat Room
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr075ChatRoom extends StatelessWidget {
  const Scr075ChatRoom({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0E7C46,
      children: [
        Bx(
          pad: [
            14,
            12,
            14,
            12
          ],
          bg: 0xFF0E7C46,
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg>''',
                  w: 26,
                  h: 26
              )),
              Nf(
                Bx(
                  w: 42,
                  h: 42,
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
              ))),
              Fx(
                100,
                Cl(
                  [
                    Rw(
                      [
                        T(
                          'Ali Raza',
                          16,
                          700,
                          0xFFFFFFFF
                        ),
                        Nf(
                          Sv(
                            r'''<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="#CFE8D9" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M8 12l3 3 5-6"/></svg>''',
                            w: 15,
                            h: 15
                      ))],
                      gap: 6,
                      ax: 'center'
                    ),
                    T(
                      'online',
                      12,
                      400,
                      0xFFCFE8D9
              )])),
              Nf(
                Sv(
                  r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="6" width="13" height="12" rx="2"/><path d="M16 10l5-3v10l-5-3z"/></svg>''',
                  w: 24,
                  h: 24
              )),
              Bx(
                w: 6
              ),
              Nf(
                Sv(
                  r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z"/></svg>''',
                  w: 22,
                  h: 22
              )),
              Bx(
                w: 2
              ),
              Nf(
                Sv(
                  r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/></svg>''',
                  w: 22,
                  h: 22
            ))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          pad: [
            9,
            14,
            9,
            14
          ],
          bg: 0xFFFFFFFF,
          bdB: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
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
                  'Confirmed',
                  12.5,
                  700,
                  0xFF0A5C35
              )),
              Fx(
                100,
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
                          text: 'Fan repair'
                    )]),
                    TextSpan(
                      text: ' • Rs. 450 • Today, 5:00 pm'
                  )],
                  12.5,
                  400,
                  0xFF374151
              )),
              T(
                'Details',
                12.5,
                600,
                0xFF0E7C46
            )],
            gap: 10,
            ax: 'center'
        )),
        Fx(
          100,
          Bx(
            pad: [
              12,
              12,
              12,
              12
            ],
            bg: 0xFFE9F1EB,
            child: Cl(
              [
                Al(
                  'center',
                  Bx(
                    pad: [
                      4,
                      12,
                      4,
                      12
                    ],
                    bg: 0xFFFFFFFF,
                    r: [
                      10
                    ],
                    child: T(
                      'Today',
                      11.5,
                      400,
                      0xFF6B7280
                ))),
                Al(
                  'center',
                  Bx(
                    pad: [
                      5,
                      12,
                      5,
                      12
                    ],
                    mar: [
                      2,
                      0,
                      2,
                      0
                    ],
                    bg: 0xFFFFF3D6,
                    r: [
                      10
                    ],
                    child: T(
                      'Never share your OTP or pay outside the agreed terms',
                      11.5,
                      400,
                      0xFF7A5200
                ))),
                Al(
                  'start',
                  Bx(
                    maxWf: 0.78,
                    pad: [
                      8,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFFFFFFFF,
                    r: [
                      4,
                      14,
                      14,
                      14
                    ],
                    child: Cl(
                      [
                        T(
                          'Salam, I can come at 5 pm today.',
                          14.5,
                          400,
                          0xFF1F2937,
                          h: 1.35
                        ),
                        Bx(
                          mar: [
                            2,
                            0,
                            0,
                            0
                          ],
                          child: T(
                            '10:38',
                            10.5,
                            400,
                            0xFF6B7280,
                            ta: 'right'
                ))]))),
                Al(
                  'end',
                  Bx(
                    maxWf: 0.78,
                    pad: [
                      8,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFFD8F3DF,
                    r: [
                      14,
                      4,
                      14,
                      14
                    ],
                    child: Cl(
                      [
                        T(
                          'Fine. My fan makes a noise at night.',
                          14.5,
                          400,
                          0xFF1F2937,
                          h: 1.35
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
                              T(
                                '10:39',
                                10.5,
                                400,
                                0xFF6B7280
                              ),
                              Nf(
                                Sv(
                                  r'''<svg width="18" height="12" viewBox="0 0 18 12" fill="none" stroke="#34B7F1" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 6.5l3.5 3.5L11 2M7 9.5l1 1L15 2"/></svg>''',
                                  w: 18,
                                  h: 12
                            ))],
                            gap: 4,
                            ax: 'center',
                            mx: 'end'
                ))]))),
                Al(
                  'start',
                  Bx(
                    maxWf: 0.7,
                    pad: [
                      4,
                      4,
                      6,
                      4
                    ],
                    bg: 0xFFFFFFFF,
                    r: [
                      4,
                      14,
                      14,
                      14
                    ],
                    child: Cl(
                      [
                        Bx(
                          w: 210,
                          h: 130,
                          grad: [
                            135,
                            0xFFC9D6CE,
                            0xFF9FB8A9
                          ],
                          r: [
                            10
                          ],
                          child: Rw(
                            [
                              T(
                                'Photo of the fan',
                                12,
                                400,
                                0xFFFFFFFF
                            )],
                            gap: 0,
                            ax: 'center',
                            mx: 'center'
                        )),
                        Bx(
                          pad: [
                            4,
                            8,
                            0,
                            8
                          ],
                          child: T(
                            'Is this the same fan?',
                            14,
                            400,
                            0xFF1F2937
                        )),
                        Bx(
                          pad: [
                            0,
                            6,
                            0,
                            0
                          ],
                          child: T(
                            '10:40',
                            10.5,
                            400,
                            0xFF6B7280,
                            ta: 'right'
                ))]))),
                Al(
                  'end',
                  Bx(
                    w: 230,
                    pad: [
                      8,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFFD8F3DF,
                    r: [
                      14,
                      4,
                      14,
                      14
                    ],
                    child: Cl(
                      [
                        Rw(
                          [
                            Nf(
                              Bx(
                                w: 38,
                                h: 38,
                                bg: 0xFF0E7C46,
                                r: [
                                  999
                                ],
                                child: Rw(
                                  [
                                    Nf(
                                      Sv(
                                        r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="#fff" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M8 5l11 7-11 7z"/></svg>''',
                                        w: 18,
                                        h: 18
                                  ))],
                                  gap: 0,
                                  ax: 'center',
                                  mx: 'center'
                            ))),
                            Fx(
                              100,
                              Bx(
                                h: 28,
                                child: Rw(
                                  [
                                    Bx(
                                      w: 3,
                                      h: 8,
                                      bg: 0xFF0E7C46,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 14,
                                      bg: 0xFF0E7C46,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 20,
                                      bg: 0xFF0E7C46,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 12,
                                      bg: 0xFF0E7C46,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 18,
                                      bg: 0xFF0E7C46,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 24,
                                      bg: 0xFF0E7C46,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 10,
                                      bg: 0xFF0E7C46,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 16,
                                      bg: 0xFF0E7C46,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 22,
                                      bg: 0xFF0E7C46,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 14,
                                      bg: 0xFF9BBFA9,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 8,
                                      bg: 0xFF9BBFA9,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 18,
                                      bg: 0xFF9BBFA9,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 12,
                                      bg: 0xFF9BBFA9,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 20,
                                      bg: 0xFF9BBFA9,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 10,
                                      bg: 0xFF9BBFA9,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 16,
                                      bg: 0xFF9BBFA9,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 12,
                                      bg: 0xFF9BBFA9,
                                      r: [
                                        2
                                    ]),
                                    Bx(
                                      w: 3,
                                      h: 8,
                                      bg: 0xFF9BBFA9,
                                      r: [
                                        2
                                  ])],
                                  gap: 2,
                                  ax: 'center'
                          )))],
                          gap: 10,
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
                              T(
                                '0:24',
                                10.5,
                                400,
                                0xFF6B7280
                              ),
                              Rw(
                                [
                                  T(
                                    '10:41',
                                    10.5,
                                    400,
                                    0xFF6B7280
                                  ),
                                  Nf(
                                    Sv(
                                      r'''<svg width="18" height="12" viewBox="0 0 18 12" fill="none" stroke="#34B7F1" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 6.5l3.5 3.5L11 2M7 9.5l1 1L15 2"/></svg>''',
                                      w: 18,
                                      h: 12
                                ))],
                                gap: 4,
                                ax: 'center'
                            )],
                            gap: 10,
                            ax: 'center',
                            mx: 'between'
                ))]))),
                Al(
                  'start',
                  Bx(
                    w: 250,
                    pad: [
                      4,
                      4,
                      4,
                      4
                    ],
                    bg: 0xFFFFFFFF,
                    r: [
                      4,
                      14,
                      14,
                      14
                    ],
                    child: Cl(
                      [
                        Bx(
                          h: 96,
                          bg: 0xFFE4EFE6,
                          r: [
                            10
                          ],
                          clip: true,
                          child: Cl(
                            [
                              Sv(
                                r'''<svg width="100%" height="100%" viewBox="0 0 242 96" aria-hidden="true"><rect y="40" width="242" height="14" fill="#fff"/><rect x="90" width="14" height="96" fill="#fff"/><rect x="150" y="8" width="60" height="26" rx="4" fill="#CDE7C9"/><path d="M30 80L98 48" stroke="#0E7C46" stroke-width="3" stroke-dasharray="5 4"/><circle cx="98" cy="48" r="8" fill="#0E7C46" stroke="#fff" stroke-width="3"/></svg>'''
                        )])),
                        Bx(
                          pad: [
                            8,
                            8,
                            4,
                            8
                          ],
                          child: Rw(
                            [
                              Nf(
                                Sv(
                                  r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#D93025" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 21s-7-6-7-11a7 7 0 0 1 14 0c0 5-7 11-7 11z"/><circle cx="12" cy="10" r="2.5"/></svg>''',
                                  w: 20,
                                  h: 20
                              )),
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
                                              text: 'Live location'
                                      )])],
                                      14,
                                      400,
                                      0xFF1F2937
                                    ),
                                    T(
                                      'On the way • about 12 min (approximate)',
                                      12,
                                      400,
                                      0xFF6B7280
                            )]))],
                            gap: 8,
                            ax: 'center'
                        )),
                        Bx(
                          pad: [
                            8,
                            0,
                            0,
                            0
                          ],
                          mar: [
                            4,
                            8,
                            6,
                            8
                          ],
                          bdT: [
                            1,
                            0xFFEEEEEE
                          ],
                          child: T(
                            'Follow on map',
                            14,
                            600,
                            0xFF0E7C46,
                            ta: 'center'
                ))]))),
                Al(
                  'start',
                  Bx(
                    pad: [
                      10,
                      14,
                      10,
                      14
                    ],
                    bg: 0xFFFFFFFF,
                    r: [
                      4,
                      14,
                      14,
                      14
                    ],
                    child: Rw(
                      [
                        Bx(
                          w: 7,
                          h: 7,
                          bg: 0xFF9CA3AF,
                          r: [
                            999
                        ]),
                        Bx(
                          w: 7,
                          h: 7,
                          bg: 0xFFB8BEC6,
                          r: [
                            999
                        ]),
                        Bx(
                          w: 7,
                          h: 7,
                          bg: 0xFFD1D5DB,
                          r: [
                            999
                      ])],
                      gap: 4,
                      ax: 'stretch'
              )))],
              gap: 8
        ))),
        Bx(
          pad: [
            8,
            10,
            14,
            10
          ],
          bg: 0xFFE9F1EB,
          child: Rw(
            [
              Nf(
                Bx(
                  w: 46,
                  h: 46,
                  bg: 0xFFFFFFFF,
                  r: [
                    999
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>''',
                          w: 26,
                          h: 26
                    ))],
                    gap: 0,
                    ax: 'center',
                    mx: 'center'
              ))),
              Fx(
                100,
                Bx(
                  h: 46,
                  pad: [
                    0,
                    14,
                    0,
                    14
                  ],
                  bg: 0xFFFFFFFF,
                  r: [
                    24
                  ],
                  child: Rw(
                    [
                      Fx(
                        100,
                        T(
                          'Message',
                          15,
                          400,
                          0xFF6B7280
                      )),
                      Nf(
                        Sv(
                          r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M8 14c1 1.5 2.3 2 4 2s3-.5 4-2M9 9.5h.01M15 9.5h.01" /></svg>''',
                          w: 22,
                          h: 22
                      )),
                      Nf(
                        Sv(
                          r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 8h4l2-3h6l2 3h4v11H3z"/><circle cx="12" cy="13" r="3.5"/></svg>''',
                          w: 22,
                          h: 22
                    ))],
                    gap: 10,
                    ax: 'center'
              ))),
              Nf(
                Bx(
                  w: 46,
                  h: 46,
                  bg: 0xFF0E7C46,
                  r: [
                    999
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="3" width="6" height="12" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/></svg>''',
                          w: 22,
                          h: 22
                    ))],
                    gap: 0,
                    ax: 'center',
                    mx: 'center'
            )))],
            gap: 8,
            ax: 'center'
    ))]);
  }
}
