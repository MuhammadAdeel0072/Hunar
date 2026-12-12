// GENERATED from the approved prototype: SCR-071 Settings
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr071Settings extends StatelessWidget {
  const Scr071Settings({super.key});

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
              T(
                'Settings',
                20,
                700,
                0xFF1F2937
              ),
              T(
                'Notifications',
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
                        'Offers and bookings',
                        14,
                        400,
                        0xFF1F2937
                    )),
                    Nf(
                      Sw(
                        true
                  ))],
                  gap: 10,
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
                        'Chat messages',
                        14,
                        400,
                        0xFF1F2937
                    )),
                    Nf(
                      Sw(
                        true
                  ))],
                  gap: 10,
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
                child: Cl(
                  [
                    Rw(
                      [
                        Fx(
                          100,
                          T(
                            'Quiet hours',
                            14,
                            400,
                            0xFF1F2937
                        )),
                        T(
                          '10 pm to 7 am',
                          12,
                          400,
                          0xFF6B7280
                      )],
                      gap: 10,
                      ax: 'center'
              )])),
              T(
                'Privacy',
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
                        'Show last seen',
                        14,
                        400,
                        0xFF1F2937
                    )),
                    Nf(
                      Sw(
                        true
                  ))],
                  gap: 10,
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
                        'Analytics consent',
                        14,
                        400,
                        0xFF1F2937
                    )),
                    Nf(
                      Sw(
                        true
                  ))],
                  gap: 10,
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
                child: T(
                  'Language: English',
                  14,
                  400,
                  0xFF1F2937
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
                child: T(
                  'Delete my account',
                  14,
                  400,
                  0xFFB3261E
            ))],
            gap: 12
    ))]);
  }
}
