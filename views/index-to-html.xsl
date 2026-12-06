<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:math="http://www.w3.org/2005/xpath-functions/math"
  xmlns:menology="http://www.obdurodon.org/menology" xmlns:m="http://www.obdurodon.org/model"
  xpath-default-namespace="http://www.obdurodon.org/model" xmlns="http://www.w3.org/1999/xhtml"
  exclude-result-prefixes="#all" version="3.0">
  <!-- ================================================================= -->
  <!-- Functions                                                         -->
  <!-- ================================================================= -->
  <!--<xsl:import href="functions.xsl"/>-->
  <!-- ================================================================= -->
  <!-- Templates                                                         -->
  <!-- ================================================================= -->
  <xsl:template match="m:results">
    <section id="splash">
      <xsl:apply-templates/>
    </section>
  </xsl:template>
  <xsl:template match="m:title">
    <h2>
      <xsl:apply-templates/>
    </h2>
  </xsl:template>
  <xsl:template match="m:items">
    <ul>
      <xsl:apply-templates/>
    </ul>
  </xsl:template>
  <xsl:template match="m:item">
    <li>
      <xsl:apply-templates/>
    </li>
  </xsl:template>
  <xsl:template match="m:item[@link]">
    <li>
      <a href="{@link}">
        <xsl:apply-templates/>
      </a>
    </li>
  </xsl:template>
</xsl:stylesheet>
