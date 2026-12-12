// GENERATED from the approved prototype: SCR-111 Application Rejected
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr111ApplicationRejected extends StatelessWidget {
  const Scr111ApplicationRejected({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0E7C46,
      children: [
        Bx(
          pad: [
            16,
            16,
            16,
            16
          ],
          bg: 0xFF0E7C46,
          r: [
            0,
            0,
            22,
            22
          ],
          child: Cl(
            [
              Rw(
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
                        T(
                          'Application status',
                          18,
                          700,
                          0xFFFFFFFF
                        ),
                        T(
                          'Electrician • Lahore',
                          12,
                          400,
                          0xFFCFE8D9
                )]))],
                gap: 10,
                ax: 'center'
        )])),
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
                  bg: 0xFFFDE7E5,
                  r: [
                    999
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="44" height="44" viewBox="0 0 24 24" fill="none" stroke="#B3261E" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>''',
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
                  'Not approved yet',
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
                  'You can fix this and submit again.',
                  13.5,
                  400,
                  0xFF6B7280,
                  ta: 'center'
        ))])),
        Bx(
          pad: [
            14,
            14,
            14,
            14
          ],
          mar: [
            16,
            16,
            0,
            16
          ],
          bg: 0xFFFFF8F7,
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
                'REASON FROM ADMIN',
                12,
                700,
                0xFFB3261E,
                ls: 0.3
              ),
              Bx(
                mar: [
                  6,
                  0,
                  0,
                  0
                ],
                child: T(
                  'The payment reference did not match the merchant statement.',
                  14.5,
                  400,
                  0xFF1F2937,
                  h: 1.45
        ))])),
        Bx(
          mar: [
            16,
            16,
            0,
            16
          ],
          child: T(
            'What to do next',
            13.5,
            700,
            0xFF1F2937
        )),
        Bx(
          pad: [
            6,
            14,
            6,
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
            16
          ],
          bd: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              Bx(
                pad: [
                  11,
                  0,
                  11,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 26,
                      h: 26,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            '1',
                            12,
                            700,
                            0xFF0A5C35
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                    )),
                    T(
                      'Check the transaction reference in your payment app',
                      14,
                      400,
                      0xFF1F2937
                  )],
                  gap: 12,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  11,
                  0,
                  11,
                  0
                ],
                child: Rw(
                  [
                    Bx(
                      w: 26,
                      h: 26,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            '2',
                            12,
                            700,
                            0xFF0A5C35
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                    )),
                    T(
                      'Submit the payment proof again',
                      14,
                      400,
                      0xFF1F2937
                  )],
                  gap: 12,
                  ax: 'center'
        ))])),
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
                      'Resubmit',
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
                  10,
                  0,
                  0,
                  0
                ],
                child: Rw(
                  [
                    Bx(
                      h: 46,
                      bg: 0xFFFFFFFF,
                      r: [
                        12
                      ],
                      bd: [
                        1.5,
                        0xFF0E7C46
                      ],
                      child: Rw(
                        [
                          T(
                            'Appeal',
                            15,
                            600,
                            0xFF0E7C46
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                    )),
                    Bx(
                      h: 46,
                      bg: 0xFFFFFFFF,
                      r: [
                        12
                      ],
                      bd: [
                        1.5,
                        0xFF0E7C46
                      ],
                      child: Rw(
                        [
                          T(
                            'Contact support',
                            15,
                            600,
                            0xFF0E7C46
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                  ))],
                  gap: 10,
                  ax: 'center'
    ))]))]);
  }
}
