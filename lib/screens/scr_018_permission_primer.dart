// GENERATED from the approved prototype: SCR-018 Permission Primer
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr018PermissionPrimer extends StatelessWidget {
  const Scr018PermissionPrimer({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFE8F5EE,
      children: [
        Ctr(
          Bx(
            w: 104,
            h: 104,
            mar: [
              56,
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
                          r'''<svg width="38" height="38" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 21s-7-6-7-11a7 7 0 0 1 14 0c0 5-7 11-7 11z"/><circle cx="12" cy="10" r="2.5"/></svg>''',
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
                'Find workers near you',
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
                  'Allow location so we can show nearby workers and their distance.',
                  14,
                  400,
                  0xFF6B7280,
                  h: 1.4,
                  ta: 'center'
        ))])),
        Bx(
          pad: [
            22,
            28,
            0,
            28
          ],
          child: Cl(
            [
              Rw(
                [
                  Nf(
                    Bx(
                      w: 40,
                      h: 40,
                      bg: 0xFFE8F5EE,
                      r: [
                        12
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.5-7 8-7s8 3 8 7"/></svg>''',
                              w: 20,
                              h: 20
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                  ))),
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
                                text: 'Nearby workers'
                        )])],
                        14,
                        400,
                        0xFF1F2937
                      ),
                      T(
                        'See who covers your area',
                        12.5,
                        400,
                        0xFF6B7280
                )])],
                gap: 12
              ),
              Rw(
                [
                  Nf(
                    Bx(
                      w: 40,
                      h: 40,
                      bg: 0xFFE8F5EE,
                      r: [
                        12
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 2l7 19-7-4-7 4z"/></svg>''',
                              w: 20,
                              h: 20
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                  ))),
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
                                text: 'Approximate distance'
                        )])],
                        14,
                        400,
                        0xFF1F2937
                      ),
                      T(
                        'Shown on every result',
                        12.5,
                        400,
                        0xFF6B7280
                )])],
                gap: 12
              ),
              Rw(
                [
                  Nf(
                    Bx(
                      w: 40,
                      h: 40,
                      bg: 0xFFE8F5EE,
                      r: [
                        12
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M8.5 12l2.5 2.5 4.5-5"/></svg>''',
                              w: 20,
                              h: 20
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                  ))),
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
                                text: 'Private by design'
                        )])],
                        14,
                        400,
                        0xFF1F2937
                      ),
                      T(
                        'Live tracking only during a booking you start',
                        12.5,
                        400,
                        0xFF6B7280
                )])],
                gap: 12
            )],
            gap: 14
        )),
        const Spacer(
        ),
        Bx(
          pad: [
            0,
            20,
            22,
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
                      'Allow location',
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
                  14,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Enter location manually',
                  13.5,
                  600,
                  0xFF0E7C46,
                  ta: 'center'
    ))]))]);
  }
}
