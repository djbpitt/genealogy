<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns="http://www.w3.org/1999/xhtml" xmlns:m="http://www.obdurodon.org/model"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" exclude-result-prefixes="#all" version="3.0">
    <xsl:mode on-no-match="shallow-copy"/>
    <xsl:template match="m:results">
        <section id="{@id}">
            <xsl:apply-templates select="note/*"/>
            <xsl:if test="//fn">
                <hr/>
                <section id="fn">
                    <xsl:apply-templates select="//fn" mode="fn"/>
                </section>
            </xsl:if>
        </section>
    </xsl:template>
    <xsl:template match="title">
        <h2>
            <xsl:apply-templates/>
        </h2>
    </xsl:template>
    <xsl:template match="p">
        <p>
            <xsl:apply-templates/>
        </p>
    </xsl:template>
    <xsl:template match="bookTitle">
        <cite>
            <xsl:apply-templates/>
        </cite>
    </xsl:template>
    <xsl:template match="articleTitle"> “<xsl:apply-templates/>” </xsl:template>
    <xsl:template match="fn">
        <xsl:variable name="fn_count">
            <xsl:number level="any"/>
        </xsl:variable>
        <sup>
            <a href="#fn{$fn_count}" name="fnref{$fn_count}">
                <xsl:value-of select="$fn_count"/>
            </a>
        </sup>
    </xsl:template>
    <xsl:template mode="fn" match="fn">
        <xsl:param name="fn_number">
            <xsl:number level="any"/>
        </xsl:param>
        <xsl:apply-templates>
            <xsl:with-param name="fn_number" select="$fn_number"/>
        </xsl:apply-templates>
    </xsl:template>
    <xsl:template match="fn_p">
        <xsl:param name="fn_number"/>
        <p>
            <xsl:if test="not(preceding-sibling::fn_p)">
                <sup>
                    <a href="#fnref{$fn_number}" name="fn{$fn_number}">
                        <xsl:value-of select="$fn_number"/>
                    </a>
                </sup>
            </xsl:if>
            <xsl:apply-templates/>
        </p>
    </xsl:template>
    <xsl:template match="link">
        <a href="person?target={@target}">
            <xsl:apply-templates/>
        </a>
    </xsl:template>
</xsl:stylesheet>
