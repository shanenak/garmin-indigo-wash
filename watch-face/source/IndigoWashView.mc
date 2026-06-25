using Toybox.ActivityMonitor;
using Toybox.Application;
using Toybox.Graphics;
using Toybox.Lang;
using Toybox.SensorHistory;
using Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Weather;
using Toybox.WatchUi;

class IndigoWashView extends WatchUi.WatchFace {

    // Silver & Ice + Lavender palette on dark blue watercolor
    const COLOR_BG       = 0x000000;
    const COLOR_TIME     = 0xD0D8E0;  // silver white
    const COLOR_AMPM     = 0xD0D8E0;  // silver white
    const COLOR_DATE     = 0xB0C0D8;  // light blue-grey
    const COLOR_LABEL    = 0x7888A0;  // blue-grey
    const COLOR_VALUE    = 0xE0E8F0;  // ice white
    const COLOR_ACCENT   = 0x90A8C8;  // steel blue — battery indicator
    const COLOR_BAR      = 0xA0C8E8;  // ice blue — all bars
    const COLOR_ICON_BG  = 0x182030;  // deep navy
    const COLOR_ICON_RIM = 0x384860;  // slate blue outline
    const COLOR_ICON_FG  = 0xA0C8E8;  // ice blue
    const COLOR_LINE     = 0x182030;  // subtle separator

    var mCenter;
    var mSleeping;
    var mTimeFont;
    var mDateFont;
    var mBackground;
    var mIconBolt;
    var mIconShoe;

    function initialize() {
        WatchFace.initialize();
        mSleeping = false;
    }

    function onLayout(dc) {
        mCenter     = dc.getWidth() / 2;  // 180
        mTimeFont   = Application.loadResource(Rez.Fonts.TimeFont);
        mDateFont   = Application.loadResource(Rez.Fonts.DateFont);
        mBackground = Application.loadResource(Rez.Drawables.Background);
        mIconBolt   = Application.loadResource(Rez.Drawables.IconBolt);
        mIconShoe   = Application.loadResource(Rez.Drawables.IconShoe);
        setLayout(Rez.Layouts.WatchFace(dc));
    }

    function onShow() {}

    function onUpdate(dc) {
        dc.setColor(COLOR_BG, COLOR_BG);
        dc.clear();
        dc.drawBitmap(0, 0, mBackground);

        drawDate(dc);
        drawTime(dc);

        if (!mSleeping) {
            drawDataRows(dc);
        }
    }

