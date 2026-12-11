xquery version "3.1";
declare namespace m = "http://www.obdurodon.org/model";
(: =====
pm:persons-model() retrieves persons for combo box
===== :)
import module namespace pm = "http://www.obdurodon.org/ns/persons-model";
(: =====
Retrieve controller parameters
Default path to data is xmldb:exist:///db/apps/exist-mvc/data
===== :)
declare variable $exist:root as xs:string := request:get-parameter("exist:root", "xmldb:exist:///db/apps");
declare variable $exist:controller as xs:string := request:get-parameter("exist:controller", "/genealogy");
declare variable $path-to-data as xs:string := $exist:root || $exist:controller || '/data';
declare variable $level as xs:string? := request:get-parameter('level', ());

(: =====
Index must be exactly one paragraph
===== :)
<m:results>
  <m:title>Main page</m:title>
  <m:intro>[To be added]</m:intro>
  <m:lookups>
    <m:lookup
      id="person-search"
      kind="person">
      <m:label>Person:</m:label>
      {pm:persons-model()}
    </m:lookup>
    <m:lookup
      id="place-search"
      kind="place">
      <m:label>Place:</m:label>
    </m:lookup>
  </m:lookups>
  <m:about>About this site</m:about>
</m:results>
