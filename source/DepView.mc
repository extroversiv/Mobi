using Toybox.Graphics;
using Toybox.Math;
using Toybox.System;
using Toybox.Timer;
import Toybox.Lang;

class DepView extends $.BaseView {
  private var _pageManager as $.PageManager;
  private var _dep as Array<String> = [""];
  private var _timer = new Timer.Timer();
  private var _scroll = new $.ScrollText();
  private var _marginLR = 0;
  private var _marginTop = 0;
  private var _marginBottom = 0;
  private var _maxLines = 0;
  private var _xSep = 0;
  private var _x0 = 0;
  private var _station as String;

  function initialize() {
    $.BaseView.initialize();
    _pageManager = new $.PageManager();
    _station = $.stationsManager.getStation();
  }

  function getPageManager() {
    return _pageManager;
  }

  function onShow() as Void {
    _scroll.update(-1); // force scroll restart
  }

  function onHide() as Void {
    _timer.stop();
    _scroll.update(-1); // stop scroll
  }

  function onLayout(dc as Graphics.Dc) {
    $.BaseView.onLayout(dc);
    // 10% margin on the left and right side
    _marginLR = (0.1 * _width).toNumber();
    // marginTop needs to accomodate the station name with a tiny extra space
    // on round screens, 10% margin left/right, corresponds to 20% on top to be fully visible
    // sqrt(1 - 0.8^2) = 0.6^2
    _marginTop =
      System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_RECTANGLE
        ? 0
        : (0.2 * _height).toNumber();
    if (_marginTop < _heightTiny + 2) {
      _marginTop = _heightTiny + 2;
    }
    // marginBottom needs to accomodate the clock with a tiny extra space
    _marginBottom = _heightXTiny + 2;
    // calculate max lines to fit within the margins
    _maxLines = Math.floor(
      (_height - _marginTop - _marginBottom) / _heightXTiny
    ).toNumber();
    if (_maxLines < 1) {
      _maxLines = 1;
    }
    // fixed columns so times right-align and bars align; row "HH:MM <sep> line -> dest"
    // (" |" and " ¦" assumed same width)
    _xSep = _marginLR + dc.getTextWidthInPixels("00:00", Graphics.FONT_XTINY);
    _x0 = _xSep + dc.getTextWidthInPixels(" | ", Graphics.FONT_XTINY);
  }

  function clockUpdate() as Void {
    WatchUi.requestUpdate();
  }

  function onUpdate(dc as Graphics.Dc) as Void {
    if (_showCenterText) {
      $.BaseView.onUpdate(dc);
      return;
    }

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
    dc.clear();

    var maxPage = Math.ceil(_dep.size().toFloat() / _maxLines).toNumber();
    _pageManager.setMax(maxPage);
    var page = _pageManager.getCurrent();

    _scroll.update(page); // restart scroll on page change

    // station name
    dc.drawText(
      _width / 2,
      _marginTop - _heightTiny,
      Graphics.FONT_TINY,
      _station,
      Graphics.TEXT_JUSTIFY_CENTER
    );

    // time/separator/line in fixed columns at the left, only the headsign after " -> " scrolls if too wide
    var y = _marginTop;
    var startLine = (page - 1) * _maxLines;
    var endLine = _dep.size();
    if (endLine > page * _maxLines) {
      endLine = page * _maxLines;
    }
    for (var i = startLine; i < endLine; i++) {
      var row = _dep[i];
      if (row.length() > 8) {
        // scroll only the headsign after " -> "; time and line stay fixed
        var line = row.substring(8, row.length());
        var arrow = line.find(" -> ");
        var headsign = "";
        if (arrow != null) {
          headsign = line.substring(arrow + 4, line.length());
          line = line.substring(0, arrow + 4); // "line -> "
        }
        var xHead = _x0 + dc.getTextWidthInPixels(line, Graphics.FONT_XTINY);
        var xScroll = xHead;
        var scrollText = headsign;
        if (xHead > _width * 0.7) {
          // scroll from the line number already, so starting after the time separator
          xScroll = _x0;
          scrollText = line + headsign;
        }
        // maxWidth up to the screen edge: scroll only when the text really hits the edge
        var scrolled =
          scrollText.length() > 0 &&
          _scroll.draw(
            dc,
            xScroll,
            y,
            Graphics.FONT_XTINY,
            scrollText,
            _width - xScroll,
            Graphics.TEXT_JUSTIFY_LEFT
          );
        if (scrolled) {
          // the scrolled text may cover the fixed columns: clear them first
          dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
          dc.fillRectangle(
            0,
            y,
            xScroll,
            dc.getFontHeight(Graphics.FONT_XTINY) + 3
          );
          dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        }
        dc.drawText(
          _xSep,
          y,
          Graphics.FONT_XTINY,
          row.substring(0, 5),
          Graphics.TEXT_JUSTIFY_RIGHT
        ); // time
        dc.drawText(
          _xSep,
          y,
          Graphics.FONT_XTINY,
          row.substring(5, 7),
          Graphics.TEXT_JUSTIFY_LEFT
        ); // " <sep>"
        if (xScroll == xHead) {
          dc.drawText(
            _x0,
            y,
            Graphics.FONT_XTINY,
            line,
            Graphics.TEXT_JUSTIFY_LEFT
          ); // "line -> " fixed (headsign scrolled)
        }
      } else {
        dc.drawText(
          _marginLR,
          y,
          Graphics.FONT_XTINY,
          row,
          Graphics.TEXT_JUSTIFY_LEFT
        );
      }
      y += _heightXTiny;
    }

    // draw page indicator
    if (maxPage > 1) {
      // vertical bar
      var xPage = _marginLR / 2;
      var yPage = 0.4 * _height;
      var dPage = (_height - 2 * yPage) / maxPage;
      dc.drawLine(
        xPage,
        yPage + (page - 1) * dPage,
        xPage,
        yPage + page * dPage
      );
    }

    // clock at very bottom (update every minute)
    var time = System.getClockTime();
    var timeString = $.Tools.displayTime(time.min, time.hour);

    dc.drawText(
      _width / 2,
      _height - _marginBottom,
      Graphics.FONT_XTINY,
      timeString,
      Graphics.TEXT_JUSTIFY_CENTER
    );

    _timer.stop();
    _timer.start(method(:clockUpdate), (60 - time.sec) * 1000, false); // recursive, so call only once
  }

  function showDepartures(result as Array<String>) as Void {
    _showCenterText = false;
    _dep = result;
    _scroll.update(-1); // force scroll restart
    WatchUi.requestUpdate();
  }
}
