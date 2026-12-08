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
    <!-- ================================================================ -->
    <!-- Templates                                                        -->
    <!-- ================================================================ -->
    <xsl:template match="/m:results">
        <ul class="combobox-listbox" role="listbox">
            <xsl:apply-templates select="person"/>
        </ul>
    </xsl:template>
    <xsl:template match="person">
        <li class="combobox-option" role="option" data-id="{@xml:id}">
            <a href="person?target={@xml:id}">
                <xsl:apply-templates/>
            </a>
        </li>
    </xsl:template>
</xsl:stylesheet>
