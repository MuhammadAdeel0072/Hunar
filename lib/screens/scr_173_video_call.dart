// GENERATED from the approved prototype: SCR-173 Video Call
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr173VideoCall extends StatelessWidget {
  const Scr173VideoCall({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF1B4D38,
      children: [
        Fx(
          100,
          Bx(
            grad: [
              180,
              0xFF1B4D38,
              0xFF0A2A1C
            ],
            child: St(
              [
                Cl(
                  [
                    Sv(
                      r'''<svg width="100%" height="100%" viewBox="0 0 390 844" preserveAspectRatio="xMidYMid slice" style="position:absolute;inset:0" aria-hidden="true"><circle cx="195" cy="330" r="64" fill="#2F6F4E"></circle><path d="M60 700c0-120 60-190 135-190s135 70 135 190z" fill="#2F6F4E"></path></svg>'''
                )]),
                Ps(
                  Bx(
                    pad: [
                      22,
                      20,
                      22,
                      20
                    ],
                    grad: [
                      180,
                      0x73000000
                    ],
                    child: Rw(
                      [
                        Rw(
                          [
                            Nf(
                              Sv(
                                r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9l6 6 6-6"></path></svg>''',
                                w: 26,
                                h: 26
                            )),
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
                                          text: 'Ali Raza'
                                  )])],
                                  14,
                                  400,
                                  0xFFFFFFFF
                                ),
                                T(
                                  '05:31 • Encrypted',
                                  12,
                                  400,
                                  0xFFCFE8D9
                          )])],
                          gap: 10,
                          ax: 'center'
                        ),
                        Bx(
                          h: 12,
                          child: Rw(
                            [
                              Bx(
                                w: 3,
                                h: 4,
                                bg: 0xFF8FD0A9
                              ),
                              Bx(
                                w: 3,
                                h: 7,
                                bg: 0xFF8FD0A9
                              ),
                              Bx(
                                w: 3,
                                h: 10,
                                bg: 0xFF8FD0A9
                              ),
                              Bx(
                                w: 3,
                                h: 12,
                                bg: 0x4CFFFFFF
                            )],
                            gap: 2,
                            ax: 'end'
                      ))],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                  )),
                  l: 0,
                  t: 0,
                  r: 0
                ),
                Ps(
                  Bx(
                    w: 96,
                    h: 132,
                    bg: 0xFF0E7C46,
                    r: [
                      14
                    ],
                    bd: [
                      2,
                      0xFFFFFFFF
                    ],
                    child: Rw(
                      [
                        T(
                          'You',
                          14,
                          600,
                          0xFFFFFFFF
                      )],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                  )),
                  t: 84,
                  r: 16,
                  w: 96,
                  h: 132
                ),
                Ps(
                  Bx(
                    pad: [
                      24,
                      16,
                      36,
                      16
                    ],
                    grad: [
                      0,
                      0x8C000000
                    ],
                    child: Cl(
                      [
                        Rw(
                          [
                            Bx(
                              w: 76,
                              child: Cl(
                                [
                                  Ctr(
                                    Bx(
                                      w: 56,
                                      h: 56,
                                      mar: [
                                        0,
                                        0,
                                        6,
                                        0
                                      ],
                                      bg: 0x24FFFFFF,
                                      r: [
                                        999
                                      ],
                                      child: Rw(
                                        [
                                          Nf(
                                            Sv(
                                              r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 8V5h3M20 16v3h-3M5 8a8 8 0 0 1 14-1M19 16a8 8 0 0 1-14 1"></path></svg>''',
                                              w: 22,
                                              h: 22
                                        ))],
                                        gap: 0,
                                        ax: 'center',
                                        mx: 'center'
                                  ))),
                                  T(
                                    'Flip',
                                    12,
                                    400,
                                    0xFFE3F1E8,
                                    ta: 'center'
                            )])),
                            Bx(
                              w: 76,
                              child: Cl(
                                [
                                  Ctr(
                                    Bx(
                                      w: 56,
                                      h: 56,
                                      mar: [
                                        0,
                                        0,
                                        6,
                                        0
                                      ],
                                      bg: 0xFFFFFFFF,
                                      r: [
                                        999
                                      ],
                                      child: Rw(
                                        [
                                          Nf(
                                            Sv(
                                              r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0A3D26" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="6" width="13" height="12" rx="2"></rect><path d="M16 10l5-3v10l-5-3z"></path></svg>''',
                                              w: 22,
                                              h: 22
                                        ))],
                                        gap: 0,
                                        ax: 'center',
                                        mx: 'center'
                                  ))),
                                  T(
                                    'Camera',
                                    12,
                                    400,
                                    0xFFE3F1E8,
                                    ta: 'center'
                            )])),
                            Bx(
                              w: 76,
                              child: Cl(
                                [
                                  Ctr(
                                    Bx(
                                      w: 56,
                                      h: 56,
                                      mar: [
                                        0,
                                        0,
                                        6,
                                        0
                                      ],
                                      bg: 0x24FFFFFF,
                                      r: [
                                        999
                                      ],
                                      child: Rw(
                                        [
                                          Nf(
                                            Sv(
                                              r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="3" width="6" height="12" rx="3"></rect><path d="M5 11a7 7 0 0 0 14 0M12 18v3"></path></svg>''',
                                              w: 22,
                                              h: 22
                                        ))],
                                        gap: 0,
                                        ax: 'center',
                                        mx: 'center'
                                  ))),
                                  T(
                                    'Mute',
                                    12,
                                    400,
                                    0xFFE3F1E8,
                                    ta: 'center'
                            )])),
                            Bx(
                              w: 76,
                              child: Cl(
                                [
                                  Ctr(
                                    Bx(
                                      w: 56,
                                      h: 56,
                                      mar: [
                                        0,
                                        0,
                                        6,
                                        0
                                      ],
                                      bg: 0x24FFFFFF,
                                      r: [
                                        999
                                      ],
                                      child: Rw(
                                        [
                                          Nf(
                                            Sv(
                                              r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 9v6h4l5 4V5L8 9z"></path><path d="M16 9a4 4 0 0 1 0 6M18.5 6.5a8 8 0 0 1 0 11"></path></svg>''',
                                              w: 22,
                                              h: 22
                                        ))],
                                        gap: 0,
                                        ax: 'center',
                                        mx: 'center'
                                  ))),
                                  T(
                                    'Speaker',
                                    12,
                                    400,
                                    0xFFE3F1E8,
                                    ta: 'center'
                          )]))],
                          gap: 10,
                          mx: 'around'
                        ),
                        Bx(
                          mar: [
                            20,
                            0,
                            0,
                            0
                          ],
                          child: Cl(
                            [
                              Ctr(
                                Bx(
                                  w: 64,
                                  h: 64,
                                  bg: 0xFFD93025,
                                  r: [
                                    999
                                  ],
                                  child: Rw(
                                    [
                                      Rot(
                                        135,
                                        Rw(
                                          [
                                            Nf(
                                              Sv(
                                                r'''<svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z"></path></svg>''',
                                                w: 30,
                                                h: 30
                                          ))],
                                          gap: 0,
                                          ax: 'stretch'
                                    ))],
                                    gap: 0,
                                    ax: 'center',
                                    mx: 'center'
                  )))]))])),
                  l: 0,
                  r: 0,
                  b: 0
              )],
              clip: true
    )))]);
  }
}
