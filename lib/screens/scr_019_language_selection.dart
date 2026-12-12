// GENERATED from the approved prototype: SCR-019 Language Selection
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr019LanguageSelection extends StatelessWidget {
  const Scr019LanguageSelection({super.key});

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
                      r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg>''',
                      w: 24,
                      h: 24
              )])),
              Cl(
                [
                  Sv(
                    r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14.7 6.3a4 4 0 0 0-5 5L3 18l3 3 6.7-6.7a4 4 0 0 0 5-5l-2.5 2.5-2.2-.7-.7-2.2z"/></svg>''',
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
                    Nf(
                      Sv(
                        r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9l6 6 6-6"/></svg>''',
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
            14,
            28,
            0,
            28
          ],
          child: Cl(
            [
              T(
                'Choose your language',
                24,
                700,
                0xFF0A5C35,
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
                  'You can change it later in Settings.',
                  14,
                  400,
                  0xFF6B7280,
                  h: 1.4,
                  ta: 'center'
        ))])),
        Bx(
          pad: [
            16,
            16,
            16,
            16
          ],
          mar: [
            12,
            20,
            0,
            20
          ],
          bg: 0xFFE8F5EE,
          r: [
            18
          ],
          bd: [
            2,
            0xFF0E7C46
          ],
          child: Cl(
            [
              Rw(
                [
                  Fx(
                    100,
                    Cl(
                      [
                        T(
                          'English',
                          20,
                          700,
                          0xFF1F2937
                        ),
                        T(
                          'Left to right',
                          12,
                          400,
                          0xFF6B7280
                  )])),
                  Bx(
                    w: 24,
                    h: 24,
                    r: [
                      999
                    ],
                    bd: [
                      2,
                      0xFF0E7C46
                    ],
                    child: Rw(
                      [
                        Bx(
                          w: 12,
                          h: 12,
                          bg: 0xFF0E7C46,
                          r: [
                            999
                      ])],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                ))],
                gap: 12,
                ax: 'center'
              ),
              Bx(
                pad: [
                  10,
                  0,
                  0,
                  0
                ],
                mar: [
                  10,
                  0,
                  0,
                  0
                ],
                bdT: [
                  1,
                  0xFFCFE8D9
                ],
                child: T(
                  'Find trusted skilled professionals near you',
                  14,
                  400,
                  0xFF374151
        ))])),
        Bx(
          pad: [
            16,
            16,
            16,
            16
          ],
          mar: [
            12,
            20,
            0,
            20
          ],
          bg: 0xFFFFFFFF,
          r: [
            18
          ],
          bd: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              Rw(
                [
                  Fx(
                    100,
                    Cl(
                      [
                        T(
                          'اردو',
                          20,
                          700,
                          0xFF1F2937
                        ),
                        T(
                          'Right to left',
                          12,
                          400,
                          0xFF6B7280
                  )])),
                  Bx(
                    w: 24,
                    h: 24,
                    r: [
                      999
                    ],
                    bd: [
                      2,
                      0xFF9CA3AF
                    ],
                    child: Rw(
                      [
                      ],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                ))],
                gap: 12,
                ax: 'center'
              ),
              Bx(
                pad: [
                  10,
                  0,
                  0,
                  0
                ],
                mar: [
                  10,
                  0,
                  0,
                  0
                ],
                bdT: [
                  1,
                  0xFFF0F1F3
                ],
                child: T(
                  'اپنے قریب قابل اعتماد ہنرمند تلاش کریں',
                  14,
                  400,
                  0xFF374151,
                  h: 1.9,
                  ta: 'right',
                  rtl: true
        ))])),
        const Spacer(
        ),
        Bx(
          pad: [
            0,
            20,
            22,
            20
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
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
    ))]))]);
  }
}
