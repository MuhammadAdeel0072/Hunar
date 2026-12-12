// GENERATED from the approved prototype: SCR-022 Sub-service Picker
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr022SubServicePicker extends StatelessWidget {
  const Scr022SubServicePicker({super.key});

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
                'Electrician',
                20,
                700,
                0xFF1F2937
              ),
              T(
                'Choose what you need',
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
                child: Rw(
                  [
                    T(
                      'Wiring',
                      14,
                      700,
                      0xFF1F2937
                    ),
                    Bx(
                      pad: [
                        4,
                        8,
                        4,
                        8
                      ],
                      bg: 0xFFE8F5EE,
                      r: [
                        8
                      ],
                      child: T(
                        'Negotiable',
                        12,
                        400,
                        0xFF0A5C35
                  ))],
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
                      'Fan and light repair',
                      14,
                      700,
                      0xFF1F2937
                    ),
                    Bx(
                      pad: [
                        4,
                        8,
                        4,
                        8
                      ],
                      bg: 0xFFE8F5EE,
                      r: [
                        8
                      ],
                      child: T(
                        'Negotiable',
                        12,
                        400,
                        0xFF0A5C35
                  ))],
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
                      'Breaker repair',
                      14,
                      700,
                      0xFF1F2937
                    ),
                    Bx(
                      pad: [
                        4,
                        8,
                        4,
                        8
                      ],
                      bg: 0xFFE8F5EE,
                      r: [
                        8
                      ],
                      child: T(
                        'Fixed price',
                        12,
                        400,
                        0xFF0A5C35
                  ))],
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
                      'Generator and UPS',
                      14,
                      700,
                      0xFF1F2937
                    ),
                    Bx(
                      pad: [
                        4,
                        8,
                        4,
                        8
                      ],
                      bg: 0xFFE8F5EE,
                      r: [
                        8
                      ],
                      child: T(
                        'Quotation',
                        12,
                        400,
                        0xFF0A5C35
                  ))],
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
                      'Continue',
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
