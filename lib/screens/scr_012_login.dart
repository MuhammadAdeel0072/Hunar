// GENERATED from the approved prototype: SCR-012 Login
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr012Login extends StatelessWidget {
  const Scr012Login({super.key});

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
                      r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"></path></svg>''',
                      w: 24,
                      h: 24
              )])),
              Cl(
                [
                  Sv(
                    r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14.7 6.3a4 4 0 0 0-5 5L3 18l3 3 6.7-6.7a4 4 0 0 0 5-5l-2.5 2.5-2.2-.7-.7-2.2z"></path></svg>''',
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
                        r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9l6 6 6-6"></path></svg>''',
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
        Bx(
          mar: [
            8,
            16,
            0,
            16
          ],
          r: [
            20
          ],
          child: Img(
            'assets/images/hero_workers.png',
            h: 132,
            fit: 'cover',
            ay: -0.5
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
              T(
                'Welcome back',
                26,
                700,
                0xFF0A5C35
              ),
              Bx(
                mar: [
                  4,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Login to find or offer skilled services',
                  14,
                  400,
                  0xFF6B7280
        ))])),
        Bx(
          pad: [
            4,
            20,
            0,
            20
          ],
          child: Cl(
            [
              Bx(
                mar: [
                  12,
                  0,
                  6,
                  0
                ],
                child: T(
                  'Mobile Number',
                  13,
                  600,
                  0xFF1F2937
              )),
              Bx(
                h: 52,
                pad: [
                  0,
                  14,
                  0,
                  14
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
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z"></path></svg>''',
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
                        r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9l6 6 6-6"></path></svg>''',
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
                mar: [
                  12,
                  0,
                  6,
                  0
                ],
                child: T(
                  'Password',
                  13,
                  600,
                  0xFF1F2937
              )),
              Bx(
                h: 52,
                pad: [
                  0,
                  14,
                  0,
                  14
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
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="5" y="11" width="14" height="10" rx="2"></rect><path d="M8 11V8a4 4 0 0 1 8 0v3"></path></svg>''',
                        w: 20,
                        h: 20
                    )),
                    Fx(
                      100,
                      T(
                        'Enter your password',
                        14,
                        400,
                        0xFF6B7280
                    )),
                    Nf(
                      Sv(
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"></path><circle cx="12" cy="12" r="3"></circle></svg>''',
                        w: 20,
                        h: 20
                  ))],
                  gap: 10,
                  ax: 'center'
              )),
              Bx(
                mar: [
                  12,
                  0,
                  0,
                  0
                ],
                child: Rw(
                  [
                    Rw(
                      [
                        Bx(
                          w: 20,
                          h: 20,
                          bg: 0xFF0E7C46,
                          r: [
                            6
                          ],
                          child: Rw(
                            [
                              Nf(
                                Sv(
                                  r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"></path></svg>''',
                                  w: 14,
                                  h: 14
                            ))],
                            gap: 0,
                            ax: 'center',
                            mx: 'center'
                        )),
                        T(
                          'Remember me',
                          13,
                          400,
                          0xFF374151
                      )],
                      gap: 8,
                      ax: 'center'
                    ),
                    T(
                      'Forgot password?',
                      13,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
        ))])),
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
                      'Login',
                      15,
                      600,
                      0xFFFFFFFF
                    ),
                    Nf(
                      Sv(
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"></path></svg>''',
                        w: 20,
                        h: 20
                  ))],
                  gap: 10,
                  ax: 'center',
                  mx: 'center'
        ))])),
        Bx(
          pad: [
            16,
            20,
            0,
            20
          ],
          child: Rw(
            [
              Fx(
                100,
                Bx(
                  h: 1,
                  bg: 0xFFE5E7EB
              )),
              T(
                'New to Hunar Near Me?',
                12,
                400,
                0xFF9CA3AF
              ),
              Fx(
                100,
                Bx(
                  h: 1,
                  bg: 0xFFE5E7EB
            ))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            20,
            0,
            20
          ],
          child: Rw(
            [
              Bx(
                h: 48,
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
                        r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"></circle><path d="M4 21c0-4 3.5-7 8-7s8 3 8 7"></path></svg>''',
                        w: 18,
                        h: 18
                    )),
                    T(
                      'Customer',
                      13.5,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 8,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                h: 48,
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
                        r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 17a8 8 0 0 1 16 0zM3 17h18v2H3zM12 9V5M9 9.5V6"></path></svg>''',
                        w: 18,
                        h: 18
                    )),
                    T(
                      'Worker',
                      13.5,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 8,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 10,
            ax: 'center'
        )),
        const Spacer(
        ),
        Bx(
          pad: [
            12,
            20,
            18,
            20
          ],
          child: Rt(
            [
              TextSpan(
                text: 'English  |  اردو'
              ),
              TextSpan(
                text: '\n'
              ),
              TextSpan(
                text: 'By continuing, you agree to our '
              ),
              TextSpan(
                style: ts(
                  null,
                  700,
                  0xFF0E7C46
                ),
                children: [
                  TextSpan(
                    text: 'Terms & Privacy Policy'
            )])],
            12,
            400,
            0xFF6B7280,
            h: 1.7,
            ta: 'center'
    ))]);
  }
}
