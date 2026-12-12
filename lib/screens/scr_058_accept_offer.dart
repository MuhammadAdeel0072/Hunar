// GENERATED from the approved prototype: SCR-058 Accept Offer
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr058AcceptOffer extends StatelessWidget {
  const Scr058AcceptOffer({super.key});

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
              Bx(
                w: 96,
                h: 96,
                mar: [
                  56,
                  0,
                  0,
                  0
                ],
                bg: 0xFFE8F5EE,
                r: [
                  999
                ],
                child: Rw(
                  [
                    T(
                      '✓',
                      44,
                      400,
                      0xFF0E7C46,
                      ta: 'center'
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              T(
                'Accept this offer?',
                20,
                700,
                0xFF1F2937,
                ta: 'center'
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
                                'Fan repair • Today, 5 pm',
                                12,
                                400,
                                0xFF6B7280
                        )])),
                        T(
                          'Rs. 450',
                          20,
                          700,
                          0xFF0E7C46
                      )],
                      gap: 10,
                      ax: 'center'
              )])),
              T(
                'The price is locked. Other workers will be told this request is closed. Extra work needs your approval.',
                12,
                400,
                0xFF6B7280,
                ta: 'center'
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
              Bx(
                h: 52,
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'Confirm booking',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                h: 52,
                mar: [
                  10,
                  0,
                  0,
                  0
                ],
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
                      'Back to offers',
                      15,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 12
    ))]);
  }
}
