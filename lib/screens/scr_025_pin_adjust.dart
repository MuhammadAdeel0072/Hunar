// GENERATED from the approved prototype: SCR-025 Pin Adjust
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr025PinAdjust extends StatelessWidget {
  const Scr025PinAdjust({super.key});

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
                  Bx(
                    pad: [
                      12,
                      12,
                      12,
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
                      'Drag the map to move the pin',
                      14,
                      400,
                      0xFF1F2937,
                      ta: 'center'
                  )),
                  l: 16,
                  t: 16,
                  r: 16
                ),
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
                  t: 300,
                  w: 36,
                  h: 36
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
                'Street 12, Block R, Johar Town',
                14,
                700,
                0xFF1F2937
              ),
              T(
                'Address updates as you move the pin',
                12,
                400,
                0xFF6B7280
            )],
            gap: 12
        )),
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
                      'Confirm pin',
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
