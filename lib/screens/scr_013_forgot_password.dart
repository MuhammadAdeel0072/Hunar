// GENERATED from the approved prototype: SCR-013 Forgot Password
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr013ForgotPassword extends StatelessWidget {
  const Scr013ForgotPassword({super.key});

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
                          r'''<svg width="38" height="38" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>''',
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
                'Forgot password?',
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
                  'Enter your mobile number. We will send a 6-digit code by SMS.',
                  14,
                  400,
                  0xFF6B7280,
                  h: 1.4,
                  ta: 'center'
        ))])),
        Bx(
          mar: [
            20,
            0,
            0,
            0
        ]),
        Bx(
          h: 52,
          pad: [
            0,
            14,
            0,
            14
          ],
          mar: [
            0,
            20,
            0,
            20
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
                  r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z"/></svg>''',
                  w: 20,
                  h: 20
              )),
              T(
                '+92',
                14,
                400,
                0xFF1F2937
              ),
              Nf(
                Sv(
                  r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9l6 6 6-6"/></svg>''',
                  w: 14,
                  h: 14
              )),
              Bx(
                w: 1,
                h: 24,
                bg: 0xFFE5E7EB
              ),
              Fx(
                100,
                T(
                  '03XX-XXXXXXX',
                  14,
                  400,
                  0xFF6B7280
            ))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          pad: [
            16,
            20,
            0,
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
                      'Send code',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
        ))])),
        Bx(
          mar: [
            12,
            0,
            0,
            0
          ],
          child: T(
            'Back to login',
            13.5,
            600,
            0xFF0E7C46,
            ta: 'center'
    ))]);
  }
}
