<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:m="http://www.obdurodon.org/model" xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:math="http://www.w3.org/2005/xpath-functions/math" xmlns="http://www.w3.org/1999/xhtml"
    xmlns:nf="http://www.obdurodon.org/ns/name-format" exclude-result-prefixes="#all" version="3.0">
    <!-- ================================================================ -->
    <!-- Housekeeping                                                     -->
    <!-- ================================================================ -->
    <xsl:output method="html" html-version="5" omit-xml-declaration="yes" encoding="UTF-8"/>
    <xsl:import href="lib.xsl"/>
    <xsl:strip-space elements="*"/>
    <xsl:preserve-space elements="name"/>
    <!-- ================================================================ -->
    <!-- Templates                                                        -->
    <!-- ================================================================ -->
    <xsl:template match="/m:results">
        <ul class="combobox-listbox">
            <xsl:apply-templates select="*"/>
        </ul>
    </xsl:template>
    <xsl:template match="person">
        <li class="combobox-option" data-id="{@xml:id}">
            <a href="person?target={@xml:id}">
                <xsl:apply-templates/>
            </a>
        </li>
    </xsl:template>
    <xsl:template match="m:status">
        <li>
            <xsl:apply-templates/>
        </li>
    </xsl:template>
    <xsl:template match="name/node()[1][self::text()] | name/node()[last()][self::text()]">
        <xsl:variable name="is-first" select="not(preceding-sibling::node())"/>
        <xsl:variable name="is-last" select="not(following-sibling::node())"/>
        <xsl:variable name="step1" select="
                if ($is-first) then
                    replace(., '^\s+', '')
                else
                    ."/>
        <xsl:variable name="step2" select="
                if ($is-last) then
                    replace($step1, '\s+$', '')
                else
                    $step1"/>
        <xsl:value-of select="$step2"/>
    </xsl:template>
</xsl:stylesheet>
