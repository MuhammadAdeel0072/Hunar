// GENERATED from the approved prototype: SCR-050 Request Expired
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr050RequestExpired extends StatelessWidget {
  const Scr050RequestExpired({super.key});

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
                  64,
                  0,
                  0,
                  0
                ],
                bg: 0xFFFFF3D6,
                r: [
                  999
                ],
                child: Rw(
                  [
                    T(
                      '0:00',
                      40,
                      700,
                      0xFF8A5200,
                      ta: 'center'
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              T(
                'No offers yet',
                20,
                700,
                0xFF1F2937,
                ta: 'center'
              ),
              T(
                'Your request expired after 15 minutes. You can raise your price or post it again.',
                14,
                400,
                0xFF6B7280,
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
                              text: 'Fan repair'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Your price Rs. 400 • 9 workers notified',
                      12,
                      400,
                      0xFF6B7280
            )]))],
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
                      'Raise price and repost',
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
                      'Cancel request',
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
