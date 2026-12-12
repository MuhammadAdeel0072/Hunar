// GENERATED from the approved prototype: SCR-047 Fixed Price Confirmation
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr047FixedPriceConfirmation extends StatelessWidget {
  const Scr047FixedPriceConfirmation({super.key});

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
                'Confirm request',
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
                            'Electrician • 4.8 stars',
                            12,
                            400,
                            0xFF6B7280
                  )]))],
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
                    T(
                      'Breaker repair, base fee',
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Rs. 600',
                      20,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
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
                    T(
                      'When and where',
                      12,
                      400,
                      0xFF6B7280
                    ),
                    Rt(
                      [
                        TextSpan(
                          text: 'Today, 5:00 pm'
                        ),
                        TextSpan(
                          text: '\n'
                        ),
                        TextSpan(
                          text: 'Block R, Johar Town'
                      )],
                      14,
                      400,
                      0xFF1F2937
              )])),
              T(
                'Ali Raza will confirm. The price is fixed for this service.',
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
                      'Send to Ali Raza',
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
