using Toybox.Graphics;
import Toybox.Lang;

class StopView extends $.BaseView {
  private var _stationsSelector as $.StationsSelector;
  private var _scroll = new $.ScrollText();

  function initialize() {
    $.BaseView.initialize();
    _stationsSelector = new $.StationsSelector();
  }

  function getStationsSelector() {
    return _stationsSelector;
  }

  function onShow() as Void {
    _scroll.update(-1); // force scroll restart
  }

  function onHide() as Void {
    _scroll.update(-1); // stop scroll
  }

  function onUpdate(dc as Graphics.Dc) as Void {
    if (_showCenterText) {
      $.BaseView.onUpdate(dc);
      return;
    }

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
    dc.clear();

    // stop menu
    var element = _stationsSelector.getElement();
    var stationsList = _stationsSelector.getStationsList() as Array<String>;

    _scroll.update(element);

    var x = _width / 2;
    var y = (_height - _heightSmall) / 2 - element * _heightXTiny;

    for (var i = 0; i < stationsList.size(); ++i) {
      dc.setColor(
        i == element ? Graphics.COLOR_WHITE : Graphics.COLOR_LT_GRAY,
        Graphics.COLOR_BLACK
      );
      var font = i == element ? Graphics.FONT_TINY : Graphics.FONT_XTINY;
      if (i == element) {
        _scroll.draw(
          dc,
          x,
          y,
          font,
          stationsList[i],
          _width,
          Graphics.TEXT_JUSTIFY_CENTER
        );
      } else {
        dc.drawText(x, y, font, stationsList[i], Graphics.TEXT_JUSTIFY_CENTER);
      }
      y += i == element ? _heightTiny : _heightXTiny;
      y -= 2;
    }
  }

  function showStops() {
    _showCenterText = false;
    _scroll.update(-1); // force scroll restart
    WatchUi.requestUpdate();
  }
}
