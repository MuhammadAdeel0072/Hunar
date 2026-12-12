// GENERATED from the approved prototype: SCR-122 Admin Sign-in with TOTP
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr122AdminSignInWithTotp extends StatelessWidget {
  const Scr122AdminSignInWithTotp({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0A5C35,
      children: [
        Bx(
          pad: [
            48,
            20,
            34,
            20
          ],
          grad: [
            180,
            0xFF0A5C35,
            0xFF0E7C46
          ],
          r: [
            0,
            0,
            28,
            28
          ],
          child: Cl(
            [
              Ctr(
                Bx(
                  w: 68,
                  h: 68,
                  bg: 0xFFFFFFFF,
                  r: [
                    20
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="38" height="38" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M8.5 12l2.5 2.5 4.5-5"/></svg>''',
                          w: 38,
                          h: 38
                    ))],
                    gap: 0,
                    ax: 'center',
                    mx: 'center'
              ))),
              Bx(
                mar: [
                  14,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Admin sign-in',
                  24,
                  700,
                  0xFFFFFFFF,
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
                  'Hunar Near Me • Authorised staff only',
                  13,
                  400,
                  0xFFCFE8D9,
                  ta: 'center'
        ))])),
        Bx(
          pad: [
            22,
            20,
            0,
            20
          ],
          child: Cl(
            [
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
                    Nf(
                      Sv(
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z"/></svg>''',
                        w: 20,
                        h: 20
                    )),
                    T(
                      '+92   03XX-XXXXXXX',
                      14,
                      400,
                      0xFF6B7280
                  )],
                  gap: 10,
                  ax: 'center'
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
                    Nf(
                      Sv(
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>''',
                        w: 20,
                        h: 20
                    )),
                    T(
                      'Password',
                      14,
                      400,
                      0xFF6B7280
                  )],
                  gap: 10,
                  ax: 'center'
              )),
              Bx(
                mar: [
                  4,
                  0,
                  0,
                  0
                ],
                child: T(
                  '6-digit code from your authenticator app',
                  12.5,
                  600,
                  0xFF374151
              )),
              Rw(
                [
                  Bx(
                    w: 46,
                    h: 56,
                    r: [
                      12
                    ],
                    bd: [
                      1.5,
                      0xFFD1D5DB
                    ],
                    child: Rw(
                      [
                        T(
                          '4',
                          22,
                          700,
                          0xFF1F2937
                      )],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                  )),
                  Bx(
                    w: 46,
                    h: 56,
                    r: [
                      12
                    ],
                    bd: [
                      1.5,
                      0xFFD1D5DB
                    ],
                    child: Rw(
                      [
                        T(
                          '8',
                          22,
                          700,
                          0xFF1F2937
                      )],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                  )),
                  Bx(
                    w: 46,
                    h: 56,
                    r: [
                      12
                    ],
                    bd: [
                      1.5,
                      0xFFD1D5DB
                    ],
                    child: Rw(
                      [
                        T(
                          '2',
                          22,
                          700,
                          0xFF1F2937
                      )],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                  )),
                  Bx(
                    w: 46,
                    h: 56,
                    r: [
                      12
                    ],
                    bd: [
                      2,
                      0xFF0E7C46
                    ],
                    child: Rw(
                      [
                      ],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                  )),
                  Bx(
                    w: 46,
                    h: 56,
                    r: [
                      12
                    ],
                    bd: [
                      2,
                      0xFF0E7C46
                    ],
                    child: Rw(
                      [
                      ],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                  )),
                  Bx(
                    w: 46,
                    h: 56,
                    r: [
                      12
                    ],
                    bd: [
                      2,
                      0xFF0E7C46
                    ],
                    child: Rw(
                      [
                      ],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                ))],
                gap: 10,
                ax: 'center',
                mx: 'between'
              ),
              T(
                'Use a backup code',
                13.5,
                600,
                0xFF0E7C46
            )],
            gap: 12
        )),
        const Spacer(
        ),
        Bx(
          pad: [
            0,
            20,
            20,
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
                      'Sign in',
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
                child: T(
                  'Every sign-in is recorded in the audit log.',
                  12,
                  400,
                  0xFF6B7280,
                  ta: 'center'
    ))]))]);
  }
}
