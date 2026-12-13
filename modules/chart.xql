xquery version "3.1";

declare namespace m = "http://www.obdurodon.org/model";
declare namespace request = "http://exist-db.org/xquery/request";

(: =====
Retrieve controller parameters
Default path to data is xmldb:exist:///db/apps/exist-mvc/data
===== :)
declare variable $exist:prefix as xs:string := request:get-parameter("exist:prefix", ());
declare variable $exist:root as xs:string := request:get-parameter("exist:root", "xmldb:exist:///db/apps");
declare variable $exist:controller as xs:string := request:get-parameter("exist:controller", "/genealogy");
declare variable $path-to-controller as xs:string := $exist:root || $exist:controller;
declare variable $path-to-data as xs:string := $exist:root || $exist:controller || '/data';
declare variable $app-http-root as xs:string := $exist:prefix || $exist:controller;
declare variable $context as xs:string := request:get-context-path();
declare variable $modules := system:get-module-load-path();
declare variable $target as xs:string := request:get-parameter("target", "chart_Iaroslavichi.jpg");
declare variable $image-path as xs:string* := concat($context, $exist:prefix, $exist:controller, "/resources/images/", $target);
declare variable $level as xs:string? := request:get-parameter('level', ());

<m:results
  id="chart"
  target="{$target}"
  src="{$image-path}">{$image-path}</m:results>
