// GENERATED from the approved prototype: SCR-026 Use Current Location
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr026UseCurrentLocation extends StatelessWidget {
  const Scr026UseCurrentLocation({super.key});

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
                    w: 180,
                    h: 180,
                    bg: 0x260E7C46,
                    r: [
                      999
                    ],
                    bd: [
                      2,
                      0xFF0E7C46
                  ]),
                  l: 105,
                  t: 240,
                  w: 180,
                  h: 180
                ),
                Ps(
                  Bx(
                    w: 16,
                    h: 16,
                    bg: 0xFF0E7C46,
                    r: [
                      999
                    ],
                    bd: [
                      3,
                      0xFFFFFFFF
                  ]),
                  l: 187,
                  t: 322,
                  w: 16,
                  h: 16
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
                'Your location',
                14,
                700,
                0xFF1F2937
              ),
              Bx(
                pad: [
                  12,
                  12,
                  12,
                  12
                ],
                bg: 0xFFFFF3D6,
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'GPS accuracy: 140 m. Please adjust the pin before confirming.',
                  14,
                  400,
                  0xFF8A5200
            ))],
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
                      'Adjust pin',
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
