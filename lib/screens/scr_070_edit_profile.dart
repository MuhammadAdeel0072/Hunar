// GENERATED from the approved prototype: SCR-070 Edit Profile
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr070EditProfile extends StatelessWidget {
  const Scr070EditProfile({super.key});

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
                w: 88,
                h: 88,
                bg: 0xFFE8F5EE,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'S',
                      30,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              T(
                'Change photo',
                14,
                600,
                0xFF0E7C46
            )],
            gap: 12,
            ax: 'center'
        )),
        Bx(
          pad: [
            0,
            16,
            16,
            16
          ],
          child: Cl(
            [
              T(
                'Full name',
                12,
                400,
                0xFF6B7280
              ),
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
                      'Sana Malik',
                      14,
                      400,
                      0xFF1F2937
                  )],
                  gap: 0,
                  ax: 'center'
              )),
              T(
                'Mobile number',
                12,
                400,
                0xFF6B7280
              ),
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
                      '+92 300 1234567 (verified)',
                      14,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center'
              )),
              T(
                'Language',
                12,
                400,
                0xFF6B7280
              ),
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
                      'English',
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'v',
                      14,
                      400,
                      0xFF1F2937
                  )],
                  gap: 0,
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
                      'Save changes',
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
