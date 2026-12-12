// GENERATED from the approved prototype: SCR-015 Account Suspended
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr015AccountSuspended extends StatelessWidget {
  const Scr015AccountSuspended({super.key});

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
            4,
            16
          ],
          child: Rw(
            [
              Bx(
                w: 44,
                child: Cl(
                  [
                    Sv(
                      r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg>''',
                      w: 24,
                      h: 24
              )])),
              Cl(
                [
                  Sv(
                    r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14.7 6.3a4 4 0 0 0-5 5L3 18l3 3 6.7-6.7a4 4 0 0 0 5-5l-2.5 2.5-2.2-.7-.7-2.2z"/></svg>''',
                    w: 26,
                    h: 26
                  ),
                  T(
                    'Hunar Near Me',
                    13,
                    700,
                    0xFF0A5C35,
                    ta: 'center'
              )]),
              Bx(
                w: 70,
                child: Rw(
                  [
                    T(
                      'English',
                      13,
                      600,
                      0xFF0A5C35
                    ),
                    Nf(
                      Sv(
                        r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9l6 6 6-6"/></svg>''',
                        w: 16,
                        h: 16
                  ))],
                  gap: 2,
                  ax: 'center',
                  mx: 'end'
            ))],
            gap: 10,
            ax: 'center',
            mx: 'between'
        )),
        Ctr(
          Bx(
            w: 104,
            h: 104,
            mar: [
              18,
              0,
              0,
              0
            ],
            bg: 0xFFFDE7E5,
            r: [
              999
            ],
            child: Rw(
              [
                Bx(
                  w: 76,
                  h: 76,
                  bg: 0xFFF9CFCB,
                  r: [
                    999
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="38" height="38" viewBox="0 0 24 24" fill="none" stroke="#B3261E" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>''',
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
                'Account suspended',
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
                  'Your account was suspended after a policy review.',
                  14,
                  400,
                  0xFF6B7280,
                  h: 1.4,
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
            18,
            20,
            0,
            20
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
                'REASON',
                12,
                700,
                0xFFB3261E
              ),
              Bx(
                mar: [
                  4,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Repeated no-shows on booked visits.',
                  14.5,
                  400,
                  0xFF1F2937
              )),
              Bx(
                mar: [
                  8,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Reference: SUS-2041',
                  12,
                  400,
                  0xFF6B7280
        ))])),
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
                      'Appeal this decision',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                h: 50,
                mar: [
                  10,
                  0,
                  0,
                  0
                ],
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
    ))]))]);
  }
}
