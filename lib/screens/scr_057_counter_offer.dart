// GENERATED from the approved prototype: SCR-057 Counter-offer
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr057CounterOffer extends StatelessWidget {
  const Scr057CounterOffer({super.key});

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
                        'Offered Rs. 500 • 4.8 stars',
                        12,
                        400,
                        0xFF6B7280
                )])],
                gap: 10,
                ax: 'center'
              ),
              Bx(
                pad: [
                  12,
                  12,
                  12,
                  12
                ],
                bg: 0xFFF4F7F5,
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rt(
                  [
                    TextSpan(
                      text: 'Your price: Rs. 400'
                    ),
                    TextSpan(
                      text: '\n'
                    ),
                    TextSpan(
                      text: 'Ali counter: Rs. 500'
                  )],
                  14,
                  400,
                  0xFF1F2937
              )),
              T(
                'Your counter-offer',
                20,
                700,
                0xFF1F2937
              ),
              Bx(
                pad: [
                  24,
                  24,
                  24,
                  24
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
                      'Rs. 450',
                      36,
                      700,
                      0xFF0E7C46,
                      ta: 'center'
              )])),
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
                      'Add a note (optional)',
                      14,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center'
              )),
              T(
                'Rounds left: 2 of 3',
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
                      'Send counter',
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
                      'Cancel',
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
