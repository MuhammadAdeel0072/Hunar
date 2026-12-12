// GENERATED from the approved prototype: SCR-077 Media Preview
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr077MediaPreview extends StatelessWidget {
  const Scr077MediaPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0B0F0D,
      children: [
        Fx(
          100,
          Bx(
            bg: 0xFF0B0F0D,
            child: Cl(
              [
                Bx(
                  pad: [
                    18,
                    16,
                    18,
                    16
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>''',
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
                                    null,
                                    700,
                                    null
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Ali Raza'
                              )])],
                              14,
                              400,
                              0xFFFFFFFF
                            ),
                            T(
                              'Today, 10:42',
                              12,
                              400,
                              0xFF9CA3AF
                      )])),
                      Nf(
                        Sv(
                          r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/></svg>''',
                          w: 22,
                          h: 22
                    ))],
                    gap: 12,
                    ax: 'center'
                )),
                Fx(
                  100,
                  Bx(
                    mar: [
                      0,
                      8,
                      0,
                      8
                    ],
                    grad: [
                      135,
                      0xFF3C5148,
                      0xFF26352E
                    ],
                    r: [
                      12
                    ],
                    child: Rw(
                      [
                        T(
                          'Photo of the fan',
                          13,
                          400,
                          0xFF9CA3AF
                      )],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                ))),
                Bx(
                  pad: [
                    14,
                    20,
                    4,
                    20
                  ],
                  child: T(
                    'Is this the same fan?',
                    14,
                    400,
                    0xFFFFFFFF
                )),
                Bx(
                  pad: [
                    14,
                    8,
                    26,
                    8
                  ],
                  child: Rw(
                    [
                      Cl(
                        [
                          Sv(
                            r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 4v11M7 11l5 5 5-5M5 20h14"/></svg>''',
                            w: 24,
                            h: 24
                          ),
                          Bx(
                            mar: [
                              4,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'Save',
                              11,
                              400,
                              0xFFD1D5DB,
                              ta: 'center'
                      ))]),
                      Cl(
                        [
                          Sv(
                            r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="18" cy="5" r="2.5"/><circle cx="6" cy="12" r="2.5"/><circle cx="18" cy="19" r="2.5"/><path d="M8.2 10.8l7.6-4.6M8.2 13.2l7.6 4.6"/></svg>''',
                            w: 24,
                            h: 24
                          ),
                          Bx(
                            mar: [
                              4,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'Share',
                              11,
                              400,
                              0xFFD1D5DB,
                              ta: 'center'
                      ))]),
                      Cl(
                        [
                          Sv(
                            r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l6 6-6 6M21 11H9a6 6 0 0 0-6 6v2"/></svg>''',
                            w: 24,
                            h: 24
                          ),
                          Bx(
                            mar: [
                              4,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'Forward',
                              11,
                              400,
                              0xFFD1D5DB,
                              ta: 'center'
                      ))]),
                      Cl(
                        [
                          Sv(
                            r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13"/></svg>''',
                            w: 24,
                            h: 24
                          ),
                          Bx(
                            mar: [
                              4,
                              0,
                              0,
                              0
                            ],
                            child: T(
                              'Delete',
                              11,
                              400,
                              0xFFD1D5DB,
                              ta: 'center'
                    ))])],
                    gap: 10,
                    ax: 'center',
                    mx: 'around'
              ))],
              gap: 0
    )))]);
  }
}
