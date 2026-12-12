// GENERATED from the approved prototype: SCR-098 Working Hours
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr098WorkingHours extends StatelessWidget {
  const Scr098WorkingHours({super.key});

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
              Fx(
                100,
                Cl(
                  [
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            17,
                            700,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'Working hours'
                      )])],
                      14,
                      400,
                      0xFFFFFFFF
                    ),
                    T(
                      'Set when you take jobs',
                      12,
                      400,
                      0xFFCFE8D9
            )]))],
            gap: 10,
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
          child: Rw(
            [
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
                              text: 'Available now'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'You rank higher while available',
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
            gap: 10,
            ax: 'center'
        )),
        Bx(
          mar: [
            16,
            16,
            8,
            16
          ],
          child: T(
            'Quick hours',
            13,
            700,
            0xFF1F2937
        )),
        Bx(
          pad: [
            0,
            16,
            0,
            16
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
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'Next 2 hours',
                  13,
                  600,
                  0xFF374151
              )),
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                bg: 0xFFE8F5EE,
                r: [
                  18
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: T(
                  'Until 8 pm',
                  13,
                  600,
                  0xFF0A5C35
              )),
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'Tomorrow',
                  13,
                  600,
                  0xFF374151
            ))],
            gap: 8,
            ax: 'center'
        )),
        Bx(
          pad: [
            2,
            14,
            2,
            14
          ],
          mar: [
            14,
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
                  13,
                  0,
                  13,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 104,
                      child: T(
                        'Monday',
                        14.5,
                        700,
                        0xFF1F2937
                    )),
                    Fx(
                      100,
                      T(
                        '9:00 am to 8:00 pm',
                        13,
                        400,
                        0xFF6B7280
                    )),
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
                  gap: 10,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  13,
                  0,
                  13,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 104,
                      child: T(
                        'Tuesday',
                        14.5,
                        700,
                        0xFF1F2937
                    )),
                    Fx(
                      100,
                      T(
                        '9:00 am to 8:00 pm',
                        13,
                        400,
                        0xFF6B7280
                    )),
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
                  gap: 10,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  13,
                  0,
                  13,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 104,
                      child: T(
                        'Wednesday',
                        14.5,
                        700,
                        0xFF1F2937
                    )),
                    Fx(
                      100,
                      T(
                        '9:00 am to 8:00 pm',
                        13,
                        400,
                        0xFF6B7280
                    )),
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
                  gap: 10,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  13,
                  0,
                  13,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 104,
                      child: T(
                        'Thursday',
                        14.5,
                        700,
                        0xFF1F2937
                    )),
                    Fx(
                      100,
                      T(
                        '9:00 am to 8:00 pm',
                        13,
                        400,
                        0xFF6B7280
                    )),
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
                  gap: 10,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  13,
                  0,
                  13,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 104,
                      child: T(
                        'Friday',
                        14.5,
                        700,
                        0xFF1F2937
                    )),
                    Fx(
                      100,
                      T(
                        '9:00 am to 8:00 pm',
                        13,
                        400,
                        0xFF6B7280
                    )),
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
                  gap: 10,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  13,
                  0,
                  13,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 104,
                      child: T(
                        'Saturday',
                        14.5,
                        700,
                        0xFF1F2937
                    )),
                    Fx(
                      100,
                      T(
                        '10:00 am to 4:00 pm',
                        13,
                        400,
                        0xFF6B7280
                    )),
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
                  gap: 10,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  13,
                  0,
                  13,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 104,
                      child: T(
                        'Sunday',
                        14.5,
                        700,
                        0xFF1F2937
                    )),
                    Fx(
                      100,
                      T(
                        'Off',
                        13,
                        400,
                        0xFF6B7280
                    )),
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
                  gap: 10,
                  ax: 'center'
        ))])),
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
                      'Save',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
    ))]))]);
  }
}
