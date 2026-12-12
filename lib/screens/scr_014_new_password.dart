// GENERATED from the approved prototype: SCR-014 New Password
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr014NewPassword extends StatelessWidget {
  const Scr014NewPassword({super.key});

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
                    T(
                      'English',
                      13,
                      600,
                      0xFF0A5C35
                    ),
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
        Ctr(
          Bx(
            w: 104,
            h: 104,
            mar: [
              18,
              0,
              0,
              0
            ],
            bg: 0xFFE8F5EE,
            r: [
              999
            ],
            child: Rw(
              [
                Bx(
                  w: 76,
                  h: 76,
                  bg: 0xFFCFE8D9,
                  r: [
                    999
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="38" height="38" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>''',
                          w: 38,
                          h: 38
                    ))],
                    gap: 0,
                    ax: 'center',
                    mx: 'center'
              ))],
              gap: 0,
              ax: 'center',
              mx: 'center'
        ))),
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
                'Set a new password',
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
                  'Choose a password you have not used before.',
                  14,
                  400,
                  0xFF6B7280,
                  h: 1.4,
                  ta: 'center'
        ))])),
        Bx(
          mar: [
            18,
            0,
            0,
            0
        ]),
        Bx(
          h: 52,
          pad: [
            0,
            14,
            0,
            14
          ],
          mar: [
            0,
            20,
            0,
            20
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
                  r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>''',
                  w: 20,
                  h: 20
              )),
              Fx(
                100,
                T(
                  'Password123',
                  14,
                  400,
                  0xFF111827
              )),
              Nf(
                Sv(
                  r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg>''',
                  w: 20,
                  h: 20
            ))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          mar: [
            10,
            20,
            0,
            20
          ],
          child: Cl(
            [
              Rw(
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
                ]))],
                gap: 6,
                ax: 'center'
              ),
              Bx(
                mar: [
                  6,
                  0,
                  0,
                  0
                ],
                child: Rw(
                  [
                    T(
                      'Password strength',
                      12,
                      400,
                      0xFF6B7280
                    ),
                    T(
                      'Strong',
                      12,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
        ))])),
        Bx(
          mar: [
            12,
            20,
            0,
            20
          ],
          child: Cl(
            [
              Rw(
                [
                  Bx(
                    w: 20,
                    h: 20,
                    bg: 0xFF0E7C46,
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
                            r'''<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"/></svg>''',
                            w: 12,
                            h: 12
                      ))],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                  )),
                  T(
                    'At least 8 characters',
                    13,
                    400,
                    0xFF374151
                )],
                gap: 10,
                ax: 'center'
              ),
              Rw(
                [
                  Bx(
                    w: 20,
                    h: 20,
                    bg: 0xFF0E7C46,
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
                            r'''<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"/></svg>''',
                            w: 12,
                            h: 12
                      ))],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                  )),
                  T(
                    'Contains a letter',
                    13,
                    400,
                    0xFF374151
                )],
                gap: 10,
                ax: 'center'
              ),
              Rw(
                [
                  Bx(
                    w: 20,
                    h: 20,
                    bg: 0xFF0E7C46,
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
                            r'''<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"/></svg>''',
                            w: 12,
                            h: 12
                      ))],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                  )),
                  T(
                    'Contains a number',
                    13,
                    400,
                    0xFF374151
                )],
                gap: 10,
                ax: 'center'
            )],
            gap: 8
        )),
        Bx(
          mar: [
            14,
            0,
            0,
            0
        ]),
        Bx(
          h: 52,
          pad: [
            0,
            14,
            0,
            14
          ],
          mar: [
            0,
            20,
            0,
            20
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
                  r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>''',
                  w: 20,
                  h: 20
              )),
              Fx(
                100,
                T(
                  'Confirm password',
                  14,
                  400,
                  0xFF6B7280
              )),
              Nf(
                Sv(
                  r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg>''',
                  w: 20,
                  h: 20
            ))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          pad: [
            16,
            20,
            0,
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
                      'Save password',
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
