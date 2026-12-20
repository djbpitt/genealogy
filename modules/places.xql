xquery version "3.1";

declare namespace m = "http://www.obdurodon.org/model";
declare namespace request = "http://exist-db.org/xquery/request";

import module namespace pm = "http://www.obdurodon.org/ns/persons-model";

declare variable $modules := system:get-module-load-path();
declare variable $document as document-node() := concat($modules, '/../data/genealogy.xml') => doc();
declare variable $target as xs:string? := request:get-parameter("target", ());
declare variable $found-persons as element(person)* := $document/descendant::person[ruled/place = $target];
<m:results>{
    if (empty($found-persons)) then
      <m:status>No results found</m:status>
    else
      for $person in $found-persons
      for $place in $person/ruled/place => distinct-values()
        group by $place-name := $place
        order by $place-name
      return
        <m:place
          place="{$place-name}">
          {
            for $p in $person
            let $relevant-places := $p/ruled[place eq $place-name]
            return
              <m:person>{pm:strip-sources($p/(name, $relevant-places))}</m:person>
          }
        </m:place>
  }</m:results>