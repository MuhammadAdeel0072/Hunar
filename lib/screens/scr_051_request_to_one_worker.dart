// GENERATED from the approved prototype: SCR-051 Request to One Worker
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr051RequestToOneWorker extends StatelessWidget {
  const Scr051RequestToOneWorker({super.key});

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
                      'Step 1 of 5 • Send request',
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
                'Send request',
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
                  'Only this worker will be notified',
                  13,
                  400,
                  0xFF6B7280
        ))])),
        Bx(
          pad: [
            12,
            12,
            12,
            12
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
            1.5,
            0xFF0E7C46
          ],
          child: Cl(
            [
              Rw(
                [
                  Nf(
                    Bx(
                      w: 48,
                      h: 48,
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
                  ))),
                  Fx(
                    100,
                    Cl(
                      [
                        Rt(
                          [
                            TextSpan(
                              style: ts(
                                15,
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
                          'Electrician • 4.8 (126) • ~1.2 km',
                          12,
                          400,
                          0xFF6B7280
                  )])),
                  Cl(
                    [
                      T(
                        'Base fee',
                        12,
                        400,
                        0xFF6B7280,
                        ta: 'right'
                      ),
                      Rt(
                        [
                          TextSpan(
                            style: ts(
                              null,
                              700,
                              0xFF0E7C46
                            ),
                            children: [
                              TextSpan(
                                text: 'Rs. 500'
                        )])],
                        14,
                        400,
                        0xFF1F2937,
                        ta: 'right'
                )])],
                gap: 12,
                ax: 'center'
        )])),
        Bx(
          mar: [
            16,
            16,
            8,
            16
          ],
          child: T(
            'Describe the job',
            13.5,
            700,
            0xFF1F2937
        )),
        Bx(
          h: 88,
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
          r: [
            14
          ],
          bd: [
            1.5,
            0xFFD1D5DB
          ],
          child: T(
            'Ceiling fan makes a loud noise.',
            14,
            400,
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
            12,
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
                  r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/></svg>''',
                  w: 20,
                  h: 20
              )),
              Fx(
                100,
                Cl(
                  [
                    T(
                      'When',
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
                              text: 'Today, 5:00 pm'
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
                  r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 21s-7-6-7-11a7 7 0 0 1 14 0c0 5-7 11-7 11z"/><circle cx="12" cy="10" r="2.5"/></svg>''',
                  w: 20,
                  h: 20
              )),
              Fx(
                100,
                Cl(
                  [
                    T(
                      'Location',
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
                              text: 'Block R, Johar Town'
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
                      'Send to Ali Raza',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'center'
    ))]))]);
  }
}
