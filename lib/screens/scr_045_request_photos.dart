// GENERATED from the approved prototype: SCR-045 Request Photos
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr045RequestPhotos extends StatelessWidget {
  const Scr045RequestPhotos({super.key});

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
                      'Step 1 of 5 • Photos and voice',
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
            16,
            16,
            0,
            16
          ],
          child: Cl(
            [
              T(
                'Show the problem',
                19,
                700,
                0xFF1F2937
              ),
              Bx(
                mar: [
                  2,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Photos and a voice note help workers quote better',
                  13,
                  400,
                  0xFF6B7280
        ))])),
        Bx(
          mar: [
            18,
            16,
            10,
            16
          ],
          child: Rt(
            [
              TextSpan(
                text: 'Photos '
              ),
              TextSpan(
                style: ts(
                  12,
                  500,
                  0xFF6B7280
                ),
                children: [
                  TextSpan(
                    text: '(2 of 5)'
            )])],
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
                        w: 24,
                        h: 24,
                        bg: 0x8C000000,
                        r: [
                          999
                        ],
                        child: Rw(
                          [
                            Nf(
                              Sv(
                                r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>''',
                                w: 14,
                                h: 14
                          ))],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                      )),
                      t: 6,
                      r: 6,
                      w: 24,
                      h: 24
              )])),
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
                        w: 24,
                        h: 24,
                        bg: 0x8C000000,
                        r: [
                          999
                        ],
                        child: Rw(
                          [
                            Nf(
                              Sv(
                                r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>''',
                                w: 14,
                                h: 14
                          ))],
                          gap: 0,
                          ax: 'center',
                          mx: 'center'
                      )),
                      t: 6,
                      r: 6,
                      w: 24,
                      h: 24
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
                      r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 8h4l2-3h6l2 3h4v11H3z"/><circle cx="12" cy="13" r="3.5"/></svg>''',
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
          mar: [
            20,
            16,
            10,
            16
          ],
          child: Rt(
            [
              TextSpan(
                text: 'Voice note '
              ),
              TextSpan(
                style: ts(
                  12,
                  500,
                  0xFF6B7280
                ),
                children: [
                  TextSpan(
                    text: '(up to 1 minute)'
            )])],
            13.5,
            700,
            0xFF1F2937
        )),
        Bx(
          pad: [
            12,
            14,
            12,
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
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              Bx(
                w: 42,
                h: 42,
                bg: 0xFF0E7C46,
                r: [
                  999
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="#fff" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M8 5l11 7-11 7z"/></svg>''',
                        w: 18,
                        h: 18
                  ))],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Bx(
                  h: 30,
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
                    ])],
                    gap: 2,
                    ax: 'center'
              ))),
              T(
                '0:12',
                12,
                400,
                0xFF6B7280
              ),
              Nf(
                Sv(
                  r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#D93025" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13"/></svg>''',
                  w: 20,
                  h: 20
            ))],
            gap: 12,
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
            14,
            16,
            0,
            16
          ],
          bg: 0xFFFFFFFF,
          r: [
            14
          ],
          bd: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="3" width="6" height="12" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/></svg>''',
                  w: 20,
                  h: 20
              )),
              T(
                'Record a new voice note',
                14,
                600,
                0xFF0E7C46
            )],
            gap: 10,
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
