<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:math="http://www.w3.org/2005/xpath-functions/math" exclude-result-prefixes="#all"
    version="3.0">
    <!-- ================================================================ -->
    <!-- <articleTitle> contains only plain text, which should not begin  -->
    <!-- or end with quotation marks. Quotation marks are added with XSLT -->
    <!-- and CSS during rendering. This script strips any such quotation  -->
    <!-- marks, if found.                                                 -->
    <!-- ================================================================ -->
    <xsl:template match="@* | node()">
        <xsl:copy>
            <xsl:copy-of select="@*"/>
            <xsl:apply-templates/>
        </xsl:copy>
    </xsl:template>
    <xsl:template match="articleTitle">
        <xsl:copy>
            <xsl:copy-of select="@*"/>
            <xsl:value-of select="
                    replace(., '^&quot;', '') =>
                    replace('&quot;$', '')
                    "/>
        </xsl:copy>
    </xsl:template>
</xsl:stylesheet>
