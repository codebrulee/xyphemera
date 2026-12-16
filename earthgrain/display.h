#pragma once
#include <opxy/page_header.hpp>

namespace earthgrain {
// Matches resources.display in definition.json: paths, points, nodes, texts,
// palette. tools/make_panel.py writes both and names every node (panel.h).
using Frame = opxy::draw::Frame<4, 64, 494, 16, 16>;

// A grain on Spring's orbit: when it began (Q10 seconds since the screen began), how
// long it lasts (Q10 seconds; 0: unused) and where in the cycle it began (Q16).
struct Mark {
    opxy::u32 born;
    opxy::u16 length;
    opxy::u16 phase;
};

// A pressure system on Weather's map, from one imagined grain: how far back in the
// recording it came from and where it sits in the stereo field (Q15, -1 to 1), when it
// began and how long its grain is (Q10 s), its tilt and stretch, its pitch's latitude
// (tenths) and whether it plays backwards (drifting west).
struct System {
    opxy::i16 back, pan;
    opxy::u32 born;
    opxy::u16 length;
    opxy::i16 tilt;   // tenths
    opxy::u16 stretch;  // Q10, 1.2 to 2.5
    opxy::i16 pitch_lat;
    opxy::u16 backward;
    opxy::u16 spare;
};

// Everything the screen keeps between frames. Times are Q10 seconds since the
// screen began; angles tenths of a degree (Q10 where named).
struct DisplayState {
    opxy::draw::PageHeader header;
    opxy::u32 ready;
    opxy::u32 now;
    opxy::u32 random;     // xorshift, for the imagined grains
    opxy::u32 mode;       // the mode last drawn
    opxy::i32 wobble;     // the globe's nod with Drift, Q10 tenths
    opxy::i32 spin;       // the globe's turn, Q10 tenths: a new Pitch set turns it, Drift drifts it (Earthshine's)
    opxy::i32 spin_target;  // where the turn is heading (it coasts there, as Earthshine's)
    opxy::u32 last_choices;  // the Pitch set as last seen: each set's step turns the globe an eighth
    opxy::i32 sway;       // Droop's slow sway (Cloud), Q15 of its 4 s
    opxy::u32 key;        // the outlines' next key
    opxy::i32 day_radius; // the radius the day side was last drawn at
    // Spring: its cycle (2^32 a turn), when its next grain is due (Q16 s) and its grains.
    opxy::u32 spring_phase;
    opxy::i32 spring_wait;
    opxy::i32 radius;          // the globe's radius, whole px: smaller with more Space (Earthshine's Dry, reversed)
    opxy::i32 shown_slots[8];  // the controls as the screens show them (Q15), eased as Earthshine's
    opxy::u32 orbit_shown;  // the moon's turn as shown (2^32 a turn): never faster than once in 6 s
    Mark marks[48];
    opxy::u32 marks_next;
    // Cloud: when the next grain is due (Q10) and its systems.
    opxy::i32 due;
    System systems[16];
    opxy::u32 systems_next;
    opxy::u32 cloud_turn;  // 1 once Weather's field and knobs are under way (0: snap to them)
    opxy::u32 bg_time;     // the background's own time, Q15 s (it runs at Activity's speed)
    opxy::i32 eased[6];    // the knobs' looks, eased (cloud_screen's kEase...)
    // The pressure over a 24 x 24 grid across the disc, Q12: as shown (eased) and as it should be.
    opxy::i16 field[25 * 25];
    opxy::i16 field_target[25 * 25];
    // Satellite (Stretch): the recording's newest moment and the play point (Q10 s),
    // and the play point as shown: running forward to a jump over 0.45 s.
    opxy::i32 write, head, shown, leap_from;
    opxy::u32 leap_at;
    opxy::u32 leaping;
    // Slice: the slice being shown (when it began, how long it lasts, Q10 s), its piece,
    // the next slice's wait (Q10 s) and the sound's slice count.
    opxy::u32 slice_born;
    opxy::i32 slice_length, slice_wait;
    opxy::u32 piece, slice, slice_shown;
    opxy::i32 plate_spin;  // Plates: the globe's turn, Q10 tenths
    // Satellite: the grains' phase (Q16 of a grain; voice k a quarter behind voice k - 1) and
    // each satellite's run over the ground (Q4 tenths).
    opxy::u32 sat_phase;
    opxy::i32 sat_run[4];
};
}
