// GENERATED from the approved prototype: SCR-023 Location Picker
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr023LocationPicker extends StatelessWidget {
  const Scr023LocationPicker({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFFFFFFF,
      children: [
        Fx(
          100,
          St(
            [
              Cl(
                [
                  Sv(
                    r'''<svg width="100%" height="100%" viewBox="0 0 390 610" preserveAspectRatio="xMidYMid slice" style="position:absolute;inset:0"><rect width="390" height="610" fill="#F2F0E9"></rect><rect x="16" y="16" width="38" height="37" rx="2" fill="#E7E4DA"></rect><rect x="16" y="57" width="38" height="37" rx="2" fill="#E7E4DA"></rect><rect x="16" y="126" width="38" height="34" rx="2" fill="#E2DFD4"></rect><rect x="16" y="164" width="38" height="34" rx="2" fill="#E2DFD4"></rect><rect x="16" y="231" width="38" height="40" rx="2" fill="#E2DFD4"></rect><rect x="16" y="274" width="38" height="40" rx="2" fill="#E7E4DA"></rect><rect x="16" y="346" width="38" height="37" rx="2" fill="#E7E4DA"></rect><rect x="16" y="387" width="38" height="37" rx="2" fill="#E2DFD4"></rect><rect x="16" y="456" width="38" height="27" rx="2" fill="#E2DFD4"></rect><rect x="16" y="487" width="38" height="27" rx="2" fill="#E7E4DA"></rect><rect x="16" y="546" width="38" height="48" rx="2" fill="#E2DFD4"></rect><rect x="86" y="57" width="42" height="37" rx="2" fill="#EBE8DE"></rect><rect x="132" y="16" width="42" height="37" rx="2" fill="#E7E4DA"></rect><rect x="132" y="57" width="42" height="37" rx="2" fill="#E7E4DA"></rect><rect x="86" y="126" width="42" height="34" rx="2" fill="#E7E4DA"></rect><rect x="86" y="164" width="42" height="34" rx="2" fill="#E2DFD4"></rect><rect x="132" y="126" width="42" height="34" rx="2" fill="#E2DFD4"></rect><rect x="132" y="164" width="42" height="34" rx="2" fill="#E2DFD4"></rect><rect x="86" y="231" width="42" height="40" rx="2" fill="#E7E4DA"></rect><rect x="86" y="274" width="42" height="40" rx="2" fill="#E2DFD4"></rect><rect x="132" y="231" width="42" height="40" rx="2" fill="#E2DFD4"></rect><rect x="132" y="274" width="42" height="40" rx="2" fill="#E7E4DA"></rect><rect x="86" y="346" width="42" height="37" rx="2" fill="#E2DFD4"></rect><rect x="86" y="387" width="42" height="37" rx="2" fill="#EBE8DE"></rect><rect x="132" y="346" width="42" height="37" rx="2" fill="#EBE8DE"></rect><rect x="132" y="387" width="42" height="37" rx="2" fill="#E7E4DA"></rect><rect x="86" y="487" width="42" height="27" rx="2" fill="#E7E4DA"></rect><rect x="132" y="456" width="42" height="27" rx="2" fill="#EBE8DE"></rect><rect x="132" y="487" width="42" height="27" rx="2" fill="#EBE8DE"></rect><rect x="86" y="546" width="42" height="48" rx="2" fill="#EBE8DE"></rect><rect x="132" y="546" width="42" height="48" rx="2" fill="#E7E4DA"></rect><rect x="206" y="16" width="42" height="37" rx="2" fill="#EBE8DE"></rect><rect x="206" y="57" width="42" height="37" rx="2" fill="#EBE8DE"></rect><rect x="252" y="16" width="42" height="37" rx="2" fill="#EBE8DE"></rect><rect x="252" y="57" width="42" height="37" rx="2" fill="#E2DFD4"></rect><rect x="206" y="126" width="42" height="34" rx="2" fill="#E2DFD4"></rect><rect x="206" y="164" width="42" height="34" rx="2" fill="#EBE8DE"></rect><rect x="252" y="126" width="42" height="34" rx="2" fill="#EBE8DE"></rect><rect x="252" y="164" width="42" height="34" rx="2" fill="#E2DFD4"></rect><rect x="206" y="274" width="42" height="40" rx="2" fill="#E7E4DA"></rect><rect x="252" y="274" width="42" height="40" rx="2" fill="#E2DFD4"></rect><rect x="206" y="346" width="42" height="37" rx="2" fill="#E2DFD4"></rect><rect x="206" y="387" width="42" height="37" rx="2" fill="#E2DFD4"></rect><rect x="252" y="346" width="42" height="37" rx="2" fill="#E2DFD4"></rect><rect x="206" y="456" width="42" height="27" rx="2" fill="#EBE8DE"></rect><rect x="252" y="456" width="42" height="27" rx="2" fill="#EBE8DE"></rect><rect x="252" y="487" width="42" height="27" rx="2" fill="#E2DFD4"></rect><rect x="206" y="546" width="42" height="48" rx="2" fill="#E7E4DA"></rect><rect x="252" y="546" width="42" height="48" rx="2" fill="#EBE8DE"></rect><rect x="326" y="16" width="48" height="37" rx="2" fill="#E7E4DA"></rect><rect x="326" y="57" width="48" height="37" rx="2" fill="#EBE8DE"></rect><rect x="326" y="126" width="48" height="34" rx="2" fill="#EBE8DE"></rect><rect x="326" y="164" width="48" height="34" rx="2" fill="#EBE8DE"></rect><rect x="326" y="387" width="48" height="37" rx="2" fill="#EBE8DE"></rect><rect x="326" y="487" width="48" height="27" rx="2" fill="#EBE8DE"></rect><rect x="84" y="228" width="92" height="88" rx="8" fill="#CDE7C9"></rect><rect x="204" y="344" width="104" height="82" rx="8" fill="#CDE7C9"></rect><path d="M-10 500 L180 470 L400 520" fill="none" stroke="#AEDAF5" stroke-width="22" stroke-linecap="round"></path><path d="M0 110H390" stroke="#DAD6CA" stroke-width="14" fill="none"></path><path d="M0 110H390" stroke="#FFFFFF" stroke-width="11" fill="none"></path><path d="M0 215H390" stroke="#DAD6CA" stroke-width="14" fill="none"></path><path d="M0 215H390" stroke="#FFFFFF" stroke-width="11" fill="none"></path><path d="M0 440H390" stroke="#DAD6CA" stroke-width="14" fill="none"></path><path d="M0 440H390" stroke="#FFFFFF" stroke-width="11" fill="none"></path><path d="M70 0V610" stroke="#DAD6CA" stroke-width="14" fill="none"></path><path d="M70 0V610" stroke="#FFFFFF" stroke-width="11" fill="none"></path><path d="M190 0V610" stroke="#DAD6CA" stroke-width="14" fill="none"></path><path d="M190 0V610" stroke="#FFFFFF" stroke-width="11" fill="none"></path><path d="M310 0V610" stroke="#DAD6CA" stroke-width="14" fill="none"></path><path d="M310 0V610" stroke="#FFFFFF" stroke-width="11" fill="none"></path><path d="M0 330H390" stroke="#EBC463" stroke-width="21" fill="none"></path><path d="M0 330H390" stroke="#FDE5A0" stroke-width="18" fill="none"></path><path d="M0 40L390 110" stroke="#DAD6CA" stroke-width="12" fill="none"></path><path d="M0 40L390 110" stroke="#FFFFFF" stroke-width="9" fill="none"></path><text x="130" y="274" font-family="Inter,sans-serif" font-size="10" font-weight="500" fill="#4C7A4E" transform="rotate(0 130 274)" text-anchor="middle">Johar Park</text><text x="256" y="388" font-family="Inter,sans-serif" font-size="10" font-weight="500" fill="#4C7A4E" transform="rotate(0 256 388)" text-anchor="middle">Block R Park</text><text x="310" y="325" font-family="Inter,sans-serif" font-size="10" font-weight="600" fill="#8A6D1F" transform="rotate(0 310 325)" text-anchor="middle">Canal Road</text><text x="250" y="208" font-family="Inter,sans-serif" font-size="11" font-weight="600" fill="#3C4043" transform="rotate(0 250 208)" text-anchor="middle">Block R</text><text x="130" y="438" font-family="Inter,sans-serif" font-size="11" font-weight="600" fill="#3C4043" transform="rotate(0 130 438)" text-anchor="middle">Block P</text><text x="130" y="155" font-family="Inter,sans-serif" font-size="14" font-weight="700" fill="#202124" transform="rotate(0 130 155)" text-anchor="middle">Johar Town</text><text x="250" y="505" font-family="Inter,sans-serif" font-size="10" font-weight="500" fill="#3B7BA8" transform="rotate(-4 250 505)" text-anchor="middle">Canal</text><text x="66" y="175" font-family="Inter,sans-serif" font-size="9" font-weight="500" fill="#80868B" transform="rotate(-90 66 175)" text-anchor="middle">Main Blvd</text><text x="250" y="105" font-family="Inter,sans-serif" font-size="9" font-weight="500" fill="#80868B" transform="rotate(0 250 105)" text-anchor="middle">Street 12</text><circle cx="195" cy="262" r="46" fill="#0E7C46" fill-opacity=".14" stroke="#0E7C46" stroke-opacity=".35"></circle><ellipse cx="195" cy="272" rx="9" ry="3.5" fill="#000" fill-opacity=".25"></ellipse><path d="M195 272C178 250 170 240 170 227a25 25 0 0 1 50 0c0 13-8 23-25 45z" fill="#0E7C46" stroke="#fff" stroke-width="2"></path><circle cx="195" cy="227" r="9" fill="#fff"></circle></svg>'''
              )]),
              Ps(
                Bx(
                  h: 52,
                  pad: [
                    0,
                    16,
                    0,
                    16
                  ],
                  bg: 0xFFFFFFFF,
                  r: [
                    26
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#5F6368" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="11" cy="11" r="7"></circle><path d="M20 20l-4-4"></path></svg>''',
                          w: 22,
                          h: 22
                      )),
                      Fx(
                        100,
                        T(
                          'Search any place in Pakistan',
                          15,
                          400,
                          0xFF5F6368
                      )),
                      Nf(
                        Sv(
                          r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#5F6368" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"></path></svg>''',
                          w: 20,
                          h: 20
                    ))],
                    gap: 12,
                    ax: 'center'
                )),
                l: 12,
                t: 14,
                r: 12,
                h: 52
              ),
              Ps(
                Rw(
                  [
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
                      child: T(
                        'Johar Town',
                        13,
                        500,
                        0xFF1F2937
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
                      child: T(
                        'DHA',
                        13,
                        500,
                        0xFF1F2937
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
                      child: T(
                        'Gulberg',
                        13,
                        500,
                        0xFF1F2937
                  ))],
                  gap: 8,
                  ax: 'stretch'
                ),
                l: 12,
                t: 78
              ),
              Ps(
                Bx(
                  w: 44,
                  bg: 0xFFFFFFFF,
                  r: [
                    10
                  ],
                  child: Cl(
                    [
                      Bx(
                        h: 44,
                        bdB: [
                          1,
                          0xFFE5E7EB
                        ],
                        child: T(
                          '+',
                          22,
                          400,
                          0xFF5F6368,
                          h: 2,
                          ta: 'center'
                      )),
                      Bx(
                        h: 44,
                        child: T(
                          '−',
                          22,
                          400,
                          0xFF5F6368,
                          h: 2,
                          ta: 'center'
                ))])),
                t: 150,
                r: 16,
                w: 44
              ),
              Ps(
                Bx(
                  w: 52,
                  h: 52,
                  bg: 0xFFFFFFFF,
                  r: [
                    999
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="7"></circle><circle cx="12" cy="12" r="2.5" fill="#0E7C46"></circle><path d="M12 2v3M12 19v3M2 12h3M19 12h3"></path></svg>''',
                          w: 24,
                          h: 24
                    ))],
                    gap: 0,
                    ax: 'center',
                    mx: 'center'
                )),
                r: 16,
                b: 16,
                w: 52,
                h: 52
              ),
              Ps(
                Bx(
                  pad: [
                    1,
                    4,
                    1,
                    4
                  ],
                  bg: 0xCCFFFFFF,
                  r: [
                    3
                  ],
                  child: T(
                    'Map data © OpenStreetMap contributors',
                    10,
                    400,
                    0xFF5F6368
                )),
                l: 8,
                b: 4
            )],
            clip: true
        )),
        Bx(
          pad: [
            10,
            16,
            20,
            16
          ],
          mar: [
            -18,
            0,
            0,
            0
          ],
          bg: 0xFFFFFFFF,
          r: [
            20,
            20,
            0,
            0
          ],
          child: Cl(
            [
              Al(
                'center',
                Bx(
                  w: 40,
                  h: 4,
                  bg: 0xFFDADCE0,
                  r: [
                    2
              ])),
              Rw(
                [
                  Nf(
                    Sv(
                      r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 21s-7-6-7-11a7 7 0 0 1 14 0c0 5-7 11-7 11z"></path><circle cx="12" cy="10" r="2.5"></circle></svg>''',
                      w: 24,
                      h: 24
                  )),
                  Fx(
                    100,
                    Cl(
                      [
                        T(
                          'Block R, Johar Town',
                          16,
                          700,
                          0xFF1F2937
                        ),
                        T(
                          'Lahore, Punjab, Pakistan',
                          13,
                          400,
                          0xFF6B7280
                )]))],
                gap: 12
              ),
              Rw(
                [
                  Nf(
                    Sv(
                      r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"></circle><path d="M8 12l3 3 5-6"></path></svg>''',
                      w: 16,
                      h: 16
                  )),
                  T(
                    'GPS accuracy: 18 m',
                    12,
                    400,
                    0xFF0A5C35
                )],
                gap: 6,
                ax: 'center'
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
                  14
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    T(
                      'Landmark note (optional)',
                      14,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center'
              )),
              Bx(
                h: 54,
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'Confirm location',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 10
    ))]);
  }
}
