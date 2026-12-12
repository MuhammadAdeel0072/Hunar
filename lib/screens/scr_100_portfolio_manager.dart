// GENERATED from the approved prototype: SCR-100 Portfolio Manager
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr100PortfolioManager extends StatelessWidget {
  const Scr100PortfolioManager({super.key});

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
                              text: 'Portfolio'
                      )])],
                      14,
                      400,
                      0xFFFFFFFF
                    ),
                    T(
                      'Show your best work',
                      12,
                      400,
                      0xFFCFE8D9
            )]))],
            gap: 10,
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
                    Rw(
                      [
                        T(
                          'Photos',
                          12,
                          400,
                          0xFF6B7280
                        ),
                        T(
                          '6 of 10',
                          12,
                          700,
                          0xFF1F2937
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      h: 6,
                      mar: [
                        6,
                        0,
                        0,
                        0
                      ],
                      bg: 0xFFE5E7EB,
                      r: [
                        3
                      ],
                      child: Cl(
                        [
                          Bx(
                            wf: 0.6,
                            h: 6,
                            bg: 0xFF0E7C46,
                            r: [
                              3
              ])]))])),
              Fx(
                100,
                Cl(
                  [
                    Rw(
                      [
                        T(
                          'Videos',
                          12,
                          400,
                          0xFF6B7280
                        ),
                        T(
                          '1 of 3',
                          12,
                          700,
                          0xFF1F2937
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      h: 6,
                      mar: [
                        6,
                        0,
                        0,
                        0
                      ],
                      bg: 0xFFE5E7EB,
                      r: [
                        3
                      ],
                      child: Cl(
                        [
                          Bx(
                            wf: 0.33,
                            h: 6,
                            bg: 0xFF0E7C46,
                            r: [
                              3
            ])]))]))],
            gap: 16,
            ax: 'center'
        )),
        Bx(
          pad: [
            14,
            16,
            0,
            16
          ],
          child: Gd(
            3,
            [
              Bx(
                h: 104,
                grad: [
                  135,
                  0xFFC9D6CE,
                  0xFF9FB8A9
                ],
                r: [
                  14
                ],
                child: St(
                  [
                    Ps(
                      Bx(
                        pad: [
                          2,
                          8,
                          2,
                          8
                        ],
                        bg: 0xFF0E7C46,
                        r: [
                          8
                        ],
                        child: T(
                          'Cover',
                          10,
                          700,
                          0xFFFFFFFF
                      )),
                      l: 6,
                      b: 6
                    ),
                    Ps(
                      Bx(
                        w: 22,
                        h: 22,
                        bg: 0x8C000000,
                        r: [
                          999
                        ],
                        child: Rw(
                          [
                            Nf(
                              Sv(
                                r'''<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>''',
                                w: 13,
                                h: 13
                          ))],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                      )),
                      t: 6,
                      r: 6,
                      w: 22,
                      h: 22
              )])),
              Bx(
                h: 104,
                grad: [
                  135,
                  0xFFB8CBBF,
                  0xFF8FA99A
                ],
                r: [
                  14
                ],
                child: St(
                  [
                    Ps(
                      Bx(
                        w: 22,
                        h: 22,
                        bg: 0x8C000000,
                        r: [
                          999
                        ],
                        child: Rw(
                          [
                            Nf(
                              Sv(
                                r'''<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>''',
                                w: 13,
                                h: 13
                          ))],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                      )),
                      t: 6,
                      r: 6,
                      w: 22,
                      h: 22
              )])),
              Bx(
                h: 104,
                grad: [
                  135,
                  0xFFD3DFD8,
                  0xFFA9BFB1
                ],
                r: [
                  14
                ],
                child: St(
                  [
                    Ps(
                      Bx(
                        w: 22,
                        h: 22,
                        bg: 0x8C000000,
                        r: [
                          999
                        ],
                        child: Rw(
                          [
                            Nf(
                              Sv(
                                r'''<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>''',
                                w: 13,
                                h: 13
                          ))],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                      )),
                      t: 6,
                      r: 6,
                      w: 22,
                      h: 22
              )])),
              Bx(
                h: 104,
                grad: [
                  135,
                  0xFF9FB8A9,
                  0xFF6F8F7D
                ],
                r: [
                  14
                ],
                child: St(
                  [
                    Ps(
                      Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="28" height="28" viewBox="0 0 24 24" fill="#fff" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>''',
                              w: 28,
                              h: 28
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                      ),
                      l: 0,
                      t: 0,
                      r: 0,
                      b: 0
                    ),
                    Ps(
                      T(
                        '0:32',
                        11,
                        600,
                        0xFFFFFFFF
                      ),
                      l: 6,
                      b: 6
                    ),
                    Ps(
                      Bx(
                        w: 22,
                        h: 22,
                        bg: 0x8C000000,
                        r: [
                          999
                        ],
                        child: Rw(
                          [
                            Nf(
                              Sv(
                                r'''<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>''',
                                w: 13,
                                h: 13
                          ))],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                      )),
                      t: 6,
                      r: 6,
                      w: 22,
                      h: 22
              )])),
              Bx(
                h: 104,
                grad: [
                  135,
                  0xFFC9D6CE,
                  0xFFB1C5B8
                ],
                r: [
                  14
                ],
                child: St(
                  [
                    Ps(
                      Bx(
                        w: 22,
                        h: 22,
                        bg: 0x8C000000,
                        r: [
                          999
                        ],
                        child: Rw(
                          [
                            Nf(
                              Sv(
                                r'''<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>''',
                                w: 13,
                                h: 13
                          ))],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                      )),
                      t: 6,
                      r: 6,
                      w: 22,
                      h: 22
              )])),
              Bx(
                h: 104,
                r: [
                  14
                ],
                bd: [
                  1.5,
                  0xFF9CA3AF
                ],
                dash: true,
                child: Cl(
                  [
                    Sv(
                      r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>''',
                      w: 24,
                      h: 24
                    ),
                    T(
                      'Add',
                      12.5,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 4,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 10,
            rgap: 10
        )),
        Bx(
          pad: [
            10,
            12,
            10,
            12
          ],
          mar: [
            14,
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
                  r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 18h6M10 21h4M12 3a6 6 0 0 0-4 10.5c.7.7 1 1.5 1 2.5h6c0-1 .3-1.8 1-2.5A6 6 0 0 0 12 3z"/></svg>''',
                  w: 18,
                  h: 18
              )),
              T(
                'Clear before and after photos bring more requests.',
                12.5,
                400,
                0xFF0A5C35,
                h: 1.4
            )],
            gap: 10,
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
                      'Upload photos or videos',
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
