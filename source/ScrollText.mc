using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.Timer;
using Toybox.Application.Properties;
import Toybox.Lang;

// Marquee for a too-wide text: rests briefly, scrolls once across and back, then stops.
// Fitting text is never scrolled.
class ScrollText {
  private var _timer as Timer.Timer? = null;
  private var _step = 0;
  private var _element = -1;
  private var _maxStep = 0;

  const INTERVAL_MS = 75;
  const START_DELAY_MS = 1000;

  // restarts the animation if the element changed; -1 forces a restart/stop
  function update(element as Number) as Void {
    _maxStep = 0;
    if (element != _element) {
      _element = element;
      _step = 0;
      if (_timer != null) {
        _timer.stop();
      }
    }
  }

  function tick() as Void {
    _step++;
    if (_step >= _maxStep) {
      _timer.stop();
    }
    WatchUi.requestUpdate();
  }

  // draws text at (x, y), scrolled iff wider than maxWidth
  function draw(
    dc as Graphics.Dc,
    x as Number,
    y as Number,
    font,
    text as String,
    maxWidth as Number,
    justify as Number
  ) as Boolean {
    var textWidth = dc.getTextWidthInPixels(text, font);
    var cps = Properties.getValue("scrollSpeed"); // 0 = scrolling off
    if (textWidth <= maxWidth || cps <= 0) {
      dc.drawText(x, y, font, text, justify);
      return false;
    }
    var charWidth = dc.getTextWidthInPixels("AbCdEfGhIj", font) / 10;
    var overflow = textWidth - maxWidth + 2 * charWidth;
    var pxPerTickHz = charWidth * cps * INTERVAL_MS;
    var d = ((_step - START_DELAY_MS / INTERVAL_MS) * pxPerTickHz) / 1000;
    if (d < 0) {
      d = 0;
    }
    // triangle wave: left 0 -> -overflow -> 0, centered 0 -> +overflow/2 -> -overflow/2 -> 0
    var offset = 0;
    if (justify == Graphics.TEXT_JUSTIFY_LEFT) {
      var o = 2 * overflow - d;
      offset = d >= 2 * overflow ? 0 : -(d < o ? d : o);
    } else {
      var half = overflow / 2;
      if (d <= half) {
        offset = d;
      } else if (d <= 3 * half) {
        offset = 2 * half - d;
      } else {
        offset = d - 4 * half;
        if (offset > 0) {
          offset = 0;
        }
      }
    }
    // ticks incl. rest, rounded up
    var count =
      START_DELAY_MS / INTERVAL_MS + (2 * overflow * 1000) / pxPerTickHz + 1;
    if (count > _maxStep) {
      _maxStep = count;
    }
    if (_step == 0) {
      if (_timer == null) {
        _timer = new Timer.Timer();
      }
      _timer.start(method(:tick), INTERVAL_MS, true);
    }
    dc.drawText(x + offset, y, font, text, justify);
    return true;
  }
}
