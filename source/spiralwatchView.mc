using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Lang;
using Toybox.Math;
using Toybox.ActivityMonitor;

class spiralwatchView extends WatchUi.WatchFace {
    var thickness;
    var dc;

    function initialize() {
        WatchFace.initialize();
    }

    // Load your resources here
    function onLayout(dc) {
        setLayout(Rez.Layouts.WatchFace(dc));
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() {
    }

    // angleFrac e.g. 0 for "12 o clock", 0.25 for "3 o clock"
    function radsAnticlockwiseFrom3(angleFrac) {
        // Screen y coordinates increase downwards i.e. other way around to Euclidean plane
        // "anticlockwise from 12" + pi/2
        return -2 * Math.PI * angleFrac + Math.PI / 2;
    }

    // angleFrac e.g. 0 for "12 o clock", 0.25 for "3 o clock"
    function drawLineSegment(startFrac as Lang.Numeric, endFrac as Lang.Numeric, angleFrac as Lang.Numeric, offsetEndRadius) {
        var angle = -self.radsAnticlockwiseFrom3(angleFrac);
        var mid = dc.getWidth() / 2;
        // Slight fudge factor to take the edge off unwanted sticking-out bits arising
        // from the nasty way that the OS draws thick lines, such that they always terminate
        // with a square endcap, even when the line is at an angle.
        var start_radius = mid * (0.01 + startFrac);
        var end_radius = mid * (-0.01 + endFrac) - offsetEndRadius;
        // Rounding avoids float-based off-by-one errors, most noticeable when step
        // count is zero but the line is one pixel off vertical
        var start_x = Math.round(mid + start_radius * Math.cos(angle));
        var start_y = Math.round(mid + start_radius * Math.sin(angle));
        var end_x = Math.round(mid + end_radius * Math.cos(angle));
        var end_y = Math.round(mid + end_radius * Math.sin(angle));
        dc.drawLine(start_x, start_y, end_x, end_y);
    }

    function drawArcWrapper(r, startAngleFrac, endAngleFrac, orientation) {
        var mid = dc.getWidth() / 2;
        var startRads = radsAnticlockwiseFrom3(startAngleFrac);
        var endRads = radsAnticlockwiseFrom3(endAngleFrac);
        // TODO: adjust based on thickness-to-screensize ratio
        if ((r * (startRads - endRads)).abs() > 5) {
            dc.drawArc(mid, mid, r, orientation, Math.toDegrees(startRads), Math.toDegrees(endRads));
        }
    }

    function onUpdate(dc) {
        self.dc = dc;
        // Work around bug only on 45S (not simulator) where drawCircle circles appear but
        // fillCircle ones don't.
        // Setting color both before and after clearing the screen fixes it.
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        var batt = System.getSystemStats().battery;
        if (batt <= 15) {
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_BLACK);
        } else {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        }

        var clockTime = System.getClockTime();
        var r = dc.getWidth() / 2;
        var rings = 3;
        var orientation = Graphics.ARC_COUNTER_CLOCKWISE;

        self.thickness = r / 20;
        dc.setPenWidth(self.thickness);

        var secondsFraction = clockTime.sec.toFloat() / 60;
        var minutesFraction = (clockTime.min.toFloat() + secondsFraction) / 60;
        // % 12 ensures hourFraction < 1 during the afternoon. Without this, line
        // segments appear in the right place, but logic for telling whether the hour
        // and minute hands are touching becomes fiddly, because their angles are 2pi
        // apart rather than close to 0.
        var hourFraction = ((clockTime.hour % 12).toFloat() + minutesFraction) / 12;
        self.drawLineSegment(0, 1.toFloat()/rings, hourFraction, 0);
        self.drawLineSegment(1.toFloat()/rings, 2.toFloat()/rings, minutesFraction, 0);
        self.drawArcWrapper(r * 1.toFloat()/rings, hourFraction, minutesFraction, orientation);

        //Seconds
        // self.drawLineSegment(2.toFloat()/rings, 3.toFloat()/rings, secondsFraction);
        // self.drawArcWrapper(r * 2.toFloat()/rings, minutesFraction, secondsFraction);

        // Steps - comment out for seconds
        var activityInfo = ActivityMonitor.getInfo();
        var stepsFraction = activityInfo.steps.toFloat() / activityInfo.stepGoal;
        self.drawArcWrapper(r * 2.toFloat()/rings, minutesFraction, stepsFraction, orientation);
        dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_BLACK);
        var fullCircles = stepsFraction > 3 ? 3 : Math.floor(stepsFraction);
        for (var i = 0; i < fullCircles; i +=1) {
            dc.drawCircle(r, r, r - (i * thickness * 2 + thickness / 2));
        }

        self.drawLineSegment(2.toFloat()/rings, 1, stepsFraction, (fullCircles > 2 ? 2 : fullCircles) * 2 * thickness + thickness / 2);
        if (fullCircles < 3) {
            self.drawArcWrapper(r - (fullCircles * 2 * thickness + thickness / 2), stepsFraction, 0, orientation);
        }
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() {
    }

    // The user has just looked at their watch. Timers and animations may be started here.
    function onExitSleep() {
    }

    // Terminate any active timers and prepare for slow updates.
    function onEnterSleep() {
    }

}
