// GENERATED from the approved prototype: SCR-113 Availability
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr113Availability extends StatelessWidget {
  const Scr113Availability({super.key});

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
                          'Availability',
                          18,
                          700,
                          0xFFFFFFFF
                        ),
                        T(
                          'Control when you get requests',
                          12,
                          400,
                          0xFFCFE8D9
                )]))],
                gap: 10,
                ax: 'center'
        )])),
        Bx(
          pad: [
            14,
            14,
            14,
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
              Rw(
                [
                  Cl(
                    [
                      Rt(
                        [
                          TextSpan(
                            style: ts(
                              16,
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
                  )]),
                  Bx(
                    w: 50,
                    h: 30,
                    bg: 0xFF0E7C46,
                    r: [
                      15
                    ],
                    child: St(
                      [
                        Ps(
                          Bx(
                            w: 24,
                            h: 24,
                            bg: 0xFFFFFFFF,
                            r: [
                              999
                          ]),
                          t: 3,
                          r: 3,
                          w: 24,
                          h: 24
                )]))],
                gap: 10,
                ax: 'center',
                mx: 'between'
        )])),
        Bx(
          mar: [
            16,
            16,
            8,
            16
          ],
          child: T(
            'Quick hours',
            13.5,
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
                  'Next 2 hours',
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
                bg: 0xFF0E7C46,
                r: [
                  18
                ],
                child: T(
                  'Until 8 pm',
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
            4,
            4,
            4,
            4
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
                  12,
                  0,
                  12,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 96,
                      child: T(
                        'Mon to Fri',
                        14,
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
                  )]))],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
              )),
              Bx(
                pad: [
                  12,
                  0,
                  12,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 96,
                      child: T(
                        'Saturday',
                        14,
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
                  )]))],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
              )),
              Bx(
                pad: [
                  12,
                  0,
                  12,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 96,
                      child: T(
                        'Sunday',
                        14,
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
                  )]))],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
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
                      'Save',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'center'
    ))]))]);
  }
}
