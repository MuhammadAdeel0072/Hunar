// GENERATED from the approved prototype: SCR-089 Notification Detail
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr089NotificationDetail extends StatelessWidget {
  const Scr089NotificationDetail({super.key});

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
              Rw(
                [
                  T(
                    'Back',
                    14,
                    600,
                    0xFF0E7C46
                )],
                gap: 10,
                ax: 'center'
              ),
              T(
                'New offer: Rs. 400',
                20,
                700,
                0xFF1F2937
              ),
              T(
                'Today, 10:42 am (PKT)',
                12,
                400,
                0xFF6B7280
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
                child: Cl(
                  [
                    Rw(
                      [
                        Nf(
                          Bx(
                            w: 44,
                            h: 44,
                            bg: 0xFFE8F5EE,
                            r: [
                              12
                            ],
                            child: Rw(
                              [
                                T(
                                  'A',
                                  14,
                                  700,
                                  0xFF0E7C46
                              )],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                        ))),
                        Fx(
                          100,
                          Cl(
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
                                        text: 'Ali Raza'
                                )])],
                                14,
                                400,
                                0xFF1F2937
                              ),
                              T(
                                'Fan repair • 1.2 km • 4.8 stars',
                                12,
                                400,
                                0xFF6B7280
                      )]))],
                      gap: 10,
                      ax: 'center'
                    ),
                    Bx(
                      mar: [
                        8,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'Ali accepted your price of Rs. 400.',
                        14,
                        400,
                        0xFF1F2937
            ))]))],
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
                      'Open offers',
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
