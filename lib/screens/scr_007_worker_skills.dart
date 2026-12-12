// GENERATED from the approved prototype: SCR-007 Worker Skills
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr007WorkerSkills extends StatelessWidget {
  const Scr007WorkerSkills({super.key});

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
                      'Register as Worker',
                      20,
                      700,
                      0xFF0A5C35
                    ),
                    T(
                      'Step 2 of 5 • Skills',
                      12,
                      400,
                      0xFF6B7280
            )]))],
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
                  bg: 0xFFE5E7EB,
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
          mar: [
            18,
            16,
            10,
            16
          ],
          child: T(
            'Main trade',
            13.5,
            700,
            0xFF1F2937
        )),
        Bx(
          pad: [
            10,
            14,
            10,
            14
          ],
          mar: [
            0,
            16,
            0,
            16
          ],
          bg: 0xFFFFFFFF,
          r: [
            16
          ],
          bd: [
            1.5,
            0xFF0E7C46
          ],
          child: Rw(
            [
              Nf(
                Img(
                  'assets/images/cat_electrician.png',
                  w: 52,
                  h: 52,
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
                            16,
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
                      'Your main trade',
                      12,
                      400,
                      0xFF6B7280
              )])),
              T(
                'Change',
                13,
                600,
                0xFF0E7C46
            )],
            gap: 12,
            ax: 'center'
        )),
        Bx(
          mar: [
            18,
            16,
            10,
            16
          ],
          child: T(
            'Other skills you offer',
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
          child: Wp(
            [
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
                  'Wiring',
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
                bg: 0xFF0E7C46,
                r: [
                  18
                ],
                child: T(
                  'Fan repair',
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
                bg: 0xFF0E7C46,
                r: [
                  18
                ],
                child: T(
                  'Breaker repair',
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
                  'UPS and generator',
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
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFD1D5DB
                ],
                child: T(
                  'Solar',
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
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFD1D5DB
                ],
                child: T(
                  'CCTV',
                  13,
                  600,
                  0xFF374151
            ))],
            gap: 8,
            rgap: 8
        )),
        Bx(
          mar: [
            18,
            16,
            10,
            16
          ],
          child: T(
            'Years of experience',
            13.5,
            700,
            0xFF1F2937
        )),
        Bx(
          mar: [
            4,
            0,
            0,
            0
          ],
          child: Rw(
            [
              Bx(
                w: 46,
                h: 46,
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
                        r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14"/></svg>''',
                        w: 22,
                        h: 22
                  ))],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Cl(
                [
                  T(
                    '8',
                    34,
                    700,
                    0xFF0E7C46,
                    h: 1,
                    ta: 'center'
                  ),
                  T(
                    'years',
                    12,
                    400,
                    0xFF6B7280,
                    ta: 'center'
              )]),
              Bx(
                w: 46,
                h: 46,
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
                        r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>''',
                        w: 22,
                        h: 22
                  ))],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 24,
            ax: 'center',
            mx: 'center'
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
