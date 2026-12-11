<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:math="http://www.w3.org/2005/xpath-functions/math"
  xmlns:menology="http://www.obdurodon.org/menology" xmlns:m="http://www.obdurodon.org/model"
  xmlns="http://www.w3.org/1999/xhtml" exclude-result-prefixes="#all" version="3.0">
  <xsl:strip-space elements="*"/>
  <xsl:preserve-space elements="name"/>
  <!-- ================================================================= -->
  <!-- Functions                                                         -->
  <!-- ================================================================= -->
  <xsl:import href="lib.xsl"/>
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
  <xsl:template match="m:intro">
    <!-- ================================================================ -->
    <!-- <m:intro> must contain exactly one paragraph of text             -->
    <!-- ================================================================ -->
    <section id="intro">
      <p>
        <xsl:apply-templates/>
      </p>
    </section>
  </xsl:template>
  <xsl:template match="lookups">
    <section id="lookups">
      <xsl:apply-templates/>
    </section>
  </xsl:template>
  <xsl:template match="m:lookup">
    <xsl:variable name="kind" select="@kind"/>
    <xsl:variable name="input-id" select="concat($kind, '-lookup-input')"/>
    <xsl:variable name="list-id" select="concat($kind, '-lookup-listbox')"/>
    <div class="combobox" data-lookup-kind="{$kind}">
      <label for="{$input-id}">
        <xsl:value-of select="m:label"/>
      </label>
      <input id="{$input-id}" class="combobox-input" type="text" autocomplete="off"
        aria-controls="{$list-id}" aria-expanded="false"/>
      <ul id="{$list-id}" class="combobox-listbox" role="listbox" hidden="hidden">
        <!-- Populated now for persons; empty initially for places until wired -->
        <xsl:apply-templates select="descendant::person" mode="combobox-option"/>
      </ul>
    </div>
  </xsl:template>
  <xsl:template match="person" mode="combobox-option">
    <li class="combobox-option" role="option" data-id="{@xml:id}">
      <a href="person?target={@xml:id}">
        <xsl:apply-templates/>
      </a>
    </li>
  </xsl:template>
  <xsl:template match="m:about">
    <section id="about-link">
      <p>
        <a href="about">
          <xsl:apply-templates/>
        </a>
      </p>
    </section>
  </xsl:template>
</xsl:stylesheet>
