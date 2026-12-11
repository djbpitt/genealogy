<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:g="http://www.obdurodon.org/genealogy"
    xmlns="http://www.w3.org/1999/xhtml" xmlns:math="http://www.w3.org/2005/xpath-functions/math"
    exclude-result-prefixes="#all" version="3.0">
    <!-- ================================================================== -->
    <!-- Functions                                                          -->
    <!-- ================================================================== -->
    <xsl:function name="g:process-circa" as="xs:string">
        <!-- ============================================================== -->
        <!-- @circa values: pre-, post-, conjecture, exact, circa           -->
        <!-- <date> values: 4-digit integer or 'unknown'                    -->
        <!-- ============================================================== -->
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
    <!-- ================================================================ -->
    <!-- Templates (no namespace)                                         -->
    <!-- ================================================================ -->
    <xsl:template match="name">
        <xsl:apply-templates/>
        <xsl:if test="not(../@origin = ('Rus′', 'unknown'))">
            <!-- ======================================================== -->
            <!-- Render "of [place]" only if known and non-Rusian         -->
            <!-- ======================================================== -->
            <xsl:value-of select="concat(' of ', ../@origin)"/>
        </xsl:if>
    </xsl:template>
    <xsl:template match="name/node()[1][self::text()]">
        <!-- ============================================================ -->
        <!-- Strip leading whitespace                                     -->
        <xsl:value-of select="replace(., '^\s+', '')"/>
        <!-- ============================================================ -->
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
</xsl:stylesheet>
