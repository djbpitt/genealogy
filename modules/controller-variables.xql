xquery version "3.1";
declare namespace m = "http://www.obdurodon.org/model";
declare default element namespace "http://www.w3.org/1999/xhtml";
declare variable $exist:root as xs:string := request:get-parameter("exist:root", "missing");
declare variable $exist:prefix as xs:string := request:get-parameter("exist:prefix", "missing");
declare variable $exist:controller as xs:string := request:get-parameter("exist:controller", "missing");
declare variable $exist:path as xs:string := request:get-parameter("exist:path", "missing");
declare variable $exist:resource as xs:string := request:get-parameter("exist:resource", "missing");
declare variable $context as xs:string := request:get-context-path();
declare variable $app-root as xs:string := concat($context, $exist:prefix, $exist:controller, '/');
declare variable $path-to-data as xs:string := concat($exist:root, $exist:controller, '/data');
declare variable $module-load-path as xs:string := system:get-module-load-path();
declare variable $uri as xs:anyURI := request:get-uri();
declare variable $effective-uri := request:get-effective-uri();
declare variable $query-string := request:get-query-string();
declare variable $forwarded-host := request:get-header('X-Forwarded-Host');
declare variable $server-name := request:get-server-name();

<m:results>
  <h2>Controller variables</h2>
  <table>
    <tr><th>Controller variable</th><th>Value</th></tr>
    <tr><td><code>$exist:root</code></td><td>{$exist:root}</td></tr>
    <tr><td><code>$exist:path</code></td><td>{$exist:path}</td></tr>
    <tr><td><code>$exist:controller</code></td><td>{$exist:controller}</td></tr>
    <tr><td><code>$exist:resource</code></td><td>{$exist:resource}</td></tr>
    <tr><td><code>$exist:prefix</code></td><td>{$exist:prefix}</td></tr>
  </table>
  <h2>Function values</h2>
  <table>
    <tr><th>Function</th><th>Value</th></tr>
    <tr><td><code>request:get-context-path()</code></td><td>{$context}</td></tr>
    <tr><td><code>concat($context, $exist:prefix, $exist:controller, '/')</code></td><td>{$app-root}</td></tr>
    <tr><td><code>$exist:root || $exist:controller || '/data'</code></td><td>{$path-to-data}</td></tr>
    <tr><td><code>system:get-module-load-path()</code></td><td>{$module-load-path}</td></tr>
  </table>
  <h2>Values for proxy and reverse proxy</h2>
  <table>
    <tr><th>Function</th><th>Value</th></tr>
    <tr><td><code>request:get-uri()</code></td><td>{$uri}</td></tr>
    <tr><td><code>request:get-effective-uri()</code></td><td>{$effective-uri}</td></tr>
    <tr><td><code>request:get-query-string()</code></td><td>{$query-string}</td></tr>
    <tr><td><code>request:get-header('X-Forwarded-Host')</code></td><td>{$forwarded-host}</td></tr>
    <tr><td><code>request:get-server-name()</code></td><td>{$server-name}</td></tr>
  </table>
</m:results>