// GENERATED from the approved prototype: SCR-082 Share Live Location
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr082ShareLiveLocation extends StatelessWidget {
  const Scr082ShareLiveLocation({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFF4F7F5,
      children: [
        Fx(
          100,
          Bx(
            bg: 0xFFF4F7F5
        )),
        Bx(
          pad: [
            16,
            16,
            28,
            16
          ],
          r: [
            20,
            20,
            0,
            0
          ],
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              T(
                'Share live location',
                20,
                700,
                0xFF1F2937
              ),
              T(
                'Booking: Fan repair, today 5:00 pm',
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
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'Until the job ends',
                  14,
                  400,
                  0xFFFFFFFF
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
                  '1 hour',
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
                  '15 minutes',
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
                bg: 0xFFE8F5EE,
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'Only Sana Malik can see you, from 4:00 pm until you arrive. You can pause any time.',
                  14,
                  400,
                  0xFF1F2937
              )),
              Bx(
                h: 52,
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'Start sharing',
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
