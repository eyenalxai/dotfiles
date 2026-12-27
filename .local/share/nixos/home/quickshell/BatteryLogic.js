// Pure battery level helpers shared by the Quickshell bar and Bun tests.
// Quickshell 0.3.2 exposes UPower percentage as a 0..1 fraction.

const LOW_THRESHOLD = 0.30;

// Material Design battery glyphs at 10% steps. 100% is a dedicated glyph and
// charging codepoints are non-monotonic, so both tables are explicit.
const DISCHARGE_GLYPHS = {
    10: "\u{f007a}",
    20: "\u{f007b}",
    30: "\u{f007c}",
    40: "\u{f007d}",
    50: "\u{f007e}",
    60: "\u{f007f}",
    70: "\u{f0080}",
    80: "\u{f0081}",
    90: "\u{f0082}",
};

const CHARGING_GLYPHS = {
    10: "\u{f089c}",
    20: "\u{f0086}",
    30: "\u{f0087}",
    40: "\u{f0088}",
    50: "\u{f089d}",
    60: "\u{f0089}",
    70: "\u{f089e}",
    80: "\u{f008a}",
    90: "\u{f008b}",
};

function clampFraction(level) {
    const value = Number(level);
    if (!Number.isFinite(value)) {
        return 0;
    }
    return Math.max(0, Math.min(1, value));
}

function glyph(level, charging) {
    const fraction = clampFraction(level);
    if (fraction >= 1) {
        return charging ? "\u{f0085}" : "\u{f0079}";
    }
    const percent = Math.round(fraction * 100);
    if (percent < 5) {
        return charging ? "\u{f089f}" : "\u{f008e}";
    }
    const bucket = Math.min(90, 10 * Math.round(percent / 10));
    return charging ? CHARGING_GLYPHS[bucket] : DISCHARGE_GLYPHS[bucket];
}

function isLow(level) {
    return Number.isFinite(level) && level >= 0 && level < LOW_THRESHOLD;
}

function percentForAlert(level) {
    const fraction = clampFraction(level);
    // The epsilon corrects binary rounding, e.g. 0.29 * 100 = 28.999....
    const floored = Math.floor(fraction * 100 + 1e-9);
    // The largest double below 0.30 floors to 30 after the epsilon; cap it at 29.
    return fraction < LOW_THRESHOLD ? Math.min(29, floored) : floored;
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = { glyph, isLow, percentForAlert };
}
