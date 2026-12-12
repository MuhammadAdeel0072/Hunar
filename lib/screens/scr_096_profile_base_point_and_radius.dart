// GENERATED from the approved prototype: SCR-096 Profile Base Point and Radius
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr096ProfileBasePointAndRadius extends StatelessWidget {
  const Scr096ProfileBasePointAndRadius({super.key});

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
            0,
            16
          ],
          child: Cl(
            [
              T(
                'Base point and radius',
                20,
                700,
                0xFF1F2937
              ),
              Bx(
                h: 52,
                pad: [
                  0,
                  14,
                  0,
                  14
                ],
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    T(
                      'Search your shop or home area',
                      14,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center'
            ))],
            gap: 12
        )),
        Fx(
          100,
          Bx(
            mar: [
              12,
              16,
              12,
              16
            ],
            bg: 0xFFDDEFE5,
            r: [
              16
            ],
            child: St(
              [
                Ps(
                  Bx(
                    w: 220,
                    h: 220,
                    bg: 0x1F0E7C46,
                    r: [
                      999
                    ],
                    bd: [
                      2,
                      0xFF0E7C46
                  ]),
                  l: 60,
                  t: 80,
                  w: 220,
                  h: 220
                ),
                Ps(
                  Bx(
                    w: 20,
                    h: 20,
                    bg: 0xFF0E7C46,
                    r: [
                      999
                    ],
                    bd: [
                      4,
                      0xFFFFFFFF
                  ]),
                  l: 160,
                  t: 180,
                  w: 20,
                  h: 20
        )]))),
        Bx(
          pad: [
            0,
            16,
            16,
            16
          ],
          child: Cl(
            [
              Rw(
                [
                  T(
                    'Service radius',
                    14,
                    700,
                    0xFF1F2937
                  ),
                  T(
                    '10 km',
                    14,
                    700,
                    0xFF0E7C46
                )],
                gap: 10,
                ax: 'center',
                mx: 'between'
              ),
              Bx(
                h: 6,
                bg: 0xFFE5E7EB,
                r: [
                  3
                ],
                child: Cl(
                  [
                    Bx(
                      wf: 0.2,
                      h: 6,
                      bg: 0xFF0E7C46,
                      r: [
                        3
              ])])),
              T(
                'Optional area labels: Johar Town, Wapda Town',
                12,
                400,
                0xFF6B7280
            )],
            gap: 12
        )),
        const Spacer(
        ),
        Bx(
          pad: [
            16,
            16,
            16,
            16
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
                      'Save',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 12
    ))]);
  }
}
