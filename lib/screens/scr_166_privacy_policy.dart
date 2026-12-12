// GENERATED from the approved prototype: SCR-166 Privacy Policy
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr166PrivacyPolicy extends StatelessWidget {
  const Scr166PrivacyPolicy({super.key});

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
                'Privacy Policy',
                20,
                700,
                0xFF1F2937
              ),
              T(
                'Version 1.2 • 05 Dec 2026',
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
                              text: 'Location'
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
                        'Used only for search and, with consent, during an active booking.',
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
                              text: 'Data we keep'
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
                        'Chat 2 years, tracking points 30 days, payment evidence 5 years.',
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
                              text: 'Your rights'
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
                        'Export or delete your data from Settings.',
                        13,
                        400,
                        0xFF1F2937
            ))]))],
            gap: 12
    ))]);
  }
}
