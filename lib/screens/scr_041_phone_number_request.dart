// GENERATED from the approved prototype: SCR-041 Phone Number Request
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr041PhoneNumberRequest extends StatelessWidget {
  const Scr041PhoneNumberRequest({super.key});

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
                mar: [
                  56,
                  0,
                  0,
                  0
                ],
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
                'Phone numbers are hidden by default. Ask Ali to share his number with you.',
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
                bg: 0xFFE8F5EE,
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'Chat and in-app calls stay available without a number.',
                  14,
                  400,
                  0xFF1F2937
            ))],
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
                      'Ask permission',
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
                      'Not now',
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
