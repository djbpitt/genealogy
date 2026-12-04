<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:local="urn:local:fn-spacing"
  exclude-result-prefixes="#all" version="3.0">

  <xsl:mode on-no-match="shallow-copy"/>

  <!-- Allowed starting characters for text immediately following <fn> -->
  <xsl:variable name="allowed-starts" as="xs:string*"
    select="(' ', '.', ',', ']', ')', ';', '’', '&#x0a;')"/>

  <xsl:function name="local:starts-with-allowed" as="xs:boolean">
    <xsl:param name="s" as="xs:string"/>
    <xsl:sequence select="
        some $ch in $allowed-starts
          satisfies starts-with($s, $ch)"/>
  </xsl:function>

  <!-- Case 1: Text node immediately follows <fn> -->
  <xsl:template match="text()[preceding-sibling::node()[1][self::fn]]">
    <xsl:choose>
      <xsl:when test="local:starts-with-allowed(.)">
        <xsl:sequence select="."/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="' ' || ."/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Case 2: <link> element immediately follows <fn> -->
  <xsl:template match="link[preceding-sibling::node()[1][self::fn]]">
    <xsl:variable name="first-text" as="xs:string" select="string(.)"/>
    <xsl:if test="not(local:starts-with-allowed($first-text))">
      <xsl:text> </xsl:text>
    </xsl:if>
    <xsl:copy>
      <xsl:apply-templates select="@*, node()"/>
    </xsl:copy>
  </xsl:template>

</xsl:stylesheet>
