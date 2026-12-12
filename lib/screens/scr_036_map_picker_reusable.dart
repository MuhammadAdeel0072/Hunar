// GENERATED from the approved prototype: SCR-036 Map Picker (reusable)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr036MapPickerReusable extends StatelessWidget {
  const Scr036MapPickerReusable({super.key});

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
                    h: 52,
                    pad: [
                      0,
                      14,
                      0,
                      14
                    ],
                    bg: 0xFFFFFFFF,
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
                          'Search any place in Pakistan',
                          14,
                          400,
                          0xFF6B7280
                      )],
                      gap: 0,
                      ax: 'center'
                  )),
                  l: 16,
                  t: 16,
                  r: 16,
                  h: 52
                ),
                Ps(
                  Rw(
                    [
                      Bx(
                        pad: [
                          6,
                          10,
                          6,
                          10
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
                          'Johar Town',
                          14,
                          400,
                          0xFF1F2937
                      )),
                      Bx(
                        pad: [
                          6,
                          10,
                          6,
                          10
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
                          'DHA',
                          14,
                          400,
                          0xFF1F2937
                      )),
                      Bx(
                        pad: [
                          6,
                          10,
                          6,
                          10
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
                          'F-7',
                          14,
                          400,
                          0xFF1F2937
                    ))],
                    gap: 8,
                    ax: 'stretch'
                  ),
                  l: 16,
                  t: 84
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
                  t: 280,
                  w: 36,
                  h: 36
                ),
                Ps(
                  Bx(
                    pad: [
                      8,
                      12,
                      8,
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
                      'My location',
                      14,
                      600,
                      0xFF0E7C46
                  )),
                  t: 420,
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
                'Block R, Johar Town, Lahore',
                14,
                700,
                0xFF1F2937
              ),
              T(
                'Used in: sign-up, request, worker base point, saved address',
                12,
                400,
                0xFF6B7280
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
                      'Confirm location',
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
