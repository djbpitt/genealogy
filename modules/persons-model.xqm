xquery version "3.1";

module namespace pm = "http://www.obdurodon.org/ns/persons-model";
declare namespace m = "http://www.obdurodon.org/model";

declare variable $pm:modules := system:get-module-load-path();
declare variable $pm:document as document-node() :=
concat($pm:modules, '/../data/genealogy.xml') => doc();

declare function pm:persons-model() as element(m:results) {
  let $persons as element(person)* := $pm:document/descendant::person
  return
    <m:persons>{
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
};
