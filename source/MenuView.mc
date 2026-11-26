using Toybox.WatchUi;
using Toybox.Graphics;
import Toybox.Lang;

class MenuView extends WatchUi.View {
  private var _scroll = new $.ScrollText();

  function initialize() {
    View.initialize();
  }

  function onShow() as Void {
    _scroll.update(-1); // force scroll restart
  }

  function onHide() as Void {
    _scroll.update(-1); // stop scroll
  }

  function onUpdate(dc as Graphics.Dc) as Void {
    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
    dc.clear();

    var heightMedium = dc.getFontHeight(Graphics.FONT_MEDIUM);
    var heightTiny = dc.getFontHeight(Graphics.FONT_TINY);

    var x = dc.getWidth() / 2;
    var y = (dc.getHeight() - heightMedium) / 2;

    var element = $.stationsManager.getElement();
    var stationsList = $.stationsManager.getStationsList() as Array<String>;

    _scroll.update(element);

    y -= element * heightTiny;

    for (var i = 0; i < stationsList.size(); ++i) {
      dc.setColor(
        i == element ? Graphics.COLOR_WHITE : Graphics.COLOR_LT_GRAY,
        Graphics.COLOR_BLACK
      );
      var font = i == element ? Graphics.FONT_MEDIUM : Graphics.FONT_TINY;
      if (i == element) {
        _scroll.draw(
          dc,
          x,
          y,
          font,
          stationsList[i],
          dc.getWidth(),
          Graphics.TEXT_JUSTIFY_CENTER
        );
      } else {
        dc.drawText(x, y, font, stationsList[i], Graphics.TEXT_JUSTIFY_CENTER);
      }
      y += i == element ? heightMedium : heightTiny;
    }
  }
}
