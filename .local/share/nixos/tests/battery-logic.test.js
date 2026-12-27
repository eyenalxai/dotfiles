const { glyph, isLow, percentForAlert } = require("../home/quickshell/BatteryLogic.js");

const DISCHARGE = {
    0: "\u{f008e}",
    10: "\u{f007a}",
    20: "\u{f007b}",
    30: "\u{f007c}",
    40: "\u{f007d}",
    50: "\u{f007e}",
    60: "\u{f007f}",
    70: "\u{f0080}",
    80: "\u{f0081}",
    90: "\u{f0082}",
    100: "\u{f0079}",
};

const CHARGING = {
    0: "\u{f089f}",
    10: "\u{f089c}",
    20: "\u{f0086}",
    30: "\u{f0087}",
    40: "\u{f0088}",
    50: "\u{f089d}",
    60: "\u{f0089}",
    70: "\u{f089e}",
    80: "\u{f008a}",
    90: "\u{f008b}",
    100: "\u{f0085}",
};

describe("battery level glyph", () => {
    test("discharging uses empty outline below 5%, ten-percent steps, and full only at 100%", () => {
        expect(glyph(0.0, false)).toBe(DISCHARGE[0]);
        expect(glyph(0.04, false)).toBe(DISCHARGE[0]);
        expect(glyph(0.049, false)).toBe(DISCHARGE[0]);
        expect(glyph(0.05, false)).toBe(DISCHARGE[10]);
        expect(glyph(0.14, false)).toBe(DISCHARGE[10]);
        expect(glyph(0.146, false)).toBe(DISCHARGE[10]);
        expect(glyph(0.15, false)).toBe(DISCHARGE[20]);
        expect(glyph(0.29, false)).toBe(DISCHARGE[30]);
        expect(glyph(0.30, false)).toBe(DISCHARGE[30]);
        expect(glyph(0.55, false)).toBe(DISCHARGE[60]);
        expect(glyph(0.84, false)).toBe(DISCHARGE[80]);
        expect(glyph(0.849, false)).toBe(DISCHARGE[80]);
        expect(glyph(0.85, false)).toBe(DISCHARGE[90]);
        expect(glyph(0.99, false)).toBe(DISCHARGE[90]);
        expect(glyph(0.995, false)).toBe(DISCHARGE[90]);
        expect(glyph(0.9999, false)).toBe(DISCHARGE[90]);
        expect(glyph(1.0, false)).toBe(DISCHARGE[100]);
    });

    test("charging uses the matching bolt variants and never reports full below 100%", () => {
        expect(glyph(0.049, true)).toBe(CHARGING[0]);
        expect(glyph(0.05, true)).toBe(CHARGING[10]);
        expect(glyph(0.146, true)).toBe(CHARGING[10]);
        expect(glyph(0.20, true)).toBe(CHARGING[20]);
        expect(glyph(0.30, true)).toBe(CHARGING[30]);
        expect(glyph(0.50, true)).toBe(CHARGING[50]);
        expect(glyph(0.70, true)).toBe(CHARGING[70]);
        expect(glyph(0.849, true)).toBe(CHARGING[80]);
        expect(glyph(0.90, true)).toBe(CHARGING[90]);
        expect(glyph(0.99, true)).toBe(CHARGING[90]);
        expect(glyph(0.995, true)).toBe(CHARGING[90]);
        expect(glyph(0.9999, true)).toBe(CHARGING[90]);
        expect(glyph(1.0, true)).toBe(CHARGING[100]);
    });

    test("invalid or out-of-range fractions clamp safely", () => {
        expect(glyph(Number.NaN, false)).toBe(DISCHARGE[0]);
        expect(glyph(-1, false)).toBe(DISCHARGE[0]);
        expect(glyph(2, false)).toBe(DISCHARGE[100]);
        expect(glyph(Number.NaN, true)).toBe(CHARGING[0]);
        expect(glyph(2, true)).toBe(CHARGING[100]);
    });
});

describe("low battery threshold", () => {
    test("is strictly below 30 percent", () => {
        expect(isLow(0.30)).toBe(false);
        expect(isLow(0.299999)).toBe(true);
        expect(isLow(0.29)).toBe(true);
        expect(isLow(0.15)).toBe(true);
        expect(isLow(0.0)).toBe(true);
        expect(isLow(Number.NaN)).toBe(false);
        expect(isLow(-0.1)).toBe(false);
    });
});

describe("alert percentage", () => {
    test("floors fractions below 30 without showing 30 or losing 29", () => {
        expect(percentForAlert(0.2999)).toBe(29);
        expect(percentForAlert(0.29999999999999993)).toBe(29);
        expect(percentForAlert(0.29)).toBe(29);
        expect(percentForAlert(0.27)).toBe(27);
        expect(percentForAlert(0.20)).toBe(20);
        expect(percentForAlert(0.0)).toBe(0);
    });

    test("clamps invalid input and keeps non-alert values bounded", () => {
        expect(percentForAlert(Number.NaN)).toBe(0);
        expect(percentForAlert(-0.2)).toBe(0);
        expect(percentForAlert(0.30)).toBe(30);
        expect(percentForAlert(1.0)).toBe(100);
    });
});
