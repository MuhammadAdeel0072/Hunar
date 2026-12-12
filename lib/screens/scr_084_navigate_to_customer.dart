// GENERATED from the approved prototype: SCR-084 Navigate to Customer
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr084NavigateToCustomer extends StatelessWidget {
  const Scr084NavigateToCustomer({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFDDEFE5,
      children: [
        Fx(
          100,
          Bx(
            bg: 0xFFDDEFE5,
            child: St(
              [
                Ps(
                  Rot(
                    -45,
                    Bx(
                      w: 34,
                      h: 34,
                      bg: 0xFFD93025,
                      r: [
                        999
                  ])),
                  l: 250,
                  t: 210,
                  w: 34,
                  h: 34
                ),
                Ps(
                  Bx(
                    w: 18,
                    h: 18,
                    bg: 0xFF0E7C46,
                    r: [
                      999
                    ],
                    bd: [
                      3,
                      0xFFFFFFFF
                  ]),
                  l: 110,
                  t: 380,
                  w: 18,
                  h: 18
                ),
                Ps(
                  Bx(
                    pad: [
                      12,
                      12,
                      12,
                      12
                    ],
                    bg: 0xFFE8F5EE,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: Cl(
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
                                  text: 'Sharing is on'
                          )])],
                          14,
                          400,
                          0xFF1F2937
                        ),
                        T(
                          'Customer sees you until you arrive',
                          12,
                          400,
                          0xFF6B7280
                  )])),
                  l: 16,
                  t: 16,
                  r: 16
        )]))),
        Bx(
          pad: [
            16,
            16,
            16,
            16
          ],
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              T(
                'Block R, Johar Town',
                14,
                700,
                0xFF1F2937
              ),
              T(
                '1.8 km (approximate)',
                12,
                400,
                0xFF6B7280
              ),
              Rw(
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
                          'Navigate',
                          15,
                          600,
                          0xFFFFFFFF
                      )],
                      gap: 0,
                      ax: 'center',
                      mx: 'center'
                  )),
                  Bx(
                    h: 52,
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
                          'Pause',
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
            )],
            gap: 12
    ))]);
  }
}
