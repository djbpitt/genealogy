xquery version "3.1";

module namespace pm = "http://www.obdurodon.org/ns/persons-model";
declare namespace m = "http://www.obdurodon.org/model";

declare variable $pm:modules := system:get-module-load-path();
declare variable $pm:document as document-node() :=
concat($pm:modules, '/../data/genealogy.xml') => doc();

(: ======================================================================= :)
(: Strip <source> elements while preserving non-source nodes and order     :)
(: ======================================================================= :)
declare function pm:strip-sources($nodes as node()*) as item()* {
  for $n in $nodes
  return
    typeswitch ($n)
      case element(source)
        return
          ()
      case element()
        return
          element {node-name($n)} {
            $n/@*,
            pm:strip-sources($n/node())
          }
      case text()
        return
          $n
      default
        return
          $n
};

declare function pm:person-summary($p as element(person)) as element(person) {
  <person>
    {
      $p/@*,
      pm:strip-sources($p/(name, dates))
    }
  </person>
};
