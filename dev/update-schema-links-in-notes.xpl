<?xml version="1.0" encoding="UTF-8"?>
<p:declare-step xmlns:p="http://www.w3.org/ns/xproc"
  xmlns:c="http://www.w3.org/ns/xproc-step"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  version="3.0">
  
  <p:option name="input-dir" select="'../data/notes'" as="xs:string"/>
  <p:option name="output-dir" select="'../data/notes-updated'" as="xs:string"/>
  
  <p:output port="result" primary="true" sequence="true">
    <p:pipe step="process-files" port="result"/>
  </p:output>
  
  <p:directory-list name="dir" include-filter="\.xml$">
    <p:with-option name="path" select="resolve-uri($input-dir, static-base-uri())"/>
  </p:directory-list>
  
  <p:for-each name="process-files">
    <p:with-input select="//c:file"/>
    
    <!-- Declare the output port on p:for-each so external steps can connect to it -->
    <p:output port="result" primary="true" sequence="true">
      <p:pipe step="emit-check" port="result"/>
    </p:output>
    
    <p:variable name="filename" select="string(/*/@name)"/>
    <p:variable name="in-uri"
      select="resolve-uri($filename, resolve-uri($input-dir || '/', static-base-uri()))"/>
    <p:variable name="out-uri"
      select="resolve-uri($filename, resolve-uri($output-dir || '/', static-base-uri()))"/>
    
    <!-- 1. Load original document and strip PIs for baseline comparison -->
    <p:load name="load-orig">
      <p:with-option name="href" select="$in-uri"/>
    </p:load>
    
    <p:delete name="orig-no-pis" match="/processing-instruction()"/>
    
    <!-- 2. Strip existing association PIs and insert new xml-model PIs before root -->
    <p:delete name="remove-assoc-pis"
      match="/processing-instruction('oxygen') | /processing-instruction('xml-model')">
      <p:with-input pipe="result@load-orig"/>
    </p:delete>
    
    <p:insert name="insert-new-pis" match="/*" position="before">
      <p:with-input port="insertion">
        <p:inline>
          <?xml-model href="notes.sch" type="application/xml" schematypens="http://purl.oclc.org/dsdl/schematron"?>
          <?xml-model href="notes.rnc" type="application/relax-ng-compact-syntax"?>
        </p:inline>
      </p:with-input>
    </p:insert>
    
    <!-- 3. Write updated document to staging directory -->
    <p:store name="store-updated"
      serialization="map{'method': 'xml', 'encoding': 'UTF-8', 'indent': false()}">
      <p:with-option name="href" select="$out-uri"/>
    </p:store>
    
    <!-- 4. Reload written file, strip PIs, and verify equality with original minus PIs -->
    <p:load name="load-written">
      <p:with-option name="href" select="$out-uri"/>
    </p:load>
    
    <p:delete name="written-no-pis" match="/processing-instruction()"/>
    
    <p:compare name="verify-body-unchanged" fail-if-not-equal="true">
      <p:with-input pipe="result@written-no-pis"/>
      <p:with-input port="alternate" pipe="result@orig-no-pis"/>
    </p:compare>
    
    <!-- Emit the verified comparison report (<c:result>true</c:result>) -->
    <p:identity name="emit-check">
      <p:with-input pipe="result@verify-body-unchanged"/>
    </p:identity>
  </p:for-each>
  
</p:declare-step>