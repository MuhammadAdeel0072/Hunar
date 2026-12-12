// GENERATED from the approved prototype: SCR-056 Offer Detail
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr056OfferDetail extends StatelessWidget {
  const Scr056OfferDetail({super.key});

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
                w: 80,
                h: 80,
                bg: 0xFFE8F5EE,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'A',
                      28,
                      700,
                      0xFF0E7C46,
                      ta: 'center'
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              T(
                'Ali Raza',
                20,
                700,
                0xFF1F2937,
                ta: 'center'
              ),
              T(
                'Electrician • Verified • 4.8 stars (126)',
                12,
                400,
                0xFF6B7280,
                ta: 'center'
              ),
              T(
                'Rs. 450',
                34,
                700,
                0xFF0E7C46,
                ta: 'center'
            )],
            gap: 12,
            ax: 'center'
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
                      'Note',
                      12,
                      400,
                      0xFF6B7280
                    ),
                    T(
                      'I can reach you in 20 minutes with all parts.',
                      14,
                      400,
                      0xFF1F2937
              )])),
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
                      'Distance',
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      '1.2 km (approximate)',
                      14,
                      700,
                      0xFF1F2937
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
                child: Rw(
                  [
                    T(
                      'Counter rounds left',
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      '2',
                      14,
                      700,
                      0xFF1F2937
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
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
                      'Accept',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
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
                          'Counter',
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
                          'Chat',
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
            )],
            gap: 12
    ))]);
  }
}
