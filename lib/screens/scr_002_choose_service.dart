// GENERATED from the approved prototype: SCR-002 Choose Service
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr002ChooseService extends StatelessWidget {
  const Scr002ChooseService({super.key});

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
            4,
            16
          ],
          child: Rw(
            [
              Bx(
                w: 44,
                child: Cl(
                  [
                    Sv(
                      r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"></path></svg>''',
                      w: 24,
                      h: 24
              )])),
              Cl(
                [
                  Sv(
                    r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14.7 6.3a4 4 0 0 0-5 5L3 18l3 3 6.7-6.7a4 4 0 0 0 5-5l-2.5 2.5-2.2-.7-.7-2.2z"></path></svg>''',
                    w: 26,
                    h: 26
                  ),
                  T(
                    'Hunar Near Me',
                    13,
                    700,
                    0xFF0A5C35,
                    ta: 'center'
              )]),
              Bx(
                w: 70,
                child: Rw(
                  [
                    T(
                      'English',
                      13,
                      600,
                      0xFF0A5C35
                    ),
                    Nf(
                      Sv(
                        r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9l6 6 6-6"></path></svg>''',
                        w: 16,
                        h: 16
                  ))],
                  gap: 2,
                  ax: 'center',
                  mx: 'end'
            ))],
            gap: 10,
            ax: 'center',
            mx: 'between'
        )),
        Bx(
          pad: [
            8,
            16,
            12,
            16
          ],
          child: Cl(
            [
              T(
                'Choose Service Type',
                26,
                700,
                0xFF0A5C35
              ),
              T(
                'Select the service you need',
                14,
                400,
                0xFF6B7280
        )])),
        Bx(
          pad: [
            0,
            16,
            0,
            16
          ],
          child: Gd(
            3,
            [
              Bx(
                pad: [
                  14,
                  4,
                  10,
                  4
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
                    Ctr(
                      Bx(
                        mar: [
                          0,
                          0,
                          6,
                          0
                        ],
                        child: Img(
                          'assets/images/cat_electrician.png',
                          w: 64,
                          h: 64,
                          fit: 'contain'
                    ))),
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            13,
                            500,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'Electrician'
                      )])],
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
              )])),
              Bx(
                pad: [
                  14,
                  4,
                  10,
                  4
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
                    Ctr(
                      Bx(
                        mar: [
                          0,
                          0,
                          6,
                          0
                        ],
                        child: Img(
                          'assets/images/cat_plumber.png',
                          w: 64,
                          h: 64,
                          fit: 'contain'
                    ))),
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            13,
                            500,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'Plumber'
                      )])],
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
              )])),
              Bx(
                pad: [
                  14,
                  4,
                  10,
                  4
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
                    Ctr(
                      Bx(
                        mar: [
                          0,
                          0,
                          6,
                          0
                        ],
                        child: Img(
                          'assets/images/cat_acrepair.png',
                          w: 64,
                          h: 64,
                          fit: 'contain'
                    ))),
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            13,
                            500,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'AC Repair'
                      )])],
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
              )])),
              Bx(
                pad: [
                  14,
                  4,
                  10,
                  4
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
                    Ctr(
                      Bx(
                        mar: [
                          0,
                          0,
                          6,
                          0
                        ],
                        child: Img(
                          'assets/images/cat_mechanic.png',
                          w: 64,
                          h: 64,
                          fit: 'contain'
                    ))),
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            13,
                            500,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'Mechanic'
                      )])],
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
              )])),
              Bx(
                pad: [
                  14,
                  4,
                  10,
                  4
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
                    Ctr(
                      Bx(
                        mar: [
                          0,
                          0,
                          6,
                          0
                        ],
                        child: Img(
                          'assets/images/cat_painter.png',
                          w: 64,
                          h: 64,
                          fit: 'contain'
                    ))),
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            13,
                            500,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'Painter'
                      )])],
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
              )])),
              Bx(
                pad: [
                  14,
                  4,
                  10,
                  4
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
                    Ctr(
                      Bx(
                        mar: [
                          0,
                          0,
                          6,
                          0
                        ],
                        child: Img(
                          'assets/images/cat_carpenter.png',
                          w: 64,
                          h: 64,
                          fit: 'contain'
                    ))),
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            13,
                            500,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'Carpenter'
                      )])],
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
              )])),
              Bx(
                pad: [
                  14,
                  4,
                  10,
                  4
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
                    Ctr(
                      Bx(
                        mar: [
                          0,
                          0,
                          6,
                          0
                        ],
                        child: Img(
                          'assets/images/cat_cleaning.png',
                          w: 64,
                          h: 64,
                          fit: 'contain'
                    ))),
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            13,
                            500,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'Cleaning'
                      )])],
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
              )])),
              Bx(
                pad: [
                  14,
                  4,
                  10,
                  4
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
                    Ctr(
                      Bx(
                        mar: [
                          0,
                          0,
                          6,
                          0
                        ],
                        child: Img(
                          'assets/images/cat_tutor.png',
                          w: 64,
                          h: 64,
                          fit: 'contain'
                    ))),
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            13,
                            500,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'Tutor'
                      )])],
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
              )])),
              Bx(
                pad: [
                  14,
                  4,
                  10,
                  4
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
                    Ctr(
                      Bx(
                        mar: [
                          0,
                          0,
                          6,
                          0
                        ],
                        child: Img(
                          'assets/images/cat_tailor.png',
                          w: 64,
                          h: 64,
                          fit: 'contain'
                    ))),
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            13,
                            500,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'Tailor'
                      )])],
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
              )])),
              Bx(
                pad: [
                  14,
                  4,
                  10,
                  4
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
                    Ctr(
                      Bx(
                        mar: [
                          0,
                          0,
                          6,
                          0
                        ],
                        child: Img(
                          'assets/images/cat_cook.png',
                          w: 64,
                          h: 64,
                          fit: 'contain'
                    ))),
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            13,
                            500,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'Cook'
                      )])],
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
              )])),
              Bx(
                pad: [
                  14,
                  4,
                  10,
                  4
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
                    Ctr(
                      Bx(
                        mar: [
                          0,
                          0,
                          6,
                          0
                        ],
                        child: Img(
                          'assets/images/cat_gardener.png',
                          w: 64,
                          h: 64,
                          fit: 'contain'
                    ))),
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            13,
                            500,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'Gardener'
                      )])],
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
              )])),
              Bx(
                pad: [
                  14,
                  4,
                  10,
                  4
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
                    Ctr(
                      Bx(
                        mar: [
                          0,
                          0,
                          6,
                          0
                        ],
                        child: Img(
                          'assets/images/cat_more.png',
                          w: 64,
                          h: 64,
                          fit: 'contain'
                    ))),
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            13,
                            500,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'More'
                      )])],
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
            )]))],
            gap: 10,
            rgap: 10
        )),
        const Spacer(
        ),
        Bx(
          pad: [
            12,
            16,
            16,
            16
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
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"></path></svg>''',
                        w: 20,
                        h: 20
                  ))],
                  gap: 10,
                  ax: 'center',
                  mx: 'center'
              )),
              T(
                'Skip for now',
                13,
                600,
                0xFF0E7C46,
                ta: 'center'
            )],
            gap: 12
    ))]);
  }
}