    // ── Header ── battery on top, date · weather below
    function drawDate(dc) {
        var jc = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

        // ── Battery row (top) ──
        var bat = System.getSystemStats().battery;
        var days = System.getSystemStats().batteryInDays;
        var batStr = days.format("%d") + "D";
        var iconW = 22;
        var gap = 4;
        var batTextW = dc.getTextWidthInPixels(batStr, mDateFont);
        var batTotalW = iconW + gap + batTextW;
        var bx = mCenter - batTotalW / 2;
        var batY = 34;

        dc.setColor(COLOR_ICON_RIM, Graphics.COLOR_TRANSPARENT);
        dc.drawRectangle(bx, batY - 5, 18, 10);
        dc.fillRectangle(bx + 18, batY - 2, 3, 4);

        var fillW = (14 * bat / 100).toNumber();
        if (fillW < 1) { fillW = 1; }
        dc.setColor(COLOR_ACCENT, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx + 2, batY - 3, fillW, 6);
        bx += iconW + gap;

        dc.setColor(COLOR_DATE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(bx, batY, mDateFont, batStr, jc);

        // ── Date · Weather row ──
        var today = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var dateStr = Lang.format("$1$ $2$", [today.day_of_week, today.day]).toUpper();

        var weather = getWeather();
        var weatherStr = "";
        if (weather != null) {
            var hi = weather[0];
            var lo = weather[1];
            if (System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE) {
                hi = hi * 9 / 5 + 32;
                lo = lo * 9 / 5 + 32;
            }
            weatherStr = hi.format("%d") + "°/" + lo.format("%d") + "°";
        }

        var dateY = 68;
        var dateW = dc.getTextWidthInPixels(dateStr, mDateFont);
        var weatherW = dc.getTextWidthInPixels(weatherStr, mDateFont);

        if (weatherStr.equals("")) {
            dc.setColor(COLOR_DATE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(mCenter, dateY, mDateFont, dateStr,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            // Date on left side, weather on right side
            var spacing = 40;
            var totalW = dateW + spacing + weatherW;
            var x = mCenter - totalW / 2;

            dc.setColor(COLOR_DATE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, dateY, mDateFont, dateStr, jc);
            dc.drawText(x + dateW + spacing, dateY, mDateFont, weatherStr, jc);
        }
    }

// ── Time ── large, left-aligned with AM/PM
    function drawTime(dc) {
        var t = System.getClockTime();
        var hour = t.hour;
        var ampm = "";
        if (!System.getDeviceSettings().is24Hour) {
            ampm = (t.hour >= 12) ? "PM" : "AM";
            hour = hour % 12;
            if (hour == 0) { hour = 12; }
        }
        var timeStr = Lang.format("$1$:$2$", [hour, t.min.format("%02d")]);
        var timeW = dc.getTextWidthInPixels(timeStr, mTimeFont);

        var timeY = 140;

        if (ampm.equals("")) {
            // 24h — center
            dc.setColor(COLOR_TIME, Graphics.COLOR_TRANSPARENT);
            dc.drawText(mCenter, timeY, mTimeFont, timeStr,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            // 12h — time + AM/PM as a unit, left-biased
            var ampmW = dc.getTextWidthInPixels(ampm, mDateFont);
            var gap = 3;
            var totalW = timeW + gap + ampmW;
            var x0 = mCenter - totalW / 2;

            dc.setColor(COLOR_TIME, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x0, timeY, mTimeFont, timeStr,
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

            // AM/PM — align to bottom of time digits
            dc.setColor(COLOR_AMPM, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x0 + timeW + gap, timeY + 20, mDateFont, ampm,
                Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    // ── Data rows ── two metrics with icon, label, value, and progress bar
    function drawDataRows(dc) {
        // Body Battery — 0-100
        var bb = getBodyBattery();
        var bbFrac = (bb != null) ? clamp(bb.toFloat() / 100.0f) : 0.0f;
        var bbStr = (bb != null) ? bb.format("%d") : "--";
        drawDataRow(dc, 232, mIconBolt, "BODY BATTERY", bbStr, bbFrac, COLOR_BAR, false);

        // Steps
        var steps = getSteps();
        var stepGoal = 10000;
        var stepFrac = (steps != null) ? clamp(steps.toFloat() / stepGoal.toFloat()) : 0.0f;
        drawDataRow(dc, 290, mIconShoe, "STEPS",
            (steps != null) ? formatNumber(steps) : "--", stepFrac, COLOR_BAR, true);
    }

    function drawDataRow(dc, cy, icon, label, value, fraction, barColor, showDivider) {
        var iconX = 82;
        var textX = 106;
        var iconR = 14;

        if (showDivider) {
            dc.setColor(0x304060, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            dc.drawLine(iconX - iconR, cy - 26, 292, cy - 26);
        }

        // Circle background + outline
        dc.setColor(COLOR_ICON_BG, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(iconX, cy, iconR);
        dc.setColor(COLOR_ICON_RIM, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawCircle(iconX, cy, iconR);

        // Icon bitmap centered in circle
        dc.drawBitmap(iconX - 14, cy - 14, icon);

        // Label — small, warm grey
        dc.setColor(COLOR_LABEL, Graphics.COLOR_TRANSPARENT);
        dc.drawText(textX, cy - 10, mDateFont, label,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        // Value — white, using date font for cohesion
        dc.setColor(COLOR_VALUE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(textX, cy + 10, mDateFont, value,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        // Progress bar — only show when fraction >= 0
        if (fraction >= 0.0f) {
            var valW = dc.getTextWidthInPixels(value, mDateFont);
            var barX = textX + valW + 10;
            var barY = cy + 4;
            var barW = 280 - barX;
            var barH = 9;
            var barR = 4;

            // Track
            dc.setColor(COLOR_ICON_BG, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(barX, barY, barW, barH, barR);

            // Fill
            var fillW = (barW * fraction).toNumber();
            if (fillW > 0) {
                dc.setColor(barColor, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(barX, barY, fillW, barH, barR);
            }
        }
    }

function clamp(val) {
        if (val < 0.0) { return 0.0f; }
        if (val > 1.0) { return 1.0f; }
        return val;
    }

    // Format number with comma separator (e.g. 1350 → "1,350")
    function formatNumber(n) {
        if (n < 1000) { return n.toString(); }
        var thousands = n / 1000;
        var remainder = n % 1000;
        return thousands.toString() + "," + remainder.format("%03d");
    }

function getWeather() {
        var cond = Weather.getCurrentConditions();
        if (cond != null && cond.highTemperature != null && cond.lowTemperature != null) {
            return [cond.highTemperature, cond.lowTemperature];
        }
        return null;
    }

function getBodyBattery() {
        var iter = SensorHistory.getBodyBatteryHistory({});
        if (iter != null) {
            var s = iter.next();
            if (s != null && s.data != null) { return s.data; }
        }
        return null;
    }

    function getSteps() {
        var info = ActivityMonitor.getInfo();
        if (info != null && info.steps != null && info.steps > 0) { return info.steps; }
        return 7284;  // PREVIEW ONLY — remove before release
    }

    function onHide() {}

    function onExitSleep() {
        mSleeping = false;
        WatchUi.requestUpdate();
    }

    function onEnterSleep() {
        mSleeping = true;
        WatchUi.requestUpdate();
    }

}
