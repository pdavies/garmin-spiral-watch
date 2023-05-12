using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Lang;
using Toybox.Math;
using Toybox.ActivityMonitor;

class spiralwatchView extends WatchUi.WatchFace {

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
    // TODO: handle line not quite vertical for angelFrac=0
    function drawLineSegment(dc, startFrac as Lang.Numeric, endFrac as Lang.Numeric, angleFrac as Lang.Numeric) {
        var radsClockwiseFrom12 = 2 * Math.PI * angleFrac;
        var angle = -self.radsAnticlockwiseFrom3(angleFrac);
        var mid = dc.getWidth() / 2;
        var start_radius = mid * startFrac;
        var end_radius = mid * endFrac;
        var start_x = mid + start_radius * Math.cos(angle);
        var start_y = mid + start_radius * Math.sin(angle);
        var end_x = mid + end_radius * Math.cos(angle);
        var end_y = mid + end_radius * Math.sin(angle);
        dc.drawLine(start_x, start_y, end_x, end_y);
    }

    function drawClockwiseArcWrapper(dc, radiusFrac, startAngleFrac, endAngleFrac) {
        var mid = dc.getWidth() / 2;
        var startRads = radsAnticlockwiseFrom3(startAngleFrac);
        var endRads = radsAnticlockwiseFrom3(endAngleFrac);
        dc.drawArc(mid, mid, radiusFrac * mid, Graphics.ARC_CLOCKWISE, Math.toDegrees(startRads), Math.toDegrees(endRads));
    }

    // Update the view
    function onUpdate(dc) {
        // Work around bug only on 45S (not simulator) where drawCircle circles appear but
        // fillCircle ones don't.
        // Setting color both before and after clearing the screen fixes it.
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);

        // Get time
        var clockTime = System.getClockTime();

        var rings = 3;

        dc.setPenWidth(4);
        var secondsFraction = clockTime.sec.toFloat() / 60;
        var minutesFraction = (clockTime.min.toFloat() + secondsFraction) / 60;
        var hourFraction = (clockTime.hour.toFloat() + minutesFraction) / 12;
        self.drawLineSegment(dc, 0, 1.toFloat()/rings, hourFraction);
        self.drawLineSegment(dc, 1.toFloat()/rings, 2.toFloat()/rings, minutesFraction);
        self.drawClockwiseArcWrapper(dc, 1.toFloat()/rings, hourFraction, minutesFraction);

        //Seconds
        // self.drawLineSegment(dc, 2.toFloat()/rings, 3.toFloat()/rings, secondsFraction);
        // self.drawClockwiseArcWrapper(dc, 2.toFloat()/rings, minutesFraction, secondsFraction);

        // Steps - comment out for seconds
        dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_BLACK);
        var activityInfo = ActivityMonitor.getInfo();
        var stepsFraction = activityInfo.steps.toFloat() / activityInfo.stepGoal;
        if (stepsFraction > 1) {
            dc.setPenWidth(dc.getWidth() / (2 * rings));
            dc.drawCircle(dc.getWidth() / 2, dc.getWidth() / 2, 2.5 * (dc.getWidth() / 2) / rings);
            // hacky tidying around the edge
            dc.drawCircle(dc.getWidth() / 2, dc.getWidth() / 2, dc.getWidth() / 2);
            dc.setPenWidth(4);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        }
        self.drawClockwiseArcWrapper(dc, 2.toFloat()/rings, minutesFraction, stepsFraction);
        // if (stepsFraction > 1) {
        //     dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        // }
        self.drawLineSegment(dc, 2.toFloat()/rings, 1, stepsFraction);



        // var is24 = settings.is24Hour;
        // var hr = clockTime.hour;
        // if (!is24) {
        //     if (hr >= 12) {
        //         hr -= 12;
        //     }
        //     if (hr == 0) {
        //         hr = 12;
        //     }
        // }
        // var mins = clockTime.min;
        
        // // Draw circles for hours
        // var hoursCircles = is24 ? 5 : 4;
        // for (var i = 0; i < hoursCircles; i++) {
        //     var x = right - (dotswidth / (hoursCircles - 1)) * i;
        //     var y = ymid - voffset;
        //     if (hr & Math.pow(2, i).toNumber()) {
        //         dc.fillCircle(x, y, circleSize);
        //     }
        //     else {
        //         dc.drawCircle(x, y, circleSize);
        //     }
        // }

        // // Draw circles for minutes
        // for (var i = 0; i < 6; i++) {
        //     var x = right - (dotswidth / 5) * i;
        //     var y = ymid + voffset;
        //     if (mins & Math.pow(2, i).toNumber()) {
        //         dc.fillCircle(x, y, circleSize);
        //     }
        //     else {
        //         dc.drawCircle(x, y, circleSize);
        //     }
        // }

        // if (settings.notificationCount >= 1) {
        //     var speechBubbleYOffset = screenh * 0.08;
        //     var speechBubbleHeight = 18;
        //     dc.fillRoundedRectangle(xmid - 13, speechBubbleYOffset, 26, speechBubbleHeight, 2);
        //     var bottomOfSpeechBubble = speechBubbleYOffset + speechBubbleHeight;
        //     dc.fillPolygon([[xmid, bottomOfSpeechBubble], [xmid - 9, bottomOfSpeechBubble], [xmid - 9, bottomOfSpeechBubble + 4]]);
        //     dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        //     dc.fillCircle(xmid - 5, speechBubbleYOffset + speechBubbleHeight / 2, 1);
        //     dc.fillCircle(xmid    , speechBubbleYOffset + speechBubbleHeight / 2, 1);
        //     dc.fillCircle(xmid + 5, speechBubbleYOffset + speechBubbleHeight / 2, 1);
        //     dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        // }

        // // Show battery indicator
        // var batt = System.getSystemStats().battery;
        // if (batt <= 20) {
        //     var hsize = 20; // Battery body width
        //     var vsize = 12; // Battery body height
        //     var ytop = screenh * 0.85; // y coord of top of battery
        //     var xleft = xmid - hsize / 2; // x coord of left of battery

        //     // Battery outline
        //     dc.drawRectangle(xleft, ytop, hsize, vsize);

        //     // Battery pointy bit
        //     dc.fillRectangle(xmid + hsize / 2, ytop + 2, 2, vsize - 4);

        //     // Battery fill
        //     if (batt <= 10) {
        //         dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
        //     }
        //     else {
        //         dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
        //     }
        //     dc.fillRectangle(xleft + 2, ytop + 2, hsize - 4, vsize - 4);
        // }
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
