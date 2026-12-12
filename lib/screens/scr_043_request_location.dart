// GENERATED from the approved prototype: SCR-043 Request Location
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr043RequestLocation extends StatelessWidget {
  const Scr043RequestLocation({super.key});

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
                      'Step 2 of 5 • Location',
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
                  bg: 0xFFE5E7EB,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFFE5E7EB,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFFE5E7EB,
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
                'Where is the job?',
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
                  'Workers near this point will be notified',
                  13,
                  400,
                  0xFF6B7280
        ))])),
        Bx(
          pad: [
            12,
            16,
            0,
            16
          ],
          child: Rw(
            [
              Bx(
                pad: [
                  9,
                  14,
                  9,
                  14
                ],
                bg: 0xFFE8F5EE,
                r: [
                  18
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 11l9-8 9 8M5 10v10h14V10"/></svg>''',
                        w: 16,
                        h: 16
                    )),
                    T(
                      'Home',
                      13,
                      600,
                      0xFF0A5C35
                  )],
                  gap: 6,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  9,
                  14,
                  9,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFD1D5DB
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="7" width="18" height="13" rx="2"/><path d="M9 7V5h6v2M3 13h18"/></svg>''',
                        w: 16,
                        h: 16
                    )),
                    T(
                      'Work',
                      13,
                      600,
                      0xFF374151
                  )],
                  gap: 6,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  9,
                  14,
                  9,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFD1D5DB
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 6l6-2 6 2 6-2v14l-6 2-6-2-6 2zM9 4v14M15 6v14"/></svg>''',
                        w: 16,
                        h: 16
                    )),
                    T(
                      'Pick on map',
                      13,
                      600,
                      0xFF374151
                  )],
                  gap: 6,
                  ax: 'center'
            ))],
            gap: 8,
            ax: 'center'
        )),
        Bx(
          mar: [
            12,
            0,
            0,
            0
          ],
          child: Cl(
            [
              Bx(
                h: 250,
                mar: [
                  0,
                  16,
                  0,
                  16
                ],
                r: [
                  16
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                clip: true,
                child: Cl(
                  [
                    Sv(
                      r'''<svg width="100%" height="100%" viewBox="0 0 358 250" preserveAspectRatio="xMidYMid slice" style="position:absolute;inset:0"><rect width="358" height="250" fill="#F2F0E9"/><rect x="20" y="20" width="90" height="70" rx="6" fill="#E4E1D6"/><rect x="130" y="20" width="80" height="70" rx="6" fill="#E4E1D6"/><rect x="240" y="20" width="98" height="70" rx="6" fill="#E4E1D6"/><rect x="20" y="130" width="90" height="80" rx="6" fill="#CDE7C9"/><rect x="240" y="130" width="98" height="80" rx="6" fill="#E4E1D6"/><rect x="0" y="104" width="358" height="12" fill="#fff"/><rect x="0" y="222" width="358" height="12" fill="#fff"/><rect x="116" y="0" width="12" height="250" fill="#fff"/><rect x="222" y="0" width="12" height="250" fill="#fff"/><rect x="0" y="108" width="358" height="8" fill="#FDE5A0" opacity=".0"/><circle cx="170" cy="112" r="40" fill="#0E7C46" fill-opacity=".14"/><ellipse cx="170" cy="122" rx="8" ry="3" fill="#000" fill-opacity=".25"/><path d="M170 122C156 104 150 96 150 86a20 20 0 0 1 40 0c0 10-6 18-20 36z" fill="#0E7C46" stroke="#fff" stroke-width="2"/><circle cx="170" cy="86" r="7" fill="#fff"/></svg>'''
        )]))])),
        Bx(
          pad: [
            12,
            14,
            12,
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
            14
          ],
          bd: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              Bx(
                w: 40,
                h: 40,
                bg: 0xFFE8F5EE,
                r: [
                  12
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 21s-7-6-7-11a7 7 0 0 1 14 0c0 5-7 11-7 11z"/><circle cx="12" cy="10" r="2.5"/></svg>''',
                        w: 22,
                        h: 22
                  ))],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            15,
                            700,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'Block R, Johar Town'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Lahore, Punjab • House 24, near the park',
                      12,
                      400,
                      0xFF6B7280
              )])),
              T(
                'Edit',
                13,
                600,
                0xFF0E7C46
            )],
            gap: 12,
            ax: 'center'
        )),
        Bx(
          mar: [
            10,
            16,
            0,
            16
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M8.5 12l2.5 2.5 4.5-5"/></svg>''',
                  w: 16,
                  h: 16
              )),
              T(
                'Your exact address is shared only with the worker you book.',
                12,
                400,
                0xFF6B7280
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
                      'Continue',
                      15,
                      600,
                      0xFFFFFFFF
                    ),
                    Nf(
                      Sv(
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>''',
                        w: 20,
                        h: 20
                  ))],
                  gap: 10,
                  ax: 'center',
                  mx: 'center'
    ))]))]);
  }
}
