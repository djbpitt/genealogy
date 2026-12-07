xquery version "3.1";

declare namespace m = "http://www.obdurodon.org/model";
declare namespace request = "http://exist-db.org/xquery/request";

(: =====
Retrieve controller parameters
Default path to data is xmldb:exist:///db/apps/exist-mvc/data
===== :)
declare variable $exist:root as xs:string := request:get-parameter("exist:root", "xmldb:exist:///db/apps");
declare variable $exist:controller as xs:string := request:get-parameter("exist:controller", "/genealogy");
declare variable $path-to-data as xs:string := $exist:root || $exist:controller || '/data';
declare variable $level as xs:string? := request:get-parameter('level', ());

declare variable $modules := system:get-module-load-path();
declare variable $document as document-node() := concat($modules, '/../data/genealogy.xml') => doc();
declare variable $target as xs:string := request:get-parameter("target", "volodimer-svyatoslavic.xml");
declare variable $current as element(note)? := doc(concat($path-to-data, '/notes/', $target))/note;

<m:results
    id="note">{$current}</m:results>
