using Toybox.Test;
using Toybox.System;
import Toybox.Lang;

(:test)
function testToolsStrings(logger as Test.Logger) as Boolean {
  return $.Tools.trim("  a b  ").equals("a b") &&
    $.Tools.replaceStart("foobar", "foo", "X").equals("Xbar") &&
    $.Tools.replaceEnd("foobar", "bar", "X").equals("fooX") &&
    $.Tools.replace("Hello WORLD", "world", "there").equals("Hello there") &&
    $.Tools.shorten("Hauptbahnhof, Berlin", 15).equals("Haup~, Berlin") &&
    $.Tools.shorten("short", 10).equals("short") &&
    $.Tools.basicCleanse("Berlin Hauptbahnhof").equals("Berlin Hbf.") &&
    $.Tools.removePrefix("S+U Berlin Hbf", "S+U ").equals("Berlin Hbf");
}

(:test)
function testArraysEqualInAnyOrder(logger as Test.Logger) as Boolean {
  return $.Tools.arraysEqualInAnyOrder(["a", "a", "b"], ["b", "a", "a"]) &&
    !$.Tools.arraysEqualInAnyOrder(["a", "b"], ["a", "b", "c"]) &&
    !$.Tools.arraysEqualInAnyOrder(["a", "b"], ["c", "d"]);
}

(:test)
function testDatetimeToEpoch(logger as Test.Logger) as Boolean {
  var a = $.Tools.datetimeToEpoch("2025-10-17T22:10:00Z", 0);
  var b = $.Tools.datetimeToEpoch("2025-10-17T22:10:00Z", 60);
  return a != null && b != null && a - b == 60 &&
    $.Tools.datetimeToEpoch("garbage", 0) == null;
}

(:test)
function testDisplayTime(logger as Test.Logger) as Boolean {
  return $.Tools.displayTime(3, 10).equals("10:03");
}

(:test)
function testErrorMessage(logger as Test.Logger) as Boolean {
  return $.Tools.errorMessage(-402).equals("Not enough memory.") &&
    $.Tools.errorMessage(500).equals("Internet available?");
}

(:test)
function testPageManager(logger as Test.Logger) as Boolean {
  var pm = new $.PageManager();
  pm.setMax(2);
  var ok = pm.increment() && pm.getCurrent() == 2 && !pm.increment() && pm.getCurrent() == 2;
  pm.reset();
  return ok && pm.getCurrent() == 1 && !pm.decrement();
}

(:test)
function testNameFilter(logger as Test.Logger) as Boolean {
  var prod = ['X', 'R', 'S', 'U', 'T', 'B', 'C', 'F'];
  var nf = new $.NameFilter("S+U Berlin Hbf", prod, null);
  var plain = new $.NameFilter("Pankow", prod, null);
  return nf.getNameCleaned().equals("Berlin Hbf") && nf.getProducts() == 12 &&
    plain.getNameCleaned().equals("Pankow") && plain.getProducts() == null;
}
