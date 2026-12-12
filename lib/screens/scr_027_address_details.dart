// GENERATED from the approved prototype: SCR-027 Address Details
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr027AddressDetails extends StatelessWidget {
  const Scr027AddressDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFDDEFE5,
      children: [
        Bx(
          h: 200,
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
                t: 80,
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
              T(
                'Confirm address',
                20,
                700,
                0xFF1F2937
              ),
              T(
                'Place name',
                12,
                400,
                0xFF6B7280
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
                      'Block R, Johar Town',
                      14,
                      400,
                      0xFF1F2937
                  )],
                  gap: 0,
                  ax: 'center'
              )),
              T(
                'House or landmark note',
                12,
                400,
                0xFF6B7280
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
                      'House 24, near the park',
                      14,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center'
              )),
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
                child: Rw(
                  [
                    Fx(
                      100,
                      T(
                        'Address status',
                        14,
                        400,
                        0xFF1F2937
                    )),
                    T(
                      'Verified',
                      14,
                      700,
                      0xFF0A5C35
                  )],
                  gap: 10,
                  ax: 'center'
            ))],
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
                      'Confirm',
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
