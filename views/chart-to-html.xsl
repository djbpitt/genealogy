<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns="http://www.w3.org/1999/xhtml" xmlns:m="http://www.obdurodon.org/model"
  xmlns:xs="http://www.w3.org/2001/XMLSchema" exclude-result-prefixes="#all" version="3.0">
  <xsl:mode on-no-match="shallow-copy"/>
  <xsl:template match="m:results">
    <section id="{@id}">
      <p><img src="{.}"/></p>
    </section>
  </xsl:template>
</xsl:stylesheet>
