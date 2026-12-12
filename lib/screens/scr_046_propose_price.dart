// GENERATED from the approved prototype: SCR-046 Propose Price
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr046ProposePrice extends StatelessWidget {
  const Scr046ProposePrice({super.key});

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
            0,
            16
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg>''',
                  w: 26,
                  h: 26
              )),
              Fx(
                100,
                Cl(
                  [
                    T(
                      'New request',
                      20,
                      700,
                      0xFF0A5C35
                    ),
                    T(
                      'Step 4 of 5 • Your price',
                      12,
                      400,
                      0xFF6B7280
              )])),
              T(
                'Cancel',
                12,
                600,
                0xFF6B7280
            )],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          pad: [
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
                  h: 5,
                  bg: 0xFF0E7C46,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFF0E7C46,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFF0E7C46,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFF0E7C46,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFFE5E7EB,
                  r: [
                    3
            ]))],
            gap: 6,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            14,
            12,
            14
          ],
          mar: [
            16,
            16,
            0,
            16
          ],
          bg: 0xFFF4F7F5,
          r: [
            16
          ],
          child: Cl(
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
                        text: 'Electrician: Fan repair'
                )])],
                14,
                400,
                0xFF1F2937
              ),
              Bx(
                mar: [
                  6,
                  0,
                  0,
                  0
                ],
                child: Rw(
                  [
                    Rw(
                      [
                        Nf(
                          Sv(
                            r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 21s-7-6-7-11a7 7 0 0 1 14 0c0 5-7 11-7 11z"/><circle cx="12" cy="10" r="2.5"/></svg>''',
                            w: 14,
                            h: 14
                        )),
                        T(
                          'Johar Town',
                          12.5,
                          400,
                          0xFF6B7280
                      )],
                      gap: 4,
                      ax: 'center'
                    ),
                    Rw(
                      [
                        Nf(
                          Sv(
                            r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>''',
                            w: 14,
                            h: 14
                        )),
                        T(
                          'Today, 5:00 pm',
                          12.5,
                          400,
                          0xFF6B7280
                      )],
                      gap: 4,
                      ax: 'center'
                  )],
                  gap: 14,
                  ax: 'center'
        ))])),
        Bx(
          mar: [
            22,
            16,
            0,
            16
          ],
          child: Cl(
            [
              T(
                'What price do you offer?',
                13,
                600,
                0xFF374151,
                ta: 'center'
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
                    Nf(
                      Bx(
                        w: 52,
                        h: 52,
                        r: [
                          999
                        ],
                        bd: [
                          1.5,
                          0xFF0E7C46
                        ],
                        child: Rw(
                          [
                            Nf(
                              Sv(
                                r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14"/></svg>''',
                                w: 24,
                                h: 24
                          ))],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                    ))),
                    Cl(
                      [
                        T(
                          'Rs. 400',
                          44,
                          700,
                          0xFF0E7C46,
                          h: 1,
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
                            'Pakistani rupees (PKR)',
                            12,
                            400,
                            0xFF6B7280,
                            ta: 'center'
                    ))]),
                    Nf(
                      Bx(
                        w: 52,
                        h: 52,
                        r: [
                          999
                        ],
                        bd: [
                          1.5,
                          0xFF0E7C46
                        ],
                        child: Rw(
                          [
                            Nf(
                              Sv(
                                r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>''',
                                w: 24,
                                h: 24
                          ))],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                  )))],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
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
                    Bx(
                      pad: [
                        8,
                        14,
                        8,
                        14
                      ],
                      r: [
                        18
                      ],
                      bd: [
                        1,
                        0xFFD1D5DB
                      ],
                      child: T(
                        '+ Rs. 50',
                        13,
                        600,
                        0xFF374151,
                        ta: 'center'
                    )),
                    Bx(
                      pad: [
                        8,
                        14,
                        8,
                        14
                      ],
                      r: [
                        18
                      ],
                      bd: [
                        1,
                        0xFFD1D5DB
                      ],
                      child: T(
                        '+ Rs. 100',
                        13,
                        600,
                        0xFF374151,
                        ta: 'center'
                    )),
                    Bx(
                      pad: [
                        8,
                        14,
                        8,
                        14
                      ],
                      r: [
                        18
                      ],
                      bd: [
                        1,
                        0xFFD1D5DB
                      ],
                      child: T(
                        '+ Rs. 200',
                        13,
                        600,
                        0xFF374151,
                        ta: 'center'
                  ))],
                  gap: 8,
                  ax: 'center',
                  mx: 'center'
        ))])),
        Bx(
          pad: [
            14,
            14,
            14,
            14
          ],
          mar: [
            22,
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
                    'Price guide for this service',
                    13,
                    700,
                    0xFF1F2937
                  ),
                  T(
                    'Set by Hunar Near Me',
                    12,
                    400,
                    0xFF6B7280
                )],
                gap: 10,
                ax: 'center',
                mx: 'between'
              ),
              Bx(
                h: 8,
                mar: [
                  20,
                  0,
                  8,
                  0
                ],
                bg: 0xFFE5E7EB,
                r: [
                  4
                ],
                child: St(
                  [
                    Ps(
                      Bx(
                        h: 8,
                        bg: 0xFFCFE8D9,
                        r: [
                          4
                      ]),
                      l: 0,
                      t: 0,
                      r: 0,
                      h: 8
                    ),
                    Ps(
                      Bx(
                        w: 20,
                        h: 20,
                        mar: [
                          0,
                          0,
                          0,
                          -10
                        ],
                        bg: 0xFF0E7C46,
                        r: [
                          999
                        ],
                        bd: [
                          3,
                          0xFFFFFFFF
                      ]),
                      t: -6,
                      w: 20,
                      h: 20
              )])),
              Rw(
                [
                  T(
                    'Rs. 300',
                    12,
                    400,
                    0xFF6B7280
                  ),
                  T(
                    'Rs. 800',
                    12,
                    400,
                    0xFF6B7280
                )],
                gap: 10,
                ax: 'center',
                mx: 'between'
        )])),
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
          bg: 0xFFE8F5EE,
          r: [
            12
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/></svg>''',
                  w: 18,
                  h: 18
              )),
              T(
                'Workers can accept your price or send a counter-offer. You choose the best one. Request expires in 15 minutes if nobody accepts.',
                12.5,
                400,
                0xFF0A5C35,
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
                      'Continue',
                      15,
                      600,
                      0xFFFFFFFF
                    ),
                    Nf(
                      Sv(
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>''',
                        w: 20,
                        h: 20
                  ))],
                  gap: 10,
                  ax: 'center',
                  mx: 'center'
    ))]))]);
  }
}
