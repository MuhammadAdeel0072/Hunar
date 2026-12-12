// GENERATED from the approved prototype: SCR-044 Request Date and Time
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr044RequestDateAndTime extends StatelessWidget {
  const Scr044RequestDateAndTime({super.key});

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
                      'Step 3 of 5 • When',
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
                'When do you need it?',
                19,
                700,
                0xFF1F2937
        )])),
        Bx(
          pad: [
            4,
            4,
            4,
            4
          ],
          mar: [
            14,
            16,
            0,
            16
          ],
          bg: 0xFFEEF1EF,
          r: [
            12
          ],
          child: Rw(
            [
              Fx(
                100,
                Bx(
                  pad: [
                    10,
                    0,
                    10,
                    0
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M13 3L5 14h6l-1 7 8-11h-6z"/></svg>''',
                          w: 16,
                          h: 16
                      )),
                      T(
                        'As soon as possible',
                        13.5,
                        600,
                        0xFF6B7280
                    )],
                    gap: 6,
                    ax: 'center',
                    mx: 'center'
              ))),
              Fx(
                100,
                Bx(
                  pad: [
                    10,
                    0,
                    10,
                    0
                  ],
                  bg: 0xFFFFFFFF,
                  r: [
                    10
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/></svg>''',
                          w: 16,
                          h: 16
                      )),
                      T(
                        'Schedule',
                        13.5,
                        600,
                        0xFF0A5C35
                    )],
                    gap: 6,
                    ax: 'center',
                    mx: 'center'
            )))],
            gap: 0,
            ax: 'stretch'
        )),
        Bx(
          mar: [
            18,
            16,
            10,
            16
          ],
          child: T(
            'Date, December 2026',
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
                    10,
                    0,
                    10,
                    0
                  ],
                  bg: 0xFF0E7C46,
                  r: [
                    14
                  ],
                  child: Cl(
                    [
                      T(
                        'Today',
                        11.5,
                        400,
                        0xFFFFFFFF,
                        ta: 'center'
                      ),
                      Bx(
                        mar: [
                          2,
                          0,
                          0,
                          0
                        ],
                        child: T(
                          '08',
                          18,
                          700,
                          0xFFFFFFFF,
                          ta: 'center'
              ))]))),
              Fx(
                100,
                Bx(
                  pad: [
                    10,
                    0,
                    10,
                    0
                  ],
                  bg: 0xFFFFFFFF,
                  r: [
                    14
                  ],
                  bd: [
                    1,
                    0xFFE5E7EB
                  ],
                  child: Cl(
                    [
                      T(
                        'Wed',
                        11.5,
                        400,
                        0xFF6B7280,
                        ta: 'center'
                      ),
                      Bx(
                        mar: [
                          2,
                          0,
                          0,
                          0
                        ],
                        child: T(
                          '09',
                          18,
                          700,
                          0xFF1F2937,
                          ta: 'center'
              ))]))),
              Fx(
                100,
                Bx(
                  pad: [
                    10,
                    0,
                    10,
                    0
                  ],
                  bg: 0xFFFFFFFF,
                  r: [
                    14
                  ],
                  bd: [
                    1,
                    0xFFE5E7EB
                  ],
                  child: Cl(
                    [
                      T(
                        'Thu',
                        11.5,
                        400,
                        0xFF6B7280,
                        ta: 'center'
                      ),
                      Bx(
                        mar: [
                          2,
                          0,
                          0,
                          0
                        ],
                        child: T(
                          '10',
                          18,
                          700,
                          0xFF1F2937,
                          ta: 'center'
              ))]))),
              Fx(
                100,
                Bx(
                  pad: [
                    10,
                    0,
                    10,
                    0
                  ],
                  bg: 0xFFFFFFFF,
                  r: [
                    14
                  ],
                  bd: [
                    1,
                    0xFFE5E7EB
                  ],
                  child: Cl(
                    [
                      T(
                        'Fri',
                        11.5,
                        400,
                        0xFF6B7280,
                        ta: 'center'
                      ),
                      Bx(
                        mar: [
                          2,
                          0,
                          0,
                          0
                        ],
                        child: T(
                          '11',
                          18,
                          700,
                          0xFF1F2937,
                          ta: 'center'
              ))]))),
              Fx(
                100,
                Bx(
                  pad: [
                    10,
                    0,
                    10,
                    0
                  ],
                  bg: 0xFFFFFFFF,
                  r: [
                    14
                  ],
                  bd: [
                    1,
                    0xFFE5E7EB
                  ],
                  child: Cl(
                    [
                      T(
                        'Sat',
                        11.5,
                        400,
                        0xFF6B7280,
                        ta: 'center'
                      ),
                      Bx(
                        mar: [
                          2,
                          0,
                          0,
                          0
                        ],
                        child: T(
                          '12',
                          18,
                          700,
                          0xFF1F2937,
                          ta: 'center'
            ))])))],
            gap: 8,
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
            'Time slot',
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
            2,
            [
              Bx(
                pad: [
                  14,
                  0,
                  14,
                  0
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
                        r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#9CA3AF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>''',
                        w: 16,
                        h: 16
                    )),
                    T(
                      '9 am to 12 pm',
                      14,
                      600,
                      0xFF374151
                  )],
                  gap: 8,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                pad: [
                  14,
                  0,
                  14,
                  0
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
                        r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#9CA3AF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>''',
                        w: 16,
                        h: 16
                    )),
                    T(
                      '12 pm to 3 pm',
                      14,
                      600,
                      0xFF374151
                  )],
                  gap: 8,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                pad: [
                  14,
                  0,
                  14,
                  0
                ],
                bg: 0xFFE8F5EE,
                r: [
                  14
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>''',
                        w: 16,
                        h: 16
                    )),
                    T(
                      '3 pm to 6 pm',
                      14,
                      600,
                      0xFF0A5C35
                  )],
                  gap: 8,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                pad: [
                  14,
                  0,
                  14,
                  0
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
                        r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#9CA3AF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>''',
                        w: 16,
                        h: 16
                    )),
                    T(
                      '6 pm to 9 pm',
                      14,
                      600,
                      0xFF374151
                  )],
                  gap: 8,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 10,
            rgap: 10
        )),
        Bx(
          mar: [
            14,
            16,
            0,
            16
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/></svg>''',
                  w: 16,
                  h: 16
              )),
              T(
                'All times are in Pakistan Standard Time (PKT). Reminders are sent 24 hours and 1 hour before.',
                12,
                400,
                0xFF6B7280
            )],
            gap: 8,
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
