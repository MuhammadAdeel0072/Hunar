// GENERATED from the approved prototype: SCR-099 Coverage Preview
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr099CoveragePreview extends StatelessWidget {
  const Scr099CoveragePreview({super.key});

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
                              text: 'Your coverage'
                      )])],
                      14,
                      400,
                      0xFFFFFFFF
                    ),
                    T(
                      'Where you receive requests',
                      12,
                      400,
                      0xFFCFE8D9
            )]))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          h: 250,
          mar: [
            12,
            16,
            0,
            16
          ],
          bg: 0xFFF2F0E9,
          r: [
            16
          ],
          bd: [
            1,
            0xFFE5E7EB
          ],
          clip: true,
          child: St(
            [
              Ps(
                Bx(
                  h: 12,
                  bg: 0xFFFFFFFF
                ),
                l: 0,
                t: 120,
                r: 0,
                h: 12
              ),
              Ps(
                Bx(
                  w: 12,
                  bg: 0xFFFFFFFF
                ),
                l: 170,
                t: 0,
                b: 0,
                w: 12
              ),
              Ps(
                Bx(
                  w: 200,
                  h: 200,
                  bg: 0x240E7C46,
                  r: [
                    999
                  ],
                  bd: [
                    2,
                    0xFF0E7C46
                ]),
                l: 60,
                t: 35,
                w: 200,
                h: 200
              ),
              Ps(
                Bx(
                  w: 20,
                  h: 20,
                  bg: 0xFF0E7C46,
                  r: [
                    999
                  ],
                  bd: [
                    4,
                    0xFFFFFFFF
                ]),
                l: 154,
                t: 128,
                w: 20,
                h: 20
            )],
            clip: true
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
                  child: Cl(
                    [
                      T(
                        'Radius',
                        12,
                        400,
                        0xFF6B7280
                      ),
                      Rt(
                        [
                          TextSpan(
                            style: ts(
                              22,
                              700,
                              0xFF0E7C46
                            ),
                            children: [
                              TextSpan(
                                text: '10 km'
                        )])],
                        14,
                        400,
                        0xFF1F2937
              )]))),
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
                  child: Cl(
                    [
                      T(
                        'Requests inside',
                        12,
                        400,
                        0xFF6B7280
                      ),
                      Rt(
                        [
                          TextSpan(
                            style: ts(
                              22,
                              700,
                              0xFF0E7C46
                            ),
                            children: [
                              TextSpan(
                                text: '46'
                        )])],
                        14,
                        400,
                        0xFF1F2937
            )])))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          mar: [
            12,
            16,
            0,
            16
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M8.5 12l2.5 2.5 4.5-5"/></svg>''',
                  w: 16,
                  h: 16
              )),
              T(
                'Counts only, last 30 days. No customer details are shown.',
                12,
                400,
                0xFF6B7280,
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
                      'Change base point or radius',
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
