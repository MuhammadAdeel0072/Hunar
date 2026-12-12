// GENERATED from the approved prototype: SCR-149 Support Tickets (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr149SupportTicketsAdmin extends StatelessWidget {
  const Scr149SupportTicketsAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0A5C35,
      children: [
        Bx(
          pad: [
            16,
            16,
            14,
            16
          ],
          bg: 0xFF0A5C35,
          child: Cl(
            [
              T(
                'Support',
                21,
                700,
                0xFFFFFFFF
              ),
              Bx(
                mar: [
                  10,
                  0,
                  0,
                  0
                ],
                child: Rw(
                  [
                    Bx(
                      pad: [
                        5,
                        10,
                        5,
                        10
                      ],
                      bg: 0x24FFFFFF,
                      r: [
                        14
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M8.5 12l2.5 2.5 4.5-5"/></svg>''',
                              w: 14,
                              h: 14
                          )),
                          T(
                            'Support Agent',
                            12,
                            400,
                            0xFFFFFFFF
                        )],
                        gap: 6,
                        ax: 'center'
                    )),
                    Bx(
                      pad: [
                        5,
                        10,
                        5,
                        10
                      ],
                      bg: 0x24FFFFFF,
                      r: [
                        14
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>''',
                              w: 14,
                              h: 14
                          )),
                          T(
                            '28:40',
                            12,
                            400,
                            0xFFFFFFFF
                        )],
                        gap: 6,
                        ax: 'center'
                  ))],
                  gap: 8,
                  ax: 'center'
        ))])),
        Bx(
          pad: [
            4,
            4,
            4,
            4
          ],
          mar: [
            12,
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
                    9,
                    0,
                    9,
                    0
                  ],
                  bg: 0xFFFFFFFF,
                  r: [
                    10
                  ],
                  child: T(
                    'Open 6',
                    12.5,
                    600,
                    0xFF0A5C35,
                    ta: 'center'
              ))),
              Fx(
                100,
                Bx(
                  pad: [
                    9,
                    0,
                    9,
                    0
                  ],
                  r: [
                    10
                  ],
                  child: T(
                    'Mine',
                    12.5,
                    600,
                    0xFF6B7280,
                    ta: 'center'
              ))),
              Fx(
                100,
                Bx(
                  pad: [
                    9,
                    0,
                    9,
                    0
                  ],
                  r: [
                    10
                  ],
                  child: T(
                    'Closed',
                    12.5,
                    600,
                    0xFF6B7280,
                    ta: 'center'
            )))],
            gap: 4,
            ax: 'stretch'
        )),
        Bx(
          pad: [
            12,
            14,
            12,
            14
          ],
          mar: [
            10,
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
          child: Cl(
            [
              Rw(
                [
                  T(
                    'Worker did not arrive',
                    14.5,
                    700,
                    0xFF1F2937
                  ),
                  Bx(
                    pad: [
                      3,
                      9,
                      3,
                      9
                    ],
                    bg: 0xFFFDE7E5,
                    r: [
                      10
                    ],
                    child: T(
                      'SLA 1h left',
                      11,
                      700,
                      0xFFB3261E
                ))],
                gap: 10,
                ax: 'center',
                mx: 'between'
              ),
              Bx(
                mar: [
                  4,
                  0,
                  0,
                  0
                ],
                child: T(
                  'No-show report • Ali Raza and Sana Malik',
                  12,
                  400,
                  0xFF6B7280
        ))])),
        Bx(
          pad: [
            12,
            14,
            12,
            14
          ],
          mar: [
            10,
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
          child: Cl(
            [
              Rw(
                [
                  T(
                    'Payment dispute',
                    14.5,
                    700,
                    0xFF1F2937
                  ),
                  Bx(
                    pad: [
                      3,
                      9,
                      3,
                      9
                    ],
                    bg: 0xFFFFF3D6,
                    r: [
                      10
                    ],
                    child: T(
                      'SLA 5h left',
                      11,
                      700,
                      0xFF8A5200
                ))],
                gap: 10,
                ax: 'center',
                mx: 'between'
              ),
              Bx(
                mar: [
                  4,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Booking 2231 • Assigned to you',
                  12,
                  400,
                  0xFF6B7280
        ))])),
        Bx(
          pad: [
            12,
            14,
            12,
            14
          ],
          mar: [
            10,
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
          child: Cl(
            [
              Rw(
                [
                  T(
                    'Review report',
                    14.5,
                    700,
                    0xFF1F2937
                  ),
                  Bx(
                    pad: [
                      3,
                      9,
                      3,
                      9
                    ],
                    bg: 0xFFE8F5EE,
                    r: [
                      10
                    ],
                    child: T(
                      'SLA 20h',
                      11,
                      700,
                      0xFF0A5C35
                ))],
                gap: 10,
                ax: 'center',
                mx: 'between'
              ),
              Bx(
                mar: [
                  4,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Abusive language • Unassigned',
                  12,
                  400,
                  0xFF6B7280
        ))])),
        const Spacer(
        ),
        Bx(
          h: 68,
          bg: 0xFFFFFFFF,
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 11l9-8 9 8M5 10v10h14V10"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Dashboard',
                      11,
                      500,
                      0xFF6B7280
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.5-7 8-7s8 3 8 7"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Approvals',
                      11,
                      500,
                      0xFF6B7280
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Payments',
                      11,
                      500,
                      0xFF6B7280
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Support',
                      11,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 5l7 7-7 7"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'More',
                      11,
                      500,
                      0xFF6B7280
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 0,
            ax: 'stretch'
    ))]);
  }
}
