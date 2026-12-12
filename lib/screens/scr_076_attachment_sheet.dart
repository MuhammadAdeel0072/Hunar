// GENERATED from the approved prototype: SCR-076 Attachment Sheet
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr076AttachmentSheet extends StatelessWidget {
  const Scr076AttachmentSheet({super.key});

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
                  Bx(
                    pad: [
                      14,
                      12,
                      14,
                      12
                    ],
                    bg: 0xFF0E7C46,
                    child: Rw(
                      [
                        Nf(
                          Sv(
                            r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg>''',
                            w: 26,
                            h: 26
                        )),
                        Nf(
                          Bx(
                            w: 42,
                            h: 42,
                            bg: 0xFFE8F5EE,
                            r: [
                              999
                            ],
                            child: Rw(
                              [
                                T(
                                  'A',
                                  14,
                                  700,
                                  0xFF0A5C35
                              )],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                        ))),
                        Fx(
                          100,
                          Cl(
                            [
                              Rw(
                                [
                                  T(
                                    'Ali Raza',
                                    16,
                                    700,
                                    0xFFFFFFFF
                                  ),
                                  Nf(
                                    Sv(
                                      r'''<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="#CFE8D9" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M8 12l3 3 5-6"/></svg>''',
                                      w: 15,
                                      h: 15
                                ))],
                                gap: 6,
                                ax: 'center'
                              ),
                              T(
                                'online',
                                12,
                                400,
                                0xFFCFE8D9
                        )])),
                        Nf(
                          Sv(
                            r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="6" width="13" height="12" rx="2"/><path d="M16 10l5-3v10l-5-3z"/></svg>''',
                            w: 24,
                            h: 24
                        )),
                        Bx(
                          w: 6
                        ),
                        Nf(
                          Sv(
                            r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z"/></svg>''',
                            w: 22,
                            h: 22
                        )),
                        Bx(
                          w: 2
                        ),
                        Nf(
                          Sv(
                            r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/></svg>''',
                            w: 22,
                            h: 22
                      ))],
                      gap: 10,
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
                    bdB: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: Rw(
                      [
                        Bx(
                          pad: [
                            3,
                            9,
                            3,
                            9
                          ],
                          bg: 0xFFE8F5EE,
                          r: [
                            10
                          ],
                          child: T(
                            'Confirmed',
                            12.5,
                            700,
                            0xFF0A5C35
                        )),
                        Fx(
                          100,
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
                              )]),
                              TextSpan(
                                text: ' • Rs. 450 • Today, 5:00 pm'
                            )],
                            12.5,
                            400,
                            0xFF374151
                        )),
                        T(
                          'Details',
                          12.5,
                          600,
                          0xFF0E7C46
                      )],
                      gap: 10,
                      ax: 'center'
                  )),
                  Fx(
                    100,
                    Bx(
                      pad: [
                        12,
                        12,
                        12,
                        12
                      ],
                      bg: 0xFFE9F1EB,
                      child: Cl(
                        [
                          Al(
                            'center',
                            Bx(
                              pad: [
                                4,
                                12,
                                4,
                                12
                              ],
                              bg: 0xFFFFFFFF,
                              r: [
                                10
                              ],
                              child: T(
                                'Today',
                                11.5,
                                400,
                                0xFF6B7280
                          ))),
                          Al(
                            'start',
                            Bx(
                              maxWf: 0.78,
                              pad: [
                                8,
                                12,
                                6,
                                12
                              ],
                              bg: 0xFFFFFFFF,
                              r: [
                                4,
                                14,
                                14,
                                14
                              ],
                              child: Cl(
                                [
                                  T(
                                    'Salam, I can come at 5 pm today.',
                                    14.5,
                                    400,
                                    0xFF1F2937,
                                    h: 1.35
                                  ),
                                  Bx(
                                    mar: [
                                      2,
                                      0,
                                      0,
                                      0
                                    ],
                                    child: T(
                                      '10:38',
                                      10.5,
                                      400,
                                      0xFF6B7280,
                                      ta: 'right'
                          ))]))),
                          Al(
                            'end',
                            Bx(
                              maxWf: 0.78,
                              pad: [
                                8,
                                12,
                                6,
                                12
                              ],
                              bg: 0xFFD8F3DF,
                              r: [
                                14,
                                4,
                                14,
                                14
                              ],
                              child: Cl(
                                [
                                  T(
                                    'Fine. My fan makes a noise at night.',
                                    14.5,
                                    400,
                                    0xFF1F2937,
                                    h: 1.35
                                  ),
                                  Bx(
                                    mar: [
                                      2,
                                      0,
                                      0,
                                      0
                                    ],
                                    child: Rw(
                                      [
                                        T(
                                          '10:39',
                                          10.5,
                                          400,
                                          0xFF6B7280
                                        ),
                                        Nf(
                                          Sv(
                                            r'''<svg width="18" height="12" viewBox="0 0 18 12" fill="none" stroke="#34B7F1" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 6.5l3.5 3.5L11 2M7 9.5l1 1L15 2"/></svg>''',
                                            w: 18,
                                            h: 12
                                      ))],
                                      gap: 4,
                                      ax: 'center',
                                      mx: 'end'
                        ))])))],
                        gap: 8
                  ))),
                  Bx(
                    pad: [
                      8,
                      10,
                      14,
                      10
                    ],
                    bg: 0xFFE9F1EB,
                    child: Rw(
                      [
                        Nf(
                          Bx(
                            w: 46,
                            h: 46,
                            bg: 0xFFFFFFFF,
                            r: [
                              999
                            ],
                            child: Rw(
                              [
                                Nf(
                                  Sv(
                                    r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>''',
                                    w: 24,
                                    h: 24
                              ))],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                        ))),
                        Fx(
                          100,
                          Bx(
                            h: 46,
                            pad: [
                              0,
                              14,
                              0,
                              14
                            ],
                            bg: 0xFFFFFFFF,
                            r: [
                              24
                            ],
                            child: Rw(
                              [
                                Fx(
                                  100,
                                  T(
                                    'Message',
                                    15,
                                    400,
                                    0xFF6B7280
                                )),
                                Nf(
                                  Sv(
                                    r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M8 14c1 1.5 2.3 2 4 2s3-.5 4-2M9 9.5h.01M15 9.5h.01" /></svg>''',
                                    w: 22,
                                    h: 22
                                )),
                                Nf(
                                  Sv(
                                    r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 8h4l2-3h6l2 3h4v11H3z"/><circle cx="12" cy="13" r="3.5"/></svg>''',
                                    w: 22,
                                    h: 22
                              ))],
                              gap: 10,
                              ax: 'center'
                        ))),
                        Nf(
                          Bx(
                            w: 46,
                            h: 46,
                            bg: 0xFF0E7C46,
                            r: [
                              999
                            ],
                            child: Rw(
                              [
                                Nf(
                                  Sv(
                                    r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="3" width="6" height="12" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/></svg>''',
                                    w: 22,
                                    h: 22
                              ))],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                      )))],
                      gap: 8,
                      ax: 'center'
                ))],
                gap: 0
              ),
              Ps(
                Bx(
                  bg: 0x73000000
                ),
                l: 0,
                t: 0,
                r: 0,
                b: 0
              ),
              Ps(
                Bx(
                  pad: [
                    10,
                    4,
                    20,
                    4
                  ],
                  bg: 0xFFFFFFFF,
                  r: [
                    24,
                    24,
                    0,
                    0
                  ],
                  child: Cl(
                    [
                      Ctr(
                        Bx(
                          w: 40,
                          h: 4,
                          mar: [
                            0,
                            0,
                            18,
                            0
                          ],
                          bg: 0xFFDADCE0,
                          r: [
                            2
                      ])),
                      Bx(
                        pad: [
                          8,
                          12,
                          8,
                          12
                        ],
                        child: Gd(
                          4,
                          [
                            Cl(
                              [
                                Ctr(
                                  Bx(
                                    w: 58,
                                    h: 58,
                                    mar: [
                                      0,
                                      0,
                                      8,
                                      0
                                    ],
                                    bg: 0xFF5B5BD6,
                                    r: [
                                      999
                                    ],
                                    child: Rw(
                                      [
                                        Nf(
                                          Sv(
                                            r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M7 3h7l5 5v13H7z"/><path d="M14 3v5h5M10 13h6M10 17h6"/></svg>''',
                                            w: 26,
                                            h: 26
                                      ))],
                                      gap: 0,
                                      ax: 'center',
                                      mx: 'center'
                                ))),
                                T(
                                  'Document',
                                  12,
                                  500,
                                  0xFF374151,
                                  ta: 'center'
                            )]),
                            Cl(
                              [
                                Ctr(
                                  Bx(
                                    w: 58,
                                    h: 58,
                                    mar: [
                                      0,
                                      0,
                                      8,
                                      0
                                    ],
                                    bg: 0xFFE5484D,
                                    r: [
                                      999
                                    ],
                                    child: Rw(
                                      [
                                        Nf(
                                          Sv(
                                            r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 8h4l2-3h6l2 3h4v11H3z"/><circle cx="12" cy="13" r="3.5"/></svg>''',
                                            w: 26,
                                            h: 26
                                      ))],
                                      gap: 0,
                                      ax: 'center',
                                      mx: 'center'
                                ))),
                                T(
                                  'Camera',
                                  12,
                                  500,
                                  0xFF374151,
                                  ta: 'center'
                            )]),
                            Cl(
                              [
                                Ctr(
                                  Bx(
                                    w: 58,
                                    h: 58,
                                    mar: [
                                      0,
                                      0,
                                      8,
                                      0
                                    ],
                                    bg: 0xFF8E5CF0,
                                    r: [
                                      999
                                    ],
                                    child: Rw(
                                      [
                                        Nf(
                                          Sv(
                                            r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="16" rx="2"/><circle cx="9" cy="10" r="2"/><path d="M3 17l5-4 4 3 3-2 6 4"/></svg>''',
                                            w: 26,
                                            h: 26
                                      ))],
                                      gap: 0,
                                      ax: 'center',
                                      mx: 'center'
                                ))),
                                T(
                                  'Gallery',
                                  12,
                                  500,
                                  0xFF374151,
                                  ta: 'center'
                            )]),
                            Cl(
                              [
                                Ctr(
                                  Bx(
                                    w: 58,
                                    h: 58,
                                    mar: [
                                      0,
                                      0,
                                      8,
                                      0
                                    ],
                                    bg: 0xFFF76B15,
                                    r: [
                                      999
                                    ],
                                    child: Rw(
                                      [
                                        Nf(
                                          Sv(
                                            r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="6" width="13" height="12" rx="2"/><path d="M16 10l5-3v10l-5-3z"/></svg>''',
                                            w: 26,
                                            h: 26
                                      ))],
                                      gap: 0,
                                      ax: 'center',
                                      mx: 'center'
                                ))),
                                T(
                                  'Video',
                                  12,
                                  500,
                                  0xFF374151,
                                  ta: 'center'
                            )]),
                            Cl(
                              [
                                Ctr(
                                  Bx(
                                    w: 58,
                                    h: 58,
                                    mar: [
                                      0,
                                      0,
                                      8,
                                      0
                                    ],
                                    bg: 0xFFE5833A,
                                    r: [
                                      999
                                    ],
                                    child: Rw(
                                      [
                                        Nf(
                                          Sv(
                                            r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="3" width="6" height="12" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/></svg>''',
                                            w: 26,
                                            h: 26
                                      ))],
                                      gap: 0,
                                      ax: 'center',
                                      mx: 'center'
                                ))),
                                T(
                                  'Voice note',
                                  12,
                                  500,
                                  0xFF374151,
                                  ta: 'center'
                            )]),
                            Cl(
                              [
                                Ctr(
                                  Bx(
                                    w: 58,
                                    h: 58,
                                    mar: [
                                      0,
                                      0,
                                      8,
                                      0
                                    ],
                                    bg: 0xFF12A150,
                                    r: [
                                      999
                                    ],
                                    child: Rw(
                                      [
                                        Nf(
                                          Sv(
                                            r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 21s-7-6-7-11a7 7 0 0 1 14 0c0 5-7 11-7 11z"/><circle cx="12" cy="10" r="2.5"/></svg>''',
                                            w: 26,
                                            h: 26
                                      ))],
                                      gap: 0,
                                      ax: 'center',
                                      mx: 'center'
                                ))),
                                T(
                                  'Location',
                                  12,
                                  500,
                                  0xFF374151,
                                  ta: 'center'
                            )]),
                            Cl(
                              [
                                Ctr(
                                  Bx(
                                    w: 58,
                                    h: 58,
                                    mar: [
                                      0,
                                      0,
                                      8,
                                      0
                                    ],
                                    bg: 0xFF0E7C46,
                                    r: [
                                      999
                                    ],
                                    child: Rw(
                                      [
                                        Nf(
                                          Sv(
                                            r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="3"/><path d="M12 3v3M12 18v3M3 12h3M18 12h3"/><circle cx="12" cy="12" r="8"/></svg>''',
                                            w: 26,
                                            h: 26
                                      ))],
                                      gap: 0,
                                      ax: 'center',
                                      mx: 'center'
                                ))),
                                T(
                                  'Live location',
                                  12,
                                  500,
                                  0xFF374151,
                                  ta: 'center'
                            )]),
                            Cl(
                              [
                                Ctr(
                                  Bx(
                                    w: 58,
                                    h: 58,
                                    mar: [
                                      0,
                                      0,
                                      8,
                                      0
                                    ],
                                    bg: 0xFF0091FF,
                                    r: [
                                      999
                                    ],
                                    child: Rw(
                                      [
                                        Nf(
                                          Sv(
                                            r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.5-7 8-7s8 3 8 7"/></svg>''',
                                            w: 26,
                                            h: 26
                                      ))],
                                      gap: 0,
                                      ax: 'center',
                                      mx: 'center'
                                ))),
                                T(
                                  'Contact',
                                  12,
                                  500,
                                  0xFF374151,
                                  ta: 'center'
                          )])],
                          gap: 8,
                          rgap: 20
                      )),
                      Bx(
                        mar: [
                          14,
                          16,
                          0,
                          16
                        ],
                        child: T(
                          'Images up to 10 MB, videos 50 MB, documents 25 MB',
                          11.5,
                          400,
                          0xFF6B7280,
                          ta: 'center'
                ))])),
                l: 0,
                r: 0,
                b: 0
            )],
            clip: true
    ))]);
  }
}
