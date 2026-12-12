// GENERATED from the approved prototype: SCR-087 Blocked Users
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr087BlockedUsers extends StatelessWidget {
  const Scr087BlockedUsers({super.key});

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
                              text: 'Blocked users'
                      )])],
                      14,
                      400,
                      0xFFFFFFFF
                    ),
                    T(
                      '2 people',
                      12,
                      400,
                      0xFFCFE8D9
            )]))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            16,
            12,
            16
          ],
          bdB: [
            1,
            0xFFF0F1F3
          ],
          child: Rw(
            [
              Nf(
                Cl(
                  [
                    Bx(
                      w: 46,
                      h: 46,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            'I',
                            14,
                            700,
                            0xFF0A5C35
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Fx(
                100,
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
                              text: 'Imran Khan'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Blocked 02 Dec 2026',
                      12,
                      400,
                      0xFF6B7280
              )])),
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                r: [
                  12
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: T(
                  'Unblock',
                  13,
                  600,
                  0xFF0E7C46
            ))],
            gap: 12,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            16,
            12,
            16
          ],
          bdB: [
            1,
            0xFFF0F1F3
          ],
          child: Rw(
            [
              Nf(
                Cl(
                  [
                    Bx(
                      w: 46,
                      h: 46,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            'Z',
                            14,
                            700,
                            0xFF0A5C35
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Fx(
                100,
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
                              text: 'Zahid Ali'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Blocked 28 Nov 2026',
                      12,
                      400,
                      0xFF6B7280
              )])),
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                r: [
                  12
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: T(
                  'Unblock',
                  13,
                  600,
                  0xFF0E7C46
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
            'Blocked users cannot message or call you, and cannot see your last seen.',
            12,
            400,
            0xFF6B7280,
            h: 1.5
    ))]);
  }
}
