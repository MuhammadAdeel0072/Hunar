// GENERATED from the approved prototype: SCR-065 Reschedule Request
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr065RescheduleRequest extends StatelessWidget {
  const Scr065RescheduleRequest({super.key});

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
                              text: 'Reschedule'
                      )])],
                      14,
                      400,
                      0xFFFFFFFF
                    ),
                    T(
                      'Fan repair • No. 2231',
                      12,
                      400,
                      0xFFCFE8D9
            )]))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          pad: [
            14,
            14,
            14,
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
            16
          ],
          bd: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              T(
                'Current visit',
                12,
                400,
                0xFF6B7280
              ),
              Bx(
                mar: [
                  4,
                  0,
                  0,
                  0
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#9CA3AF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/></svg>''',
                        w: 18,
                        h: 18
                    )),
                    T(
                      'Today, 5:00 pm',
                      15,
                      400,
                      0xFF9CA3AF,
                      strike: true
                  )],
                  gap: 8,
                  ax: 'center'
        ))])),
        Bx(
          mar: [
            16,
            16,
            8,
            16
          ],
          child: T(
            'New date',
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
                      T(
                        '9',
                        18,
                        700,
                        0xFF1F2937,
                        ta: 'center'
              )]))),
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
                        'Thu',
                        11.5,
                        400,
                        0xFFFFFFFF,
                        ta: 'center'
                      ),
                      T(
                        '10',
                        18,
                        700,
                        0xFFFFFFFF,
                        ta: 'center'
              )]))),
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
                      T(
                        '11',
                        18,
                        700,
                        0xFF1F2937,
                        ta: 'center'
              )]))),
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
                      T(
                        '12',
                        18,
                        700,
                        0xFF1F2937,
                        ta: 'center'
            )])))],
            gap: 8,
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
            'New time',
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
                  '9 to 12',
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
                  '12 to 3',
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
                bg: 0xFFE8F5EE,
                r: [
                  18
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: T(
                  '3 to 6',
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
                  '6 to 9',
                  13,
                  600,
                  0xFF374151
            ))],
            gap: 8,
            rgap: 8
        )),
        Bx(
          pad: [
            10,
            12,
            10,
            12
          ],
          mar: [
            16,
            16,
            0,
            16
          ],
          bg: 0xFFFFF3D6,
          r: [
            12
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B26A00" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/></svg>''',
                  w: 18,
                  h: 18
              )),
              T(
                'Ali Raza must approve the new time. Your booking stays as it is until then.',
                12.5,
                400,
                0xFF7A5200,
                h: 1.4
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
                      'Send request',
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
