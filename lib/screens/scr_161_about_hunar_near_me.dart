// GENERATED from the approved prototype: SCR-161 About Hunar Near Me
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr161AboutHunarNearMe extends StatelessWidget {
  const Scr161AboutHunarNearMe({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0E7C46,
      children: [
        Bx(
          pad: [
            32,
            20,
            32,
            20
          ],
          bg: 0xFF0E7C46,
          child: Cl(
            [
              T(
                'Hunar Near Me',
                26,
                700,
                0xFFFFFFFF,
                ta: 'center'
              ),
              T(
                'Find trusted skilled professionals near you',
                20,
                400,
                0xFFFFFFFF,
                ta: 'center'
        )])),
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
                'Our mission',
                20,
                700,
                0xFF1F2937
              ),
              T(
                'We help people across Pakistan find trusted skilled workers nearby, and help workers build a reputation through verified jobs.',
                14,
                400,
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
                child: T(
                  'Version 1.1.0',
                  14,
                  400,
                  0xFF1F2937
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
                child: T(
                  'Terms and Conditions',
                  14,
                  400,
                  0xFF1F2937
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
                child: T(
                  'Privacy Policy',
                  14,
                  400,
                  0xFF1F2937
            ))],
            gap: 12
    ))]);
  }
}
