// GENERATED from the approved prototype: SCR-095 Profile Photo
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr095ProfilePhoto extends StatelessWidget {
  const Scr095ProfilePhoto({super.key});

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
            16,
            16
          ],
          child: Cl(
            [
              Al(
                'start',
                T(
                  'Add your photo',
                  20,
                  700,
                  0xFF1F2937
              )),
              Bx(
                w: 200,
                h: 200,
                mar: [
                  24,
                  0,
                  24,
                  0
                ],
                bg: 0xFFDDEFE5,
                r: [
                  999
                ],
                bd: [
                  4,
                  0xFF0E7C46
                ],
                child: Rw(
                  [
                    T(
                      'Crop area',
                      14,
                      400,
                      0xFF0A5C35
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              T(
                'Use a clear photo of your face. Customers trust real photos.',
                12,
                400,
                0xFF6B7280
            )],
            gap: 12,
            ax: 'center'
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
              Rw(
                [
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
                          'Gallery',
                          15,
                          600,
                          0xFF0E7C46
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
                          'Camera',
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
              ),
              Bx(
                h: 52,
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'Save photo',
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
