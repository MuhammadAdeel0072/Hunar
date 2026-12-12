// GENERATED from the approved prototype: SCR-048 Request Review
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr048RequestReview extends StatelessWidget {
  const Scr048RequestReview({super.key});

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
            0,
            16
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg>''',
                  w: 26,
                  h: 26
              )),
              Fx(
                100,
                Cl(
                  [
                    T(
                      'New request',
                      20,
                      700,
                      0xFF0A5C35
                    ),
                    T(
                      'Step 5 of 5 • Review',
                      12,
                      400,
                      0xFF6B7280
              )])),
              T(
                'Cancel',
                12,
                600,
                0xFF6B7280
            )],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            16,
            0,
            16
          ],
          child: Rw(
            [
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFF0E7C46,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFF0E7C46,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFF0E7C46,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFF0E7C46,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFF0E7C46,
                  r: [
                    3
            ]))],
            gap: 6,
            ax: 'center'
        )),
        Bx(
          pad: [
            16,
            16,
            0,
            16
          ],
          child: Cl(
            [
              T(
                'Review your request',
                19,
                700,
                0xFF1F2937
              ),
              Bx(
                mar: [
                  2,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Check everything before you send',
                  13,
                  400,
                  0xFF6B7280
        ))])),
        Bx(
          pad: [
            2,
            14,
            2,
            14
          ],
          mar: [
            12,
            16,
            0,
            16
          ],
          bg: 0xFFFFFFFF,
          r: [
            16
          ],
          bd: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              Bx(
                pad: [
                  12,
                  0,
                  12,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 88,
                      child: T(
                        'Service',
                        12,
                        400,
                        0xFF6B7280
                    )),
                    Fx(
                      100,
                      T(
                        'Electrician: Fan repair',
                        14,
                        500,
                        0xFF1F2937
                    )),
                    T(
                      'Edit',
                      13,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 12
              )),
              Bx(
                pad: [
                  12,
                  0,
                  12,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 88,
                      child: T(
                        'Problem',
                        12,
                        400,
                        0xFF6B7280
                    )),
                    Fx(
                      100,
                      T(
                        'Fan makes a loud noise and runs slowly',
                        14,
                        500,
                        0xFF1F2937
                    )),
                    T(
                      'Edit',
                      13,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 12
              )),
              Bx(
                pad: [
                  12,
                  0,
                  12,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 88,
                      child: T(
                        'Media',
                        12,
                        400,
                        0xFF6B7280
                    )),
                    Fx(
                      100,
                      T(
                        '2 photos, 1 voice note',
                        14,
                        500,
                        0xFF1F2937
                    )),
                    T(
                      'Edit',
                      13,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 12
              )),
              Bx(
                pad: [
                  12,
                  0,
                  12,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 88,
                      child: T(
                        'When',
                        12,
                        400,
                        0xFF6B7280
                    )),
                    Fx(
                      100,
                      T(
                        'Today, 3 pm to 6 pm',
                        14,
                        500,
                        0xFF1F2937
                    )),
                    T(
                      'Edit',
                      13,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 12
              )),
              Bx(
                pad: [
                  12,
                  0,
                  12,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    Bx(
                      w: 88,
                      child: T(
                        'Where',
                        12,
                        400,
                        0xFF6B7280
                    )),
                    Fx(
                      100,
                      T(
                        'Block R, Johar Town, Lahore',
                        14,
                        500,
                        0xFF1F2937
                    )),
                    T(
                      'Edit',
                      13,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 12
              )),
              Bx(
                pad: [
                  12,
                  0,
                  12,
                  0
                ],
                child: Rw(
                  [
                    Bx(
                      w: 88,
                      child: T(
                        'Your price',
                        12,
                        400,
                        0xFF6B7280
                    )),
                    Fx(
                      100,
                      T(
                        'Rs. 400',
                        20,
                        700,
                        0xFF0E7C46
                    )),
                    T(
                      'Edit',
                      13,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 12,
                  ax: 'center'
        ))])),
        Bx(
          pad: [
            10,
            12,
            10,
            12
          ],
          mar: [
            12,
            16,
            0,
            16
          ],
          bg: 0xFFE8F5EE,
          r: [
            12
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>''',
                  w: 18,
                  h: 18
              )),
              T(
                'Expires in 15 minutes if nobody accepts. You can repost or raise your price.',
                12.5,
                400,
                0xFF0A5C35
            )],
            gap: 8,
            ax: 'center'
        )),
        const Spacer(
        ),
        Bx(
          pad: [
            12,
            16,
            18,
            16
          ],
          bg: 0xFFFFFFFF,
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              Bx(
                h: 54,
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'Submit request',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'center'
    ))]))]);
  }
}
