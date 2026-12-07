<?xml version="1.0" encoding="UTF-8"?>
<!--
  FIXME:
  Insert small vertical space after spouse (or spouse + children) 
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:math="http://www.w3.org/2005/xpath-functions/math" xmlns:m="http://www.obdurodon.org/model"
  xmlns:g="http://www.obdurodon.org/genealogy" xmlns="http://www.w3.org/1999/xhtml"
  exclude-result-prefixes="#all" version="3.0">
  <!-- ================================================================== -->
  <!-- Housekeeping                                                       -->
  <!-- ================================================================== -->
  <xsl:strip-space elements="*"/>
  <xsl:preserve-space elements="name"/>
  <xsl:import href="lib.xsl"/>
  <!-- ================================================================== -->
  <!-- Templates: no (all) modes                                          -->
  <!-- ================================================================== -->
  <xsl:template match="m:results">
    <section id="view-person">
      <section id="self">
        <xsl:apply-templates select="person" mode="self"/>
      </section>
      <xsl:apply-templates select="reigns" mode="reign"/>
      <xsl:apply-templates select="lineage" mode="lineage"/>
      <xsl:apply-templates select="more" mode="supplementary"/>
    </section>
  </xsl:template>
  <!-- ================================================================== -->
  <!-- Templates: self mode                                               -->
  <!-- ================================================================== -->
  <xsl:template match="person" mode="self">
    <h2>
      <xsl:apply-templates select="name, dates"/>
    </h2>
  </xsl:template>
  <!-- ================================================================== -->
  <!-- Templates: reign mode                                              -->
  <!-- ================================================================== -->
  <xsl:template match="reigns" mode="reign">
    <section id="reign">
      <ul>
        <xsl:apply-templates mode="reign"/>
      </ul>
    </section>
  </xsl:template>
  <xsl:template match="ruled" mode="reign">
    <li>
      <xsl:value-of select="title, ' of '"/>
      <xsl:apply-templates select="place" mode="reign"/>
    </li>
  </xsl:template>
  <xsl:template match="place" mode="reign">
    <a href="place?target={.}">
      <xsl:apply-templates/>
    </a>
  </xsl:template>
  <!-- ================================================================== -->
  <!-- Templates: lineage mode                                            -->
  <!-- ================================================================== -->
  <xsl:template match="lineage" mode="lineage">
    <section id="lineage">
      <xsl:apply-templates select="parents" mode="lineage"/>
      <xsl:if test="parents and marriages">
        <hr/>
      </xsl:if>
      <xsl:apply-templates select="marriages" mode="lineage"/>
    </section>
  </xsl:template>
  <xsl:template match="parents | marriages" mode="lineage">
    <section id="{name(.)}">
      <ul>
        <xsl:apply-templates mode="lineage"/>
      </ul>
    </section>
  </xsl:template>
  <xsl:template match="parents/*" mode="lineage">
    <li>
      <xsl:value-of select="concat(g:title-case(name()), ': ')"/>
      <xsl:apply-templates mode="lineage"/>
    </li>
  </xsl:template>
  <xsl:template match="marriage" mode="lineage">
    <li>
      <xsl:apply-templates select="spouse/person, marriageDate" mode="lineage"/>
      <xsl:apply-templates select="children" mode="lineage"/>
    </li>
  </xsl:template>
  <xsl:template match="person" mode="lineage">
    <a href="{concat('person?target=',@xml:id)}">
      <xsl:apply-templates select="name"/>
    </a>
    <xsl:apply-templates select="dates"/>
  </xsl:template>
  <xsl:template match="marriageDate" mode="lineage">
    <xsl:value-of select="concat(' (m. ', g:process-circa(date), ')')"/>
  </xsl:template>
  <xsl:template match="children" mode="lineage">
    <ul>
      <xsl:apply-templates mode="lineage"/>
    </ul>
  </xsl:template>
  <xsl:template match="child" mode="lineage">
    <li>
      <xsl:apply-templates mode="lineage"/>
    </li>
  </xsl:template>
  <!-- ================================================================== -->
  <!-- Templates: Supplementary mode (note, chart)                        -->
  <!-- ================================================================== -->
  <xsl:template match="more" mode="supplementary">
    <section id="supplementary">
      <ul>
        <xsl:apply-templates mode="supplementary"/>
      </ul>
    </section>
  </xsl:template>
  <xsl:template match="more/*" mode="supplementary">
    <li>
      <a href="{concat('note?target=',@link)}">
        <xsl:choose>
          <xsl:when test="self::note">Narrative biography</xsl:when>
          <xsl:otherwise>Family tree</xsl:otherwise>
        </xsl:choose>
      </a>
    </li>
  </xsl:template>
</xsl:stylesheet>
