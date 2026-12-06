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
  <!-- ================================================================== -->
  <!-- Functions                                                          -->
  <!-- ================================================================== -->
  <xsl:function name="g:process-circa" as="xs:string">
    <!-- ================================================================ -->
    <!-- @circa values: pre-, post-, conjecture, exact, circa             -->
    <!-- <date> values: 4-digit integer or 'unknown'                      -->
    <!-- ================================================================ -->
    <xsl:param name="date" as="element(date)"/>
    <xsl:variable name="circa" as="xs:string" select="$date/@circa"/>
    <xsl:variable name="outDate" as="xs:string">
      <xsl:choose>
        <xsl:when test="$date castable as xs:integer">
          <xsl:value-of select="format-integer(xs:integer($date), '0')"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="$date"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="$circa eq 'circa'">
        <xsl:value-of select="concat('ca. ', $outDate)"/>
      </xsl:when>
      <xsl:when test="$circa = ('pre-', 'post-')">
        <xsl:value-of select="concat($circa, $outDate)"/>
      </xsl:when>
      <xsl:when test="$circa eq 'conjecture'">
        <xsl:value-of select="concat($outDate, '?')"/>
      </xsl:when>
      <xsl:when test="$circa eq 'exact'">
        <xsl:value-of select="$outDate"/>
      </xsl:when>
    </xsl:choose>
  </xsl:function>
  <xsl:function name="g:title-case" as="xs:string">
    <xsl:param name="input" as="xs:string"/>
    <xsl:value-of select="
        concat(
        upper-case(substring($input, 1, 1)), substring($input, 2))"/>
  </xsl:function>
  <!-- ================================================================== -->
  <!-- Templates: no (all) modes (or all except self where self shadows)  -->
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
  <xsl:template match="name">
    <a href="{concat('person?target=',../@xml:id)}">
      <xsl:apply-templates/>
      <xsl:if test="not(../@origin = ('Rus''', 'unknown'))">
        <!-- Render "of [place] only if known and non-Rusian -->
        <xsl:value-of select="concat(' of ', ../@origin)"/>
      </xsl:if>
    </a>
  </xsl:template>
  <xsl:template match="epithet">
    <q>
      <xsl:apply-templates/>
    </q>
  </xsl:template>
  <xsl:template match="christian">
    <xsl:text> (</xsl:text>
    <xsl:apply-templates/>
    <xsl:text>)</xsl:text>
  </xsl:template>
  <xsl:template match="dates">
    <xsl:text> (b. </xsl:text>
    <xsl:value-of select="g:process-circa(descendant::birthDate/date)"/>
    <xsl:text>–d. </xsl:text>
    <xsl:value-of select="g:process-circa(descendant::deathDate/date)"/>
    <xsl:text>)</xsl:text>
  </xsl:template>
  <!-- ================================================================== -->
  <!-- Templates: self mode                                               -->
  <!-- ================================================================== -->
  <xsl:template match="person" mode="self">
    <h2>
      <xsl:apply-templates select="name" mode="self"/>
    </h2>
  </xsl:template>
  <xsl:template match="name" mode="self">
    <xsl:apply-templates/>
    <xsl:if test="not(../@origin = ('Rus''', 'unknown'))">
      <!-- Render "of [place] only if known and non-Rusian -->
      <xsl:value-of select="concat(' of ', ../@origin)"/>
    </xsl:if>
    <xsl:apply-templates select="following-sibling::dates"/>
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
      <xsl:apply-templates/>
    </li>
  </xsl:template>
  <xsl:template match="marriage" mode="lineage">
    <li>
      <xsl:apply-templates select="spouse/person, marriageDate" mode="lineage"/>
      <xsl:apply-templates select="children" mode="lineage"/>
    </li>
  </xsl:template>
  <xsl:template match="person" mode="lineage">
    <xsl:apply-templates select="name"/>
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
      <xsl:apply-templates/>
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
