// GENERATED from the approved prototype: SCR-001 Welcome
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr001Welcome extends StatelessWidget {
  const Scr001Welcome({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0E6B3D,
      children: [
        Bx(
          pad: [
            20,
            16,
            20,
            16
          ],
          mar: [
            16,
            16,
            16,
            16
          ],
          bg: 0xFF0E6B3D,
          r: [
            20
          ],
          child: Cl(
            [
              Ctr(
                Bx(
                  w: 40,
                  mar: [
                    0,
                    0,
                    8,
                    0
                  ],
                  child: Cl(
                    [
                      Sv(
                        r'''<svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14.7 6.3a4 4 0 0 0-5 5L3 18l3 3 6.7-6.7a4 4 0 0 0 5-5l-2.5 2.5-2.2-.7-.7-2.2z"></path></svg>''',
                        w: 40,
                        h: 40
              )]))),
              T(
                'Hunar Near Me',
                28,
                700,
                0xFFFFFFFF,
                ta: 'center'
              ),
              Bx(
                mar: [
                  2,
                  0,
                  6,
                  0
                ],
                child: T(
                  'Trusted workers near you',
                  20,
                  400,
                  0xFFFFFFFF,
                  ta: 'center'
              )),
              T(
                'Find trusted skilled professionals near you',
                13,
                400,
                0xFFFFFFFF,
                ta: 'center'
              ),
              Bx(
                pad: [
                  12,
                  0,
                  0,
                  0
                ],
                mar: [
                  14,
                  0,
                  0,
                  0
                ],
                bdT: [
                  1,
                  0x40FFFFFF
                ],
                child: Rw(
                  [
                    Rw(
                      [
                        Nf(
                          Sv(
                            r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 21s-7-6-7-11a7 7 0 0 1 14 0c0 5-7 11-7 11z"></path><circle cx="12" cy="10" r="2.5"></circle></svg>''',
                            w: 18,
                            h: 18
                        )),
                        T(
                          'Local Experts',
                          13,
                          400,
                          0xFFFFFFFF,
                          ta: 'center'
                      )],
                      gap: 6,
                      ax: 'center'
                    ),
                    Rw(
                      [
                        Nf(
                          Sv(
                            r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"></circle><path d="M8 12l3 3 5-6"></path></svg>''',
                            w: 18,
                            h: 18
                        )),
                        T(
                          'Trusted Reviews',
                          13,
                          400,
                          0xFFFFFFFF,
                          ta: 'center'
                      )],
                      gap: 6,
                      ax: 'center'
                  )],
                  gap: 18,
                  ax: 'center',
                  mx: 'center'
        ))])),
        Bx(
          mar: [
            -4,
            0,
            0,
            0
          ],
          child: Img(
            'assets/images/hero_workers.png',
            fit: 'w'
        )),
        Bx(
          pad: [
            16,
            16,
            16,
            16
          ],
          mar: [
            -8,
            0,
            0,
            0
          ],
          child: Cl(
            [
              T(
                'Let’s Get Started',
                22,
                700,
                0xFF1F2937,
                ta: 'center'
              ),
              Bx(
                mar: [
                  -6,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Choose how you want to join',
                  14,
                  400,
                  0xFF6B7280,
                  ta: 'center'
              )),
              Bx(
                h: 54,
                pad: [
                  0,
                  18,
                  0,
                  18
                ],
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"></circle><path d="M4 21c0-4 3.5-7 8-7s8 3 8 7"></path></svg>''',
                        w: 24,
                        h: 24
                    )),
                    T(
                      'Register as Customer',
                      15,
                      600,
                      0xFFFFFFFF
                    ),
                    Nf(
                      Sv(
                        r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"></path></svg>''',
                        w: 22,
                        h: 22
                  ))],
                  gap: 0,
                  ax: 'center',
                  mx: 'between'
              )),
              Bx(
                h: 54,
                pad: [
                  0,
                  18,
                  0,
                  18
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
                    Nf(
                      Sv(
                        r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 17a8 8 0 0 1 16 0zM3 17h18v2H3zM12 9V5M9 9.5V6"></path></svg>''',
                        w: 24,
                        h: 24
                    )),
                    T(
                      'Register as Worker',
                      15,
                      600,
                      0xFF0E7C46
                    ),
                    Nf(
                      Sv(
                        r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"></path></svg>''',
                        w: 22,
                        h: 22
                  ))],
                  gap: 0,
                  ax: 'center',
                  mx: 'between'
              )),
              Rt(
                [
                  TextSpan(
                    text: 'Already have an account? '
                  ),
                  TextSpan(
                    style: ts(
                      null,
                      700,
                      0xFF0E7C46
                    ),
                    children: [
                      TextSpan(
                        text: 'Login'
                )])],
                13,
                400,
                0xFF6B7280,
                ta: 'center'
              ),
              Rt(
                [
                  TextSpan(
                    text: 'English'
                  ),
                  TextSpan(
                    text: '\n'
                  ),
                  TextSpan(
                    style: ts(
                      null,
                      null,
                      null
                    ),
                    children: [
                      TextSpan(
                        text: 'By continuing, you agree to our Terms & Privacy Policy'
                )])],
                12,
                400,
                0xFF6B7280,
                ta: 'center'
            )],
            gap: 12
    ))]);
  }
}
