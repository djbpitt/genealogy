xquery version "3.1";

declare namespace m = "http://www.obdurodon.org/model";
declare namespace util = "http://exist-db.org/xquery/util";
declare namespace request = "http://exist-db.org/xquery/request";
declare variable $document as document-node() := doc("/db/apps/genealogy/data/genealogy.xml");
declare variable $target as xs:string := (request:get-parameter("target", "vladimir1"), "vladimir1")[1];
declare variable $current as element(person) := id($target, $document);
declare variable $self as element(person) := local:dispatch($current);
declare variable $marriages as element(marriage)* :=
$document/descendant::marriage[$target = (@male, @female)] ! local:marriage-dispatch(.);

(: ========== :)
(: Typeswitch :)
(: ========== :)
declare function local:dispatch($node as node()) as item()* {
    typeswitch ($node)
        case text()
            return
                $node
        case element(source) (: exclude <source> elements:)
            return
                local:suppress($node)
        case element() (: copy all other elements :)
            return
                local:copy-and-recur($node)
        default (: handle non-element nodes :)
            return
                local:passthru($node)

};
declare function local:marriage-dispatch($node as node()) as item()* {
    let $spouse as element(person)* := (id($node/@male, $document), id($node/@female, $document))[not(. is $current)]
    return
        typeswitch ($node)
            case text()
                return
                    $node
            case element(marriage)
                return
                    <marriage>
                        {$node/@*}
                        <spouse>{$spouse}</spouse>
                        {
                            for $childNode in $node/node()
                            return
                                local:marriage-dispatch($childNode)
                        }
                    </marriage>
            case element(child)
                return
                    <child>{
                            $node/@*,
                            'Hi, Mom!'
                        }</child>
            default
                return
                    local:marriage-copy-and-recur($node)
};
declare function local:child($node as element(child)) {
    
    
    
    
    
    
    
    
};
declare function local:copy-and-recur($node as element()) as element() {
    element {node-name($node)} {
        $node/@*,
        for $childNode in $node/node()
        return
            local:dispatch($childNode)
    }
};
declare function local:marriage-copy-and-recur($node as element()) as element() {
    element {node-name($node)} {
        $node/@*,
        for $childNode in $node/node()
        return
            local:marriage-dispatch($childNode)
    }
};
declare function local:suppress($node as node()*) as item()* {
    ()
};
declare function local:passthru($node as node()*) as item()* {
    element {name($node)} {($node/@*, local:dispatch($node/node()))}
};
(: ========== :)


<m:results>
    {
        <self>{$self}</self>,
        if ($marriages) then
            <marriages>{$marriages}</marriages>
        else
            ()
    }
</m:results>
(:  <section
    id="person">
    <section>
      <h2>
        {
          data((
          $current//Q{}firstName,
          if ($current//epithet) then
            <span> “{data($current//epithet)}” </span>
          else
            " ",
          $current//patronymic,
          if ($current//christian) then
            <span> ({data($current//christian)}) </span>
          else
            " ",
          "(b. ",
          <span
            title="{data($current//birth/source)}">{data($current//birthDate/date)}</span>,
          "–",
          <span
            title="{data($current//death/source)}">d. {data($current//deathDate/date)}</span>,
          ")",
          if ($current//note) then
            <span> (<a
                href="{$current//note/data(@link)}"
                target="_blank">note</a>) </span>
          else
            ""
          ))
        }</h2>
      (\:{
        if ($current//ruled) then
          <h3>{data($current//title)} of {data($current//place)}
            (r. <span
              title="{data($current//startYear/source)}">{data($current//startYear/date)}</span>–<span
              title="{data($current//endYear/source)}">{data($current//endYear/date)}</span>)</h3>
        else
          ""
      }:\)
      (\:{
        for $i in $document//person[not(@id eq $target)]
          where $i/@id = $marriages/@female or $i/@id = $marriages/@male
        return
          <div>
            <h4>
              <a
                href="genealogy.xq?target={$i/@id}">{data($i//firstName)}</a>
              (m. <span
                title="{$marriages[(@male eq $target and @female eq $i/@id) or (@female eq $target and @male = $i/@id)]//source}">
                {$marriages[(@male eq $target and @female eq $i/@id) or (@female eq $target and @male = $i/@id)]//date}</span>)
            </h4>
            <ul>{
                for $j in $marriages
                  where (@male eq $target and @female eq $i/@id) or (@female eq $target and @male eq $i/@id)
                return
                  <span>{
                      for $k in $document/descendant::person
                        where $k/@id = $j//child/data(@pointer)
                      return
                        <li><a
                            href="genealogy.xq?target={$k/@id}">{$k//firstName}</a></li>
                    }</span>
              }</ul>
          </div>
      }:\)
    </section>
  </section>
 :)