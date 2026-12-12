// GENERATED from the approved prototype: SCR-167 Cancellation Policy
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr167CancellationPolicy extends StatelessWidget {
  const Scr167CancellationPolicy({super.key});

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
                'Cancellation and Refund Policy',
                20,
                700,
                0xFF1F2937
              ),
              T(
                'English and Urdu',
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
                              text: 'Before the worker arrives'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    Bx(
                      mar: [
                        4,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'Cancel for free.',
                        13,
                        400,
                        0xFF1F2937
              ))])),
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
                              text: 'After arrival'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    Bx(
                      mar: [
                        4,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'A penalty may apply. It is shown before you confirm.',
                        13,
                        400,
                        0xFF1F2937
              ))])),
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
                              text: 'Disputes'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    Bx(
                      mar: [
                        4,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'Support reviews the booking and records a decision.',
                        13,
                        400,
                        0xFF1F2937
            ))]))],
            gap: 12
    ))]);
  }
}
