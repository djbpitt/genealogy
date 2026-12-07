xquery version "3.1";

declare namespace m = "http://www.obdurodon.org/model";
declare namespace request = "http://exist-db.org/xquery/request";

declare variable $modules := system:get-module-load-path();
declare variable $document as document-node() := concat($modules, '/../data/genealogy.xml') => doc();
declare variable $target as xs:string := request:get-parameter("target", "vladimir1");
declare variable $current as element(person)? := id($target, $document);

(: ======================================================================= :)
(: Strip <source> elements while preserving non-source nodes and order     :)
(: ======================================================================= :)
declare function local:strip-sources($nodes as node()*) as item()* {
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
                        local:strip-sources($n/node())
                    }
            case text()
                return
                    $n
            default
                return
                    $n
};

(: ======================================================================= :)
(: 1. Identity / core person summary                                       :)
(: ======================================================================= :)
declare function local:person-summary($p as element(person)) as element(person) {
    <person>
        {
            $p/@*,
            local:strip-sources($p/(name, dates))
        }
    </person>
};

(: ======================================================================= :)
(: 2. Public / political life: reigns                                      :)
(: ======================================================================= :)
declare function local:reigns-record($ruled as element(ruled)*) as element(reigns)? {
    $ruled[1] ! <reigns>{local:strip-sources($ruled)}</reigns>
};

(: ======================================================================= :)
(: 3. Familial / kinship: parents, marriages, spouses, and children        :)
(: ======================================================================= :)
declare function local:parent-entry($parent as element()) as element() {
    let $target-person as element(person)? := $parent/@pointer ! id(., $document)
    return
        element {node-name($parent)} {
            if (exists($target-person)) then
                local:person-summary($target-person)
            else
                (
                $parent/@pointer,
                $parent/parentName
                )
        }
};

declare function local:parents-record($parents as element(parents)?) as element(parents)? {
    $parents ! <parents>{(father, mother) ! local:parent-entry(.)}</parents>
};

declare function local:child-entry($c as element(child)) as element(child) {
    <child>
        {$c/@pointer ! id(., $document) ! local:person-summary(.)}
    </child>
};

declare function local:children-record($children as element(children)?) as element(children)? {
    $children[child] ! <children>{child ! local:child-entry(.)}</children>
};

declare function local:spouse-records($m as element(marriage), $focus as element(person)) as element(spouse)* {
    id(($m/@male, $m/@female), $document)[not(. is $focus)] ! <spouse>{local:person-summary(.)}</spouse>
};

declare function local:marriage-record($m as element(marriage), $focus as element(person)) as element(marriage) {
    <marriage>
        {$m/@*}
        {local:strip-sources($m/marriageDate)}
        {local:spouse-records($m, $focus)}
        {local:children-record($m/children)}
    </marriage>
};

declare function local:marriages-record($marriages as element(marriage)*) as element(marriages)? {
    $marriages[1] ! <marriages>{$marriages}</marriages>
};

declare function local:lineage-record(
$parents as element(parents)?,
$marriages as element(marriage)*
) as element(lineage)? {
    let $children := (
    local:parents-record($parents),
    local:marriages-record($marriages)
    )
    return
        $children[1] ! <lineage>{$children}</lineage>
};

(: ======================================================================= :)
(: 4. Supplementary information: note and chart                            :)
(: ======================================================================= :)
declare function local:supplementary-records($e as element()) as element(more)* {
    let $more as element()* := local:strip-sources($e/(note, chart))
    return
        $more[1] ! <more>{$more}</more>
};

let $marriages as element(marriage)* :=
$current ! $document/descendant::marriage[$target = (@male, @female)] ! local:marriage-record(., $current)
return
    <m:results>
        {
            if (exists($current)) then
                (
                local:person-summary($current),
                local:reigns-record($current/ruled),
                local:lineage-record($current/parents, $marriages),
                local:supplementary-records($current)
                )
            else
                <error>Unknown target: {$target}</error>
        }
    </m:results>