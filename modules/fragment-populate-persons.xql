xquery version "3.1";

declare namespace m = "http://www.obdurodon.org/model";
declare namespace local = "http://obdurodon.org/genealogy/model";
declare variable $modules := system:get-module-load-path();
declare variable $document as document-node() := concat($modules, '/../data/genealogy.xml') => doc();
(: filtering may reduce to zero results, so * instead of +:)
declare variable $persons as element(person)* := $document/descendant::person;
declare variable $filter as xs:string? := request:get-parameter("filter", "Vol");
(: $persons is already filtered :)
declare variable $found-persons as element(person)* :=
for $person in $persons
let $string-person as xs:string := string-join($person/name/(* except source), " ")
  where starts-with($string-person, $filter)
return
  $person;
<m:results>{
    (: trap and handle zero-results case; FLWOR only if there are persons :)
    if (empty($found-persons)) then
      <m:status>No results found</m:status>
    else
      for $person in $found-persons
      let $unsourced-name as xs:string := $person/name/(* except source) => string-join(' ')
        where not($unsourced-name = ('N. N.', 'unknown'))
        order by lower-case($unsourced-name)
      return
        <person>
          {$person/@*}
          <name>{$person/name/(* except source)}</name>
        </person>
  }</m:results>