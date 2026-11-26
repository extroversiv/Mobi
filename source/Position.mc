using Toybox.WatchUi;
using Toybox.Position;
using Toybox.Time;
import Toybox.Lang;

class Position extends Stop {
  function initialize(
    stationsSelector as $.StationsSelector,
    notify as (Method(text as Array<String> or String)),
    show as (Method())
  ) {
    $.Stop.initialize(stationsSelector, notify, show);
  }

  function start() {
    var entry = $.stationsManager.getLastPos();
    if (
      entry != null &&
      entry.size() == 2 &&
      (entry[0] as Number) + 240 > Time.now().value() && // cache TTL: 240 s
      (entry[1] as Array).size() > 0
    ) {
      // show the previously found stops instantly
      _stationsSelector.setStationIdList(entry[1] as Array);
      _show.invoke();
      return;
    }
    // wait for the position signal and find the stops
    _notify.invoke("Waiting for position ...");
    Position.enableLocationEvents(
      Position.LOCATION_ONE_SHOT,
      method(:onPosition)
    );
  }

  function onPosition(info as Position.Info) as Void {
    if (info.position == null) {
      _notify.invoke("No position signal.");
      return;
    }
    var coords = info.position.toDegrees();
    setCoords(coords);
    makeRequest();
  }

  protected function initRequest() {
    //https://redocly.github.io/redoc/?url=https://raw.githubusercontent.com/motis-project/motis/refs/tags/v2.7.0/openapi.yaml#tag/geocode/operation/reverseGeocode
    _url = "https://api.transitous.org/api/v1/reverse-geocode";
    _params = { "type" => "STOP" };
  }

  protected function parseData(data as Dictionary or Array) as Array {
    // prefix is not necessary when the request was fully based on the current position
    var results = extractData(data, false);
    if (results.size() > 0) {
      $.stationsManager.setLastPos([Time.now().value(), results]);
    }
    return results;
  }
}
