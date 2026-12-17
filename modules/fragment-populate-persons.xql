xquery version "3.1";

declare namespace m = "http://www.obdurodon.org/model";
declare namespace local = "http://obdurodon.org/genealogy/model";
declare variable $modules := system:get-module-load-path();
declare variable $document as document-node() := concat($modules, '/../data/genealogy.xml') => doc();
(: filtering may reduce to zero results, so * instead of +:)
declare variable $persons as element(person)* := $document/descendant::person;
declare variable $filter as xs:string? := request:get-parameter("", ());

<m:persons>{
    (: trap and handle zero-results case; FLWOR only if there are persons :)
    for $person as element(person) in $persons
    let $unsourced-name as xs:string := $person/name/(* except source) => string-join(' ')
      where not($unsourced-name = ('N. N.', 'unknown'))
      order by lower-case($unsourced-name)
    return
      <person>
        {$person/@*}
        <name>{$person/name/(* except source)}</name>
      </person>
  }</m:persons>