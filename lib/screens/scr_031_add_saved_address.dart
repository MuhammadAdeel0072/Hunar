// GENERATED from the approved prototype: SCR-031 Add Saved Address
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr031AddSavedAddress extends StatelessWidget {
  const Scr031AddSavedAddress({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFDDEFE5,
      children: [
        Bx(
          h: 300,
          bg: 0xFFDDEFE5,
          child: St(
            [
              Ps(
                Rot(
                  -45,
                  Bx(
                    w: 36,
                    h: 36,
                    bg: 0xFF0E7C46,
                    r: [
                      999
                ])),
                l: 177,
                t: 130,
                w: 36,
                h: 36
        )])),
        Bx(
          pad: [
            16,
            16,
            16,
            16
          ],
          child: Cl(
            [
              Rw(
                [
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFF0E7C46,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: T(
                      'Home',
                      14,
                      400,
                      0xFFFFFFFF
                  )),
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFFFFFFFF,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: T(
                      'Work',
                      14,
                      400,
                      0xFF1F2937
                  )),
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFFFFFFFF,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: T(
                      'Other',
                      14,
                      400,
                      0xFF1F2937
                ))],
                gap: 10,
                ax: 'center'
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
                      'Landmark note, e.g. near the mosque',
                      14,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center'
              )),
              T(
                'Block R, Johar Town, Lahore',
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
                      'Save address',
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
