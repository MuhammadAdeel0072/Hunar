// GENERATED from the approved prototype: SCR-079 Voice Note
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr079VoiceNote extends StatelessWidget {
  const Scr079VoiceNote({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFE9F1EB,
      children: [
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
                          'Please send me a voice note about the problem.',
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
                            '10:40',
                            10.5,
                            400,
                            0xFF6B7280,
                            ta: 'right'
              ))])))],
              gap: 8
        ))),
        Bx(
          pad: [
            14,
            16,
            20,
            16
          ],
          bg: 0xFFFFFFFF,
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              Rw(
                [
                  Bx(
                    w: 10,
                    h: 10,
                    bg: 0xFFD93025,
                    r: [
                      999
                  ]),
                  T(
                    '0:08',
                    14,
                    700,
                    0xFFD93025
                  ),
                  Fx(
                    100,
                    Bx(
                      h: 32,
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
                            h: 22,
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
                            h: 26,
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
                            h: 24,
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
                            h: 8,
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
                            h: 12,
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
                        ])],
                        gap: 2,
                        ax: 'center',
                        mx: 'center'
                )))],
                gap: 10,
                ax: 'center'
              ),
              Bx(
                mar: [
                  14,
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
                            r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#D93025" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13"/></svg>''',
                            w: 20,
                            h: 20
                        )),
                        T(
                          'Slide left to cancel',
                          13,
                          400,
                          0xFF6B7280
                      )],
                      gap: 8,
                      ax: 'center'
                    ),
                    Bx(
                      w: 60,
                      h: 60,
                      bg: 0xFF0E7C46,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="3" width="6" height="12" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/></svg>''',
                              w: 26,
                              h: 26
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                  ))],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
    ))]))]);
  }
}
