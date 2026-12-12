// GENERATED from the approved prototype: SCR-090 Notification Preferences
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr090NotificationPreferences extends StatelessWidget {
  const Scr090NotificationPreferences({super.key});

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
                'Notification preferences',
                20,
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
                        'Requests',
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
                        'Offers',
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
                        'Bookings',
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
                        'Chat',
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
                        'Calls',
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
                        'Announcements',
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
                    ),
                    T(
                      'Silences non-urgent alerts',
                      12,
                      400,
                      0xFF6B7280
            )]))],
            gap: 12
    ))]);
  }
}
