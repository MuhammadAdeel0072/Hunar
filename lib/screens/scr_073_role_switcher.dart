// GENERATED from the approved prototype: SCR-073 Role Switcher
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr073RoleSwitcher extends StatelessWidget {
  const Scr073RoleSwitcher({super.key});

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
                              text: 'Switch profile'
                      )])],
                      14,
                      400,
                      0xFFFFFFFF
                    ),
                    T(
                      'One number, two roles',
                      12,
                      400,
                      0xFFCFE8D9
            )]))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          pad: [
            14,
            14,
            14,
            14
          ],
          mar: [
            12,
            16,
            0,
            16
          ],
          bg: 0xFFE8F5EE,
          r: [
            18
          ],
          bd: [
            2,
            0xFF0E7C46
          ],
          child: Rw(
            [
              Bx(
                w: 46,
                h: 46,
                bg: 0xFFFFFFFF,
                r: [
                  14
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.5-7 8-7s8 3 8 7"/></svg>''',
                        w: 24,
                        h: 24
                  ))],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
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
                              text: 'Customer'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Sana Malik • Find and book workers',
                      12,
                      400,
                      0xFF6B7280
              )])),
              Bx(
                w: 24,
                h: 24,
                r: [
                  999
                ],
                bd: [
                  2,
                  0xFF0E7C46
                ],
                child: Rw(
                  [
                    Bx(
                      w: 12,
                      h: 12,
                      bg: 0xFF0E7C46,
                      r: [
                        999
                  ])],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 12,
            ax: 'center'
        )),
        Bx(
          pad: [
            14,
            14,
            14,
            14
          ],
          mar: [
            12,
            16,
            0,
            16
          ],
          r: [
            18
          ],
          bd: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              Bx(
                w: 46,
                h: 46,
                bg: 0xFFF3F4F6,
                r: [
                  14
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 17a8 8 0 0 1 16 0zM3 17h18v2H3zM12 9V5"/></svg>''',
                        w: 24,
                        h: 24
                  ))],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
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
                              text: 'Worker'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Electrician • Approved',
                      12,
                      400,
                      0xFF6B7280
              )])),
              Bx(
                w: 24,
                h: 24,
                r: [
                  999
                ],
                bd: [
                  2,
                  0xFF9CA3AF
                ],
                child: Rw(
                  [
                  ],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 12,
            ax: 'center'
        )),
        Bx(
          pad: [
            14,
            20,
            14,
            20
          ],
          child: T(
            'Your chats, bookings and settings stay separate for each profile.',
            12,
            400,
            0xFF6B7280,
            h: 1.5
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
                      'Switch to Worker',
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
