// GENERATED from the approved prototype: SCR-042 Create Request
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr042CreateRequest extends StatelessWidget {
  const Scr042CreateRequest({super.key});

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
                      'Step 1 of 5 • Details',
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
          mar: [
            16,
            16,
            8,
            16
          ],
          child: Rt(
            [
              TextSpan(
                text: 'Service '
              ),
              TextSpan(
                style: ts(
                  null,
                  null,
                  0xFFD93025
                ),
                children: [
                  TextSpan(
                    text: '*'
            )])],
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
                      'Negotiable price • guide Rs. 300 to Rs. 800',
                      12,
                      400,
                      0xFF6B7280
              )])),
              Rw(
                [
                  T(
                    'Change',
                    13,
                    600,
                    0xFF0E7C46
                  ),
                  Nf(
                    Sv(
                      r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9l6 6 6-6"/></svg>''',
                      w: 16,
                      h: 16
                ))],
                gap: 2,
                ax: 'center'
            )],
            gap: 12,
            ax: 'center'
        )),
        Bx(
          mar: [
            16,
            16,
            8,
            16
          ],
          child: Rt(
            [
              TextSpan(
                text: 'What do you need? '
              ),
              TextSpan(
                style: ts(
                  null,
                  null,
                  0xFFD93025
                ),
                children: [
                  TextSpan(
                    text: '*'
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
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFD1D5DB
                ],
                child: T(
                  'Wiring',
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
                  'Breaker',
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
                  'UPS and generator',
                  13,
                  600,
                  0xFF374151
            ))],
            gap: 8,
            rgap: 8
        )),
        Bx(
          mar: [
            16,
            16,
            8,
            16
          ],
          child: Rt(
            [
              TextSpan(
                text: 'Describe the problem '
              ),
              TextSpan(
                style: ts(
                  null,
                  null,
                  0xFFD93025
                ),
                children: [
                  TextSpan(
                    text: '*'
            )])],
            13.5,
            700,
            0xFF1F2937
        )),
        Bx(
          h: 104,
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
            14
          ],
          bd: [
            1.5,
            0xFFD1D5DB
          ],
          child: St(
            [
              Cl(
                [
                  T(
                    'Ceiling fan makes a loud noise and runs slowly at night.',
                    14.5,
                    400,
                    0xFF111827,
                    h: 1.45
              )]),
              Ps(
                T(
                  '57 / 500',
                  11,
                  400,
                  0xFF9CA3AF
                ),
                r: 12,
                b: 8
        )])),
        Bx(
          mar: [
            8,
            16,
            0,
            16
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/></svg>''',
                  w: 14,
                  h: 14
              )),
              T(
                'Mention brand, size and when it started. Clear details bring better offers.',
                12,
                400,
                0xFF6B7280
            )],
            gap: 6,
            ax: 'center'
        )),
        Bx(
          mar: [
            16,
            16,
            8,
            16
          ],
          child: T(
            'Add photos or a voice note',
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
              Fx(
                100,
                Bx(
                  pad: [
                    12,
                    12,
                    12,
                    12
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
                          r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 8h4l2-3h6l2 3h4v11H3z"/><circle cx="12" cy="13" r="3.5"/></svg>''',
                          w: 22,
                          h: 22
                      )),
                      Cl(
                        [
                          T(
                            'Add photos',
                            13,
                            600,
                            0xFF1F2937
                          ),
                          T(
                            '0 of 5',
                            12,
                            400,
                            0xFF6B7280
                    )])],
                    gap: 10,
                    ax: 'center'
              ))),
              Fx(
                100,
                Bx(
                  pad: [
                    12,
                    12,
                    12,
                    12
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
                          r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="3" width="6" height="12" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/></svg>''',
                          w: 22,
                          h: 22
                      )),
                      Cl(
                        [
                          T(
                            'Voice note',
                            13,
                            600,
                            0xFF1F2937
                          ),
                          T(
                            'Up to 1 min',
                            12,
                            400,
                            0xFF6B7280
                    )])],
                    gap: 10,
                    ax: 'center'
            )))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          pad: [
            10,
            14,
            10,
            14
          ],
          mar: [
            14,
            16,
            0,
            16
          ],
          bg: 0xFFF4F7F5,
          r: [
            14
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 21s-7-6-7-11a7 7 0 0 1 14 0c0 5-7 11-7 11z"/><circle cx="12" cy="10" r="2.5"/></svg>''',
                  w: 22,
                  h: 22
              )),
              Fx(
                100,
                Cl(
                  [
                    T(
                      'Job location',
                      12,
                      400,
                      0xFF6B7280
                    ),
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
                              text: 'Block R, Johar Town, Lahore'
                      )])],
                      14,
                      400,
                      0xFF1F2937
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
