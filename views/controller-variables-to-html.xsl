<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:math="http://www.w3.org/2005/xpath-functions/math" xmlns:m="http://www.obdurodon.org/model"
  exclude-result-prefixes="#all" version="3.0">
  <xsl:template match="@* | node()">
    <xsl:copy copy-namespaces="no">
      <xsl:apply-templates select="@*, node()"/>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="m:results">
    <section id="splash" xmlns="http://www.w3.org/1999/xhtml">
      <xsl:apply-templates/>
    </section>
  </xsl:template>
</xsl:stylesheet>
