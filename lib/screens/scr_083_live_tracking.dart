// GENERATED from the approved prototype: SCR-083 Live Tracking
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr083LiveTracking extends StatelessWidget {
  const Scr083LiveTracking({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFFFFFFF,
      children: [
        Fx(
          100,
          St(
            [
              Cl(
                [
                  Sv(
                    r'''<svg width="100%" height="100%" viewBox="0 0 390 520" preserveAspectRatio="xMidYMid slice" style="position:absolute;inset:0"><rect width="390" height="520" fill="#F2F0E9"/><rect x="20" y="150" width="90" height="100" rx="6" fill="#E4E1D6"/><rect x="140" y="150" width="90" height="100" rx="6" fill="#E4E1D6"/><rect x="260" y="150" width="110" height="100" rx="6" fill="#CDE7C9"/><rect x="20" y="290" width="90" height="90" rx="6" fill="#E4E1D6"/><rect x="260" y="290" width="110" height="90" rx="6" fill="#E4E1D6"/><rect x="140" y="40" width="90" height="70" rx="6" fill="#E4E1D6"/><rect x="20" y="40" width="90" height="70" rx="6" fill="#E4E1D6"/><rect x="0" y="125" width="390" height="14" fill="#fff"/><rect x="0" y="262" width="390" height="14" fill="#fff"/><rect x="0" y="395" width="390" height="14" fill="#fff"/><rect x="115" y="0" width="14" height="520" fill="#fff"/><rect x="235" y="0" width="14" height="520" fill="#fff"/><path d="M60 460 V268 H122 V132 H242" fill="none" stroke="#0E7C46" stroke-width="5" stroke-linecap="round" stroke-linejoin="round" stroke-dasharray="1 9"/><path d="M60 460 V320" stroke="#0E7C46" stroke-width="5" stroke-linecap="round"/><circle cx="60" cy="320" r="13" fill="#0E7C46" stroke="#fff" stroke-width="3"/><path d="M242 132c-12-14-17-21-17-30a17 17 0 0 1 34 0c0 9-5 16-17 30z" fill="#D93025" stroke="#fff" stroke-width="2"/><circle cx="242" cy="102" r="6" fill="#fff"/></svg>'''
              )]),
              Ps(
                Bx(
                  pad: [
                    10,
                    12,
                    10,
                    12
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
                      Nf(
                        Sv(
                          r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg>''',
                          w: 24,
                          h: 24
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
                                      text: 'Ali is on the way'
                              )])],
                              14,
                              400,
                              0xFF1F2937
                            ),
                            T(
                              'Updated 6 seconds ago',
                              12,
                              400,
                              0xFF6B7280
                      )])),
                      Bx(
                        pad: [
                          3,
                          8,
                          3,
                          8
                        ],
                        bg: 0xFFFDE7E5,
                        r: [
                          8
                        ],
                        child: T(
                          'LIVE',
                          11,
                          700,
                          0xFFB3261E
                    ))],
                    gap: 10,
                    ax: 'center'
                )),
                l: 16,
                t: 16,
                r: 16
            )],
            clip: true
        )),
        Bx(
          pad: [
            12,
            16,
            18,
            16
          ],
          mar: [
            -20,
            0,
            0,
            0
          ],
          bg: 0xFFFFFFFF,
          r: [
            24,
            24,
            0,
            0
          ],
          child: Cl(
            [
              Ctr(
                Bx(
                  w: 40,
                  h: 4,
                  mar: [
                    0,
                    0,
                    12,
                    0
                  ],
                  bg: 0xFFDADCE0,
                  r: [
                    2
              ])),
              Rw(
                [
                  Cl(
                    [
                      T(
                        'About 12 min',
                        26,
                        700,
                        0xFF0E7C46
                      ),
                      T(
                        '1.8 km away (approximate)',
                        12,
                        400,
                        0xFF6B7280
                  )]),
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFFE8F5EE,
                    r: [
                      12
                    ],
                    child: T(
                      'Arriving soon alert at 500 m',
                      12,
                      700,
                      0xFF0A5C35
                ))],
                gap: 10,
                ax: 'center',
                mx: 'between'
              ),
              Bx(
                pad: [
                  10,
                  0,
                  10,
                  0
                ],
                mar: [
                  12,
                  0,
                  0,
                  0
                ],
                bdT: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 44,
                      h: 44,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            'A',
                            14,
                            700,
                            0xFF0A5C35
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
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
                            0xFF1F2937
                          ),
                          T(
                            'Electrician • Fan repair',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    Bx(
                      w: 40,
                      h: 40,
                      r: [
                        12
                      ],
                      bd: [
                        1.5,
                        0xFFD1D5DB
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 5h16v11H9l-5 4z"/></svg>''',
                              w: 20,
                              h: 20
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                    )),
                    Bx(
                      w: 40,
                      h: 40,
                      r: [
                        12
                      ],
                      bd: [
                        1.5,
                        0xFFD1D5DB
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z"/></svg>''',
                              w: 20,
                              h: 20
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                  ))],
                  gap: 12,
                  ax: 'center'
              )),
              Rw(
                [
                  Nf(
                    Sv(
                      r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M8.5 12l2.5 2.5 4.5-5"/></svg>''',
                      w: 16,
                      h: 16
                  )),
                  T(
                    'Only you can see this location. Sharing stops when Ali arrives.',
                    12,
                    400,
                    0xFF6B7280
                )],
                gap: 8,
                ax: 'center'
    )]))]);
  }
}
