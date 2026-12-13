// GENERATED from the approved prototype: SCR-130 Category Editor (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr130CategoryEditorAdmin extends StatelessWidget {
  const Scr130CategoryEditorAdmin({super.key});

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
                'Edit category',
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
                            'Operations',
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
          mar: [
            10,
            16,
            0,
            16
          ],
          child: Cl(
            [
              Bx(
                mar: [
                  0,
                  0,
                  6,
                  0
                ],
                child: T(
                  'Name (English)',
                  12,
                  600,
                  0xFF374151
              )),
              Bx(
                h: 52,
                pad: [
                  0,
                  14,
                  0,
                  14
                ],
                r: [
                  14
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    T(
                      'Electrician',
                      14,
                      400,
                      0xFF111827
                  )],
                  gap: 0,
                  ax: 'center'
        ))])),
        Bx(
          mar: [
            10,
            16,
            0,
            16
          ],
          child: Cl(
            [
              Bx(
                mar: [
                  0,
                  0,
                  6,
                  0
                ],
                child: T(
                  'Name (English)',
                  12,
                  600,
                  0xFF374151
              )),
              Bx(
                h: 52,
                pad: [
                  0,
                  14,
                  0,
                  14
                ],
                r: [
                  14
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    T(
                      'Electrician',
                      14,
                      400,
                      0xFF111827,
                      ta: 'right'
                  )],
                  gap: 0,
                  ax: 'center'
        ))])),
        Bx(
          mar: [
            12,
            16,
            6,
            16
          ],
          child: T(
            'Pricing mode',
            12,
            600,
            0xFF374151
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
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                bg: 0xFFE8F5EE,
                r: [
                  18
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: T(
                  'Negotiable',
                  13,
                  600,
                  0xFF0A5C35
              )),
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'Fixed',
                  13,
                  600,
                  0xFF374151
              )),
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'Quotation',
                  13,
                  600,
                  0xFF374151
            ))],
            gap: 8,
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
                  h: 52,
                  pad: [
                    0,
                    14,
                    0,
                    14
                  ],
                  r: [
                    12
                  ],
                  bd: [
                    1,
                    0xFFE5E7EB
                  ],
                  child: Rw(
                    [
                      T(
                        'Min Rs. 300',
                        14,
                        400,
                        0xFF6B7280
                    )],
                    gap: 0,
                    ax: 'center'
              ))),
              Fx(
                100,
                Bx(
                  h: 52,
                  pad: [
                    0,
                    14,
                    0,
                    14
                  ],
                  r: [
                    12
                  ],
                  bd: [
                    1,
                    0xFFE5E7EB
                  ],
                  child: Rw(
                    [
                      T(
                        'Max Rs. 800',
                        14,
                        400,
                        0xFF6B7280
                    )],
                    gap: 0,
                    ax: 'center'
            )))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          mar: [
            12,
            16,
            6,
            16
          ],
          child: T(
            'Sub-services',
            12,
            600,
            0xFF374151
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
                  8,
                  14,
                  8,
                  14
                ],
                bg: 0xFFE8F5EE,
                r: [
                  18
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: T(
                  'Wiring',
                  13,
                  600,
                  0xFF0A5C35
              )),
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                bg: 0xFFE8F5EE,
                r: [
                  18
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: T(
                  'Fan repair',
                  13,
                  600,
                  0xFF0A5C35
              )),
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                bg: 0xFFE8F5EE,
                r: [
                  18
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: T(
                  'Breaker',
                  13,
                  600,
                  0xFF0A5C35
              )),
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                bg: 0xFFE8F5EE,
                r: [
                  18
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: T(
                  'UPS',
                  13,
                  600,
                  0xFF0A5C35
              )),
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                r: [
                  18
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                dash: true,
                child: T(
                  '+ Add',
                  13,
                  600,
                  0xFF0E7C46
            ))],
            gap: 8,
            rgap: 8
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
                              text: 'Available everywhere'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Or restrict to zones',
                      12,
                      400,
                      0xFF6B7280
              )])),
              Nf(
                Bx(
                  w: 44,
                  h: 26,
                  bg: 0xFF0E7C46,
                  r: [
                    13
                  ],
                  child: St(
                    [
                      Ps(
                        Bx(
                          w: 20,
                          h: 20,
                          bg: 0xFFFFFFFF,
                          r: [
                            999
                        ]),
                        t: 3,
                        r: 3,
                        w: 20,
                        h: 20
            )])))],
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
                      'Save and publish',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                mar: [
                  8,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Changes appear in the app within 60 seconds',
                  12,
                  400,
                  0xFF6B7280,
                  ta: 'center'
    ))]))]);
  }
}
