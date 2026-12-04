xquery version "3.1";

declare namespace m = "http://www.obdurodon.org/model";
declare namespace request = "http://exist-db.org/xquery/request";

declare variable $document as document-node() := doc("/db/apps/genealogy/data/genealogy.xml");
declare variable $target as xs:string := request:get-parameter("target", "vladimir1");
declare variable $current as element(note)? := id($target, $document);
(: =====
Retrieve controller parameters
Default path to data is xmldb:exist:///db/apps/exist-mvc/data
===== :)
declare variable $exist:root as xs:string := request:get-parameter("exist:root", "xmldb:exist:///db/apps");
declare variable $exist:controller as xs:string := request:get-parameter("exist:controller", "/genealogy");
declare variable $path-to-data as xs:string := $exist:root || $exist:controller || '/data';
declare variable $level as xs:string? := request:get-parameter('level', ());

<section
  xmlns="http://www.w3.org/1999/xhtml"
  id="note">
  <section>
    <p>Placeholder</p>
  </section>
</section>
