xquery version "3.1";

declare namespace m = "http://www.obdurodon.org/model";
declare namespace hc = "http://expath.org/ns/http-client";
declare namespace validation = "http://exist-db.org/xquery/validation";

declare variable $document as document-node() := doc(
"/db/apps/genealogy/data/genealogy.xml"
);

declare variable $person-endpoint as xs:string :=
"http://localhost:8080/exist/rest/db/apps/genealogy/modules/person.xql";

declare variable $schema-uri as xs:anyURI :=
xs:anyURI("/db/apps/genealogy-audit/person-results.rnc");

declare function local:build-model($id as xs:string?) as element(m:results)? {
  if (exists($id) and normalize-space($id) ne "") then
    let $uri as xs:string :=
    $person-endpoint || "?target=" || encode-for-uri($id)
    let $resp := hc:send-request(<hc:request
      href="{$uri}"
      method="get"/>)
    let $status := xs:integer($resp[1]/@status)
    return
      if ($status eq 200) then
        $resp[2]/m:results
      else
        <m:results
          status="{$status}">
          <error>HTTP request failed for {$uri}</error>
        </m:results>
  else
    ()
};

declare function local:audit-person(
$p as element(person)
) as element(anomaly)* {
  let $id as xs:string? := $p/@xml:id/string()
  let $res as element(m:results)? := local:build-model($id)
  let $person-out as element(person)? := $res/person
  return
    (
    if (empty($id) or normalize-space($id) eq "") then
      <anomaly
        reason="Source person lacks @xml:id"
        target="(missing-id)"/>
    else
      (),
    if ($res/error) then
      <anomaly
        reason="Unexpected error or HTTP error in model output: {string($res/error)}"
        target="{$id}"/>
    else
      (),
    if (
    exists($res) and (
    empty($person-out) or
    not($person-out/@xml:id = $id) or
    empty($person-out/name)
    )
    ) then
      <anomaly
        reason="Missing or mismatched person summary (@xml:id or name)"
        target="{$id}"/>
    else
      (),
    if (
    exists($res) and
    empty($res/error) and
    not(validation:jing($res, $schema-uri))
    ) then
      let $detail as xs:string :=
      string-join(
      validation:jing-report($res, $schema-uri)//text()[normalize-space()],
      " | "
      )
      return
        <anomaly
          detail="{$detail}"
          reason="RELAX NG validation failed"
          target="{$id}"/>
    else
      (),
    if (exists($res//source)) then
      <anomaly
        reason="Lingering source element(s) in model output"
        target="{$id}"/>
    else
      (),
    for $el in $res//*[empty(node())]
      where not($el/self::note or $el/self::chart)
    return
      <anomaly
        element="{local-name($el)}"
        reason="Empty container element in model output"
        target="{$id}"/>,
    for $m in $res/lineage/marriages/marriage
    let $spouse-count := count($m/spouse)
    let $spouse-ids := $m/spouse/person/@xml:id/string()
    return
      (
      if ($spouse-count ne 1) then
        <anomaly
          marriage="{$m/@xml:id}"
          reason="Expected 1 spouse, found {$spouse-count}"
          target="{$id}"/>
      else
        (),
      if ($spouse-ids = $id) then
        <anomaly
          marriage="{$m/@xml:id}"
          reason="Spouse ID matches focus person ID"
          target="{$id}"/>
      else
        ()
      ),
    for $c in $res/lineage/marriages/marriage/children/child
    return
      if (empty($c/person/@xml:id) or exists($c/@pointer)) then
        <anomaly
          reason="Child entry missing resolved person/@xml:id or retaining @pointer"
          target="{$id}"/>
      else
        (),
    for $par in $res/lineage/parents/(father | mother)
    return
      if (exists($par/person/@pointer)) then
        <anomaly
          element="{local-name($par)}"
          reason="Parent person retains @pointer attribute"
          target="{$id}"/>
      else
        if (exists($par/person) and exists($par/parentName)) then
          <anomaly
            element="{local-name($par)}"
            reason="Parent has both resolved person and parentName fallback"
            target="{$id}"/>
        else
          if (empty($par/person) and empty($par/parentName)) then
            <anomaly
              element="{local-name($par)}"
              reason="Parent entry has neither person nor parentName"
              target="{$id}"/>
          else
            ()
    )
};
<audit
  count="{count($document//person)}">
  {
    for $p in $document//person
    return
      local:audit-person($p)
  }
</audit>