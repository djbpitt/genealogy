xquery version "3.1";
declare namespace html = "http://www.w3.org/1999/xhtml";

declare namespace output = "http://www.w3.org/2010/xslt-xquery-serialization";

declare option output:method "xhtml";
declare option output:html-version "5.0";
declare option output:omit-xml-declaration "no";
declare option output:encoding "UTF-8";
declare option output:indent "yes";

declare variable $persons as element(person)+ := doc("/db/apps/genealogy/data/genealogy.xml")/descendant::person;
declare variable $firsts as element(firstName)+ := $persons/descendant::firstName;
declare variable $patronymics as element(patronymic)+ := $persons/descendant::patronymic;
declare variable $epithets as element(epithet)+ := $persons/descendant::epithet;
declare variable $note-files as document-node()+ := collection("/db/apps/genealogy/data/notes");
declare function local:unique-values($elements as element()+) as xs:string+ {
  ($elements => distinct-values()) ! string() => sort((), function ($v) {
    lower-case($v)
  })
};
declare function local:listify-values($values as xs:string+) as element(html:li)+ {
  $values ! <li
    xmlns="http://www.w3.org/1999/xhtml">{.}</li>
};
declare function local:create-section($heading as xs:string, $contents as element()+) as element()+ {
  <html:hr
    xmlns="http://www.w3.org/1999/xhtml"/>,
  <section
    xmlns="http://www.w3.org/1999/xhtml">
    <h2>{$heading}</h2>
    <ul
      class="name-part">{local:unique-values($contents) => local:listify-values()}</ul>
  </section>
};
declare function local:retrieve-link-values($all-notes as document-node()+) {
  let $results as element()+ :=
  for $link as element(link)* in $note-files[name(*) eq 'note']/descendant::link
  let $filenames as xs:string := (base-uri($link) => tokenize("/"))[last()]
    group by $link
    order by lower-case($link)
  return
    (<html:h3>{$link ! string()}</html:h3>,
    if (exists($filenames)) then
      <html:ul>{($filenames => distinct-values() => sort()) ! <html:li>{.}</html:li>}</html:ul>
    else
      ()
    )
  return
    <html:ul>{$results}</html:ul>
};
<html
  xmlns="http://www.w3.org/1999/xhtml">
  <head>
    <title>Unique name parts</title>
    <style
      type="text/css">
      :root {{background-color: bisque;}}
      ul.name-part {{
      columns: 10rem; /* Acts like minmax(10rem, 1fr): creates as many ~10rem columns as fit */
      column-gap: 1rem;
      list-style-position: inside; /* Keeps bullets neatly inside column boundaries */
      }}
      
      li {{
      break-inside: avoid; /* Prevents a single name from splitting across two columns */
      margin-bottom: 0.5rem; /* Replaces the vertical 0.5rem row gap */
      }}
    </style>
  </head>
  <body>
    <h1>Unique name parts</h1>
    <section>
      <h2>In <i>genealogy.xml</i></h2>
      {local:create-section('firstName', $firsts)}
      {local:create-section('patronymic', $patronymics)}
      {local:create-section('epithet', $epithets)}
    </section>
    <hr/>
    <section>
      <h2>In Notes files</h2>
      <p>Unique values of <code><![CDATA[<link>]]></code> element in all Notes documents are rendered as bold headers, followed by a list of Notes
        files in which that <code><![CDATA[<link>]]></code> value appears.</p>
      {local:retrieve-link-values($note-files)}
    </section>
  </body>
</html>