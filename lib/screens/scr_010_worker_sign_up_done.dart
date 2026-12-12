// GENERATED from the approved prototype: SCR-010 Worker Sign-up Done
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr010WorkerSignUpDone extends StatelessWidget {
  const Scr010WorkerSignUpDone({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFFFFFFF,
      children: [
        Bx(
          pad: [
            22,
            24,
            0,
            24
          ],
          child: Cl(
            [
              Ctr(
                Bx(
                  w: 84,
                  h: 84,
                  bg: 0xFFE8F5EE,
                  r: [
                    999
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="44" height="44" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"/></svg>''',
                          w: 44,
                          h: 44
                    ))],
                    gap: 0,
                    ax: 'center',
                    mx: 'center'
              ))),
              Bx(
                mar: [
                  12,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Application submitted',
                  20,
                  700,
                  0xFF1F2937,
                  ta: 'center'
              )),
              Bx(
                mar: [
                  4,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Thank you. Here is what happens next.',
                  13.5,
                  400,
                  0xFF6B7280,
                  ta: 'center'
        ))])),
        Bx(
          pad: [
            16,
            14,
            16,
            14
          ],
          mar: [
            20,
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
                  Nf(
                    Bx(
                      w: 30,
                      h: 30,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            '1',
                            14,
                            700,
                            0xFF0A5C35
                        )],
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
                                text: 'Pay the registration fee'
                        )])],
                        14,
                        400,
                        0xFF1F2937
                      ),
                      T(
                        'Send the amount and submit your proof',
                        12,
                        400,
                        0xFF6B7280
                )])],
                gap: 12
              ),
              Rw(
                [
                  Nf(
                    Bx(
                      w: 30,
                      h: 30,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            '2',
                            14,
                            700,
                            0xFF0A5C35
                        )],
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
                                text: 'Admin review'
                        )])],
                        14,
                        400,
                        0xFF1F2937
                      ),
                      T(
                        'We check your skills, location and payment',
                        12,
                        400,
                        0xFF6B7280
                )])],
                gap: 12
              ),
              Rw(
                [
                  Nf(
                    Bx(
                      w: 30,
                      h: 30,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            '3',
                            14,
                            700,
                            0xFF0A5C35
                        )],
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
                                text: 'Start getting jobs'
                        )])],
                        14,
                        400,
                        0xFF1F2937
                      ),
                      T(
                        'You appear in search once approved',
                        12,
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
                      'See application status',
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
